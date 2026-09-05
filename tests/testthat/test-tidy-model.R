skip_if_not_installed("survival")
library(survival)

test_that("tidy_model() reproduces summary() and confint() for lm", {
  m <- lm(age ~ marker + grade, trial)
  t <- tidy_model(m)
  s <- coef(summary(m))
  ci <- confint(m)
  expect_equal(names(t), c("term", "estimate", "std.error", "statistic", "p.value", "conf.low", "conf.high"))
  expect_equal(t$term, names(coef(m)))
  expect_equal(t$estimate, unname(coef(m)))
  expect_equal(t$std.error, unname(s[, "Std. Error"]))
  expect_equal(t$statistic, unname(s[, "t value"]))
  expect_equal(t$p.value, unname(s[, "Pr(>|t|)"]))
  expect_equal(t$conf.low, unname(ci[, 1]))
  expect_equal(t$conf.high, unname(ci[, 2]))
  expect_equal(names(tidy_model(m, conf.int = FALSE)), c("term", "estimate", "std.error", "statistic", "p.value"))
  expect_equal(tidy_model(m, conf.level = 0.8)$conf.low, unname(confint(m, level = 0.8)[, 1]))
})

test_that("tidy_model() uses the profile-likelihood interval for glm, as broom does", {
  m <- glm(response ~ age + grade, trial, family = binomial)
  t <- tidy_model(m)
  profile <- suppressMessages(confint(m))
  expect_equal(t$conf.low, unname(profile[, 1]))
  expect_equal(t$conf.high, unname(profile[, 2]))
  expect_false(isTRUE(all.equal(t$conf.low, unname(confint.default(m)[, 1]))))
  e <- tidy_model(m, exponentiate = TRUE)
  expect_equal(e$estimate, exp(t$estimate))
  expect_equal(e$conf.high, exp(t$conf.high))
  expect_equal(e$std.error, t$std.error)
  skip_if_not_installed("broom")
  expect_equal(as.data.frame(broom::tidy(m, conf.int = TRUE))$conf.low, t$conf.low)
})

test_that("tidy_model() uses Wald limits for coxph, as broom does", {
  m <- coxph(Surv(ttdeath, death) ~ age + grade, trial)
  t <- tidy_model(m, exponentiate = TRUE)
  s <- coef(summary(m))
  se <- sqrt(diag(vcov(m)))
  expect_equal(t$term, rownames(s))
  expect_equal(t$estimate, unname(exp(s[, "coef"])))
  expect_equal(t$std.error, unname(s[, "se(coef)"]))
  expect_equal(t$statistic, unname(s[, "z"]))
  expect_equal(t$p.value, unname(s[, "Pr(>|z|)"]))
  expect_equal(t$conf.low, unname(exp(coef(m) - qnorm(0.975) * se)))
  expect_equal(t$conf.high, unname(exp(coef(m) + qnorm(0.975) * se)))
  skip_if_not_installed("broom")
  expect_equal(as.data.frame(broom::tidy(m, conf.int = TRUE, exponentiate = TRUE))$conf.low, t$conf.low)
})

test_that("tidy_model() keeps rank-deficient terms and accepts tidy_fun", {
  m <- lm(marker ~ age + I(age^2) + splines::ns(age, 3), trial)
  t <- tidy_model(m)
  expect_equal(t$term, names(coef(m)))
  expect_true(any(is.na(t$estimate)))
  expect_true(all(is.na(t[is.na(t$estimate), c("std.error", "conf.low")])))
  custom <- function(x, conf.int, conf.level, exponentiate) {
    data.frame(term = names(coef(x)), estimate = unname(coef(x)))
  }
  t2 <- tidy_model(lm(age ~ marker, trial), tidy_fun = custom)
  expect_equal(names(t2), c("term", "estimate"))
  expect_equal(t2$estimate, unname(coef(lm(age ~ marker, trial))))
  expect_snapshot(tidy_model(lm(age ~ marker, trial), tidy_fun = function(x, ...) data.frame(a = 1)), error = TRUE)
})

test_that("tidy_terms() maps terms to variables, levels and reference rows", {
  d <- trial
  d$flag <- d$death == 1
  d$chr <- ifelse(d$grade == "I", "low", "high")
  m <- lm(age ~ marker + grade + flag + chr, d)
  t <- tidy_terms(m, tidy_model(m))
  expect_equal(t$variable, c("marker", rep("grade", 4), rep("flag", 3), rep("chr", 3)))
  expect_equal(t$var_type, c("continuous", rep("categorical", 4), rep("dichotomous", 3), rep("dichotomous", 3)))
  expect_equal(t$var_class, c("numeric", rep("factor", 4), rep("logical", 3), rep("character", 3)))
  expect_equal(t$var_nlevels, c(NA, rep(3L, 4), rep(2L, 3), rep(2L, 3)))
  expect_equal(t$row_type, c("label", "label", "level", "level", "level", "label", "level", "level", "label", "level", "level"))
  expect_equal(t$header_row, c(NA, TRUE, FALSE, FALSE, FALSE, TRUE, FALSE, FALSE, TRUE, FALSE, FALSE))
  expect_equal(t$reference_row, c(NA, NA, TRUE, FALSE, FALSE, NA, TRUE, FALSE, NA, TRUE, FALSE))
  expect_equal(t$label, c("Marker Level (ng/mL)", "Grade", "I", "II", "III", "flag", "FALSE", "TRUE", "chr", "high", "low"))
  expect_equal(t$term, c("marker", NA, "gradeI", "gradeII", "gradeIII", NA, "flagFALSE", "flagTRUE", NA, "chrhigh", "chrlow"))
  expect_equal(t$contrasts[t$variable == "grade"], rep("contr.treatment", 4))
  expect_equal(t$contrasts_type[t$variable == "grade"], rep("treatment", 4))
  # level N from the model data (observations with a non-missing age and marker)
  used <- d[complete.cases(d[c("age", "marker", "grade", "flag", "chr")]), ]
  expect_equal(t$n_obs[t$variable == "grade"], c(NA, unname(table(used$grade))))
  expect_equal(t$n_obs[t$variable == "flag"], c(NA, sum(!used$flag), sum(used$flag)))
  expect_equal(t$n_obs[1], nrow(used))
  expect_true(all(is.na(t$estimate[t$reference_row %in% TRUE])))
  expect_true(all(is.na(t$estimate[t$header_row %in% TRUE])))
})

test_that("tidy_terms() handles interactions, transformed terms and multi-column terms", {
  m <- lm(marker ~ age * trt + I(age^2) + log(ttdeath) + splines::ns(age, 3), trial)
  t <- tidy_terms(m, tidy_model(m))
  expect_equal(unique(t$variable), c("age", "trt", "I(age^2)", "log(ttdeath)", "splines::ns(age, 3)", "age:trt"))
  expect_equal(t$var_type[t$variable == "age:trt"], c("interaction", "interaction"))
  expect_equal(t$label[t$variable == "age:trt"], c("Age * Chemotherapy Treatment", "Age * Drug B"))
  expect_equal(t$var_label[t$variable == "age:trt"][1], "Age * Chemotherapy Treatment")
  # I() and log() keep the label attribute of their argument
  expect_equal(t$label[t$variable == "I(age^2)"], "Age")
  expect_equal(t$label[t$variable == "log(ttdeath)"], "Months to Death/Censor")
  expect_equal(t$row_type[t$variable == "I(age^2)"], "label")
  ns <- t[t$variable == "splines::ns(age, 3)", ]
  expect_equal(ns$row_type, c("label", "level", "level", "level"))
  expect_equal(ns$label, c("splines::ns(age, 3)", "splines::ns(age, 3)1", "splines::ns(age, 3)2", "splines::ns(age, 3)3"))
  expect_equal(ns$var_type, rep("continuous", 4))
  expect_true(all(is.na(ns$reference_row)))
})

test_that("tidy_terms() follows the contrast coding", {
  d <- trial
  d$grade <- C(d$grade, contr.sum)
  d$stage <- C(d$stage, contr.SAS)
  d$trt <- factor(d$trt)
  contrasts(d$trt) <- contr.helmert(2)
  m <- lm(age ~ grade + stage + trt, d)
  t <- tidy_terms(m, tidy_model(m))
  g <- t[t$variable == "grade", ]
  expect_equal(g$contrasts_type, rep("sum", 4))
  expect_equal(g$label, c("Grade", "I", "II", "III"))
  expect_equal(g$reference_row, c(NA, FALSE, FALSE, TRUE))
  s <- t[t$variable == "stage", ]
  expect_equal(s$contrasts_type, rep("treatment", 5))
  expect_equal(s$reference_row, c(NA, FALSE, FALSE, FALSE, TRUE))
  h <- t[t$variable == "trt", ]
  expect_equal(h$contrasts_type, c("helmert", "helmert"))
  # factor() dropped the label attribute, so the variable name is the label
  expect_equal(h$label, c("trt", "trt1"))
  expect_true(all(is.na(h$reference_row)))
  # a treatment coding with another base level
  d2 <- trial
  d2$grade <- factor(d2$grade)
  contrasts(d2$grade) <- contr.treatment(3, base = 2)
  t2 <- tidy_terms(lm(age ~ grade, d2), tidy_model(lm(age ~ grade, d2)))
  expect_equal(t2$label, c("grade", "I", "II", "III"))
  expect_equal(t2$reference_row, c(NA, FALSE, TRUE, FALSE))
  expect_equal(t2$contrasts[2], "contr.treatment(base=2)")
  expect_equal(contrast_info(contr.poly(3), 3)$contrasts_type, "poly")
  expect_equal(contrast_info(matrix(c(1, 0, 2, 0, 1, 2), 3), 3)$contrasts, "custom")
})

test_that("tidy_terms() applies include, intercept, show_single_row and labels", {
  m <- lm(age ~ trt + marker + grade, trial)
  tidy <- tidy_model(m)
  t <- tidy_terms(m, tidy, include = c("grade", "trt"))
  expect_equal(unique(t$variable), c("grade", "trt"))
  with_int <- tidy_terms(m, tidy, intercept = TRUE)
  expect_equal(with_int$variable[1], "(Intercept)")
  expect_equal(with_int$var_type[1], "intercept")
  expect_equal(with_int$label[1], "(Intercept)")
  single <- tidy_terms(m, tidy, show_single_row = "trt")
  expect_equal(single$label[single$variable == "trt"], "Chemotherapy Treatment")
  expect_equal(single$row_type[single$variable == "trt"], "label")
  expect_equal(single$term[single$variable == "trt"], "trtDrug B")
  relabelled <- tidy_terms(m, tidy, label = list(trt = "Tx", marker = "Marker"))
  expect_equal(relabelled$label[relabelled$row_type == "label"], c("Tx", "Marker", "Grade"))
  expect_snapshot(tidy_terms(m, tidy, show_single_row = "grade"), error = TRUE)
  ref <- tidy_terms(m, tidy, add_estimate_to_reference_rows = TRUE)
  expect_equal(ref$estimate[ref$reference_row %in% TRUE], c(0, 0))
  ref_exp <- tidy_terms(m, tidy_model(m, exponentiate = TRUE), add_estimate_to_reference_rows = TRUE, exponentiate = TRUE)
  expect_equal(ref_exp$estimate[ref_exp$reference_row %in% TRUE], c(1, 1))
})

test_that("events are counted for logistic, Poisson and Cox models", {
  m <- glm(response ~ age + grade, trial, family = binomial)
  t <- tidy_terms(m, tidy_model(m))
  used <- trial[complete.cases(trial[c("response", "age", "grade")]), ]
  expect_equal(t$n_event[t$variable == "age"], sum(used$response))
  expect_equal(t$n_event[t$variable == "grade"], c(NA, unname(tapply(used$response, used$grade, sum))))
  expect_equal(model_events(m, model_design(m))$N_event, sum(used$response))
  cm <- coxph(Surv(ttdeath, death) ~ grade, trial)
  tc <- tidy_terms(cm, tidy_model(cm))
  expect_equal(tc$n_event, c(NA, unname(tapply(trial$death, trial$grade, sum))))
  expect_equal(model_events(cm, model_design(cm))$N_event, sum(trial$death))
  expect_null(model_events(lm(age ~ grade, trial), model_design(lm(age ~ grade, trial))))
  expect_false("n_event" %in% names(tidy_terms(lm(age ~ grade, trial), tidy_model(lm(age ~ grade, trial)))))
})

test_that("coefficients_type() and coefficients_label() follow the model family", {
  expect_equal(coefficients_type(lm(age ~ marker, trial)), "generic")
  expect_equal(coefficients_type(glm(response ~ age, trial, family = binomial)), "logistic")
  expect_equal(coefficients_type(glm(response ~ age, trial, family = binomial("log"), start = c(-1, 0))), "relative_risk")
  expect_equal(coefficients_type(glm(response ~ age, trial, family = binomial("cloglog"))), "prop_hazard")
  expect_equal(coefficients_type(glm(death ~ age, trial, family = poisson)), "poisson")
  expect_equal(coefficients_type(glm(death ~ age, trial, family = quasipoisson)), "poisson")
  expect_equal(coefficients_type(glm(age ~ marker, trial, family = gaussian)), "generic")
  expect_equal(coefficients_type(coxph(Surv(ttdeath, death) ~ age, trial)), "prop_hazard")
  expect_equal(coefficients_label("generic", FALSE), "Beta")
  expect_equal(coefficients_label("generic", TRUE), "exp(Beta)")
  expect_equal(coefficients_label("logistic", FALSE), "log(OR)")
  expect_equal(coefficients_label("logistic", TRUE), "OR")
  expect_equal(coefficients_label("poisson", TRUE), "IRR")
  expect_equal(coefficients_label("relative_risk", FALSE), "log(RR)")
  expect_equal(coefficients_label("prop_hazard", TRUE), "HR")
})

test_that("the tidier handles matrix contrasts, intercept-free factors and lone interactions", {
  expect_equal(
    contrast_info(contr.treatment(3), 3),
    list(contrasts = "contr.treatment", contrasts_type = "treatment", reference = 1L)
  )
  # without an intercept every level of grade has a column, so there is no reference row
  m <- lm(age ~ grade - 1, trial)
  b <- tbl_regression(m)$table_body
  expect_equal(b$estimate[b$row_type == "level"], unname(coef(m)))
  expect_false(any(b$reference_row %in% TRUE))
  expect_equal(b$contrasts_type[b$row_type == "label"], "no.contrast")
  # an interaction without main effects is typed as one
  bi <- tbl_regression(lm(age ~ marker:grade, trial))$table_body
  expect_equal(bi$var_type[bi$row_type == "label"], "interaction")
})

test_that("model_events() counts events for factor and matrix responses", {
  used <- trial[complete.cases(trial[c("age", "response")]), ]
  mf <- glm(factor(response) ~ age, used, family = binomial)
  expect_equal(model_events(mf, model_design(mf))$N_event, sum(used$response == 1))
  mm <- glm(cbind(response, 1 - response) ~ age, used, family = binomial)
  expect_equal(model_events(mm, model_design(mm))$N_event, sum(used$response == 1))
})
