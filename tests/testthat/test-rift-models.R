skip_if_not_installed("survival")
library(survival)
z <- qnorm(0.975)
d <- trial
d$.exposure <- factor(d$trt)
d$.outcome <- d$response
d$.time <- d$ttdeath
d$.event <- d$death
d$.event_compete <- d$death
fenv <- rift_model_env(globalenv())
fit_type <- function(type, confounders = "", data = d, ci = 0.95, arguments = list()) {
  rift_fit(type, data, confounders, ci, arguments, fenv)
}
row_of <- function(res, level = "Drug B") res[res$level == level, ]

test_that("each comparative type is the model's coefficient on the reported scale", {
  cox <- coxph(Surv(ttdeath, death) ~ trt + age, trial)
  hr <- row_of(fit_type("hr", "+ age"))
  expect_equal(hr$estimate, exp(coef(cox)[["trtDrug B"]]))
  se <- sqrt(vcov(cox)["trtDrug B", "trtDrug B"])
  expect_equal(hr$conf.low, exp(coef(cox)[["trtDrug B"]] - z * se), ignore_attr = TRUE)
  expect_equal(hr$std.error, se, ignore_attr = TRUE)
  # robust variance on request
  coxr <- coxph(Surv(ttdeath, death) ~ trt, trial, robust = TRUE)
  hrr <- row_of(fit_type("hr", arguments = list(robust = TRUE)))
  expect_equal(hrr$conf.low, exp(coef(coxr)[["trtDrug B"]] - z * sqrt(vcov(coxr)["trtDrug B", "trtDrug B"])), ignore_attr = TRUE)
  # strata() and offset() resolve through the formula environment
  coxs <- coxph(Surv(ttdeath, death) ~ trt + strata(grade), trial)
  expect_equal(row_of(fit_type("hr", "+ strata(grade)"))$estimate, exp(coef(coxs)[["trtDrug B"]]))

  lg <- glm(response ~ trt + grade, trial, family = binomial)
  or <- row_of(fit_type("or", "+ grade"))
  expect_equal(or$estimate, exp(coef(lg)[["trtDrug B"]]))
  expect_equal(or$conf.low, exp(confint(lg)["trtDrug B", 1]), ignore_attr = TRUE)

  pois <- glm(response ~ trt + offset(log(ttdeath)), trial, family = poisson)
  irr <- row_of(fit_type("irr", "+ offset(log(ttdeath))"))
  expect_equal(irr$estimate, exp(coef(pois)[["trtDrug B"]]))
  expect_equal(irr$conf.high, exp(confint(pois)["trtDrug B", 2]), ignore_attr = TRUE)
  pois2 <- glm(response ~ trt, trial, family = poisson)
  rob <- row_of(fit_type("irrrob"))
  expect_equal(rob$estimate, exp(coef(pois2)[["trtDrug B"]]))
  expect_equal(rob$std.error, sqrt(vcov_sandwich(pois2)["trtDrug B", "trtDrug B"]), ignore_attr = TRUE)
  expect_equal(rob$conf.low, exp(coef(pois2)[["trtDrug B"]] - z * rob$std.error), ignore_attr = TRUE)

  dm <- d
  dm$.outcome <- dm$marker
  lin <- lm(marker ~ trt + age, trial)
  diff <- row_of(fit_type("diff", "+ age", dm, ci = 0.9))
  expect_equal(diff$estimate, coef(lin)[["trtDrug B"]])
  expect_equal(diff$conf.low, confint(lin, level = 0.9)["trtDrug B", 1], ignore_attr = TRUE)
  fold <- row_of(fit_type("fold", data = dm))
  gl <- glm(marker ~ trt, trial, family = gaussian(link = "log"))
  expect_equal(fold$estimate, exp(coef(gl)[["trtDrug B"]]))
  foldlog <- row_of(fit_type("foldlog", data = dm))
  ll <- lm(log(marker) ~ trt, trial)
  expect_equal(foldlog$estimate, exp(coef(ll)[["trtDrug B"]]))
  expect_equal(foldlog$conf.high, exp(confint(ll)["trtDrug B", 2]), ignore_attr = TRUE)

  rr <- row_of(fit_type("rr", "+ grade"))
  expect_equal(rr$estimate, rift_risk_ratio(trial, "response", "trt", adj.vars = "grade")$estimate)
  rd <- row_of(fit_type("rd", arguments = list(approach = "robpoisson")))
  expect_equal(rd$estimate, rift_risk_difference(trial, "response", "trt", approach = "robpoisson")$estimate)
  expect_equal(names(rr), c("level", "estimate", "std.error", "statistic", "p.value", "conf.low", "conf.high"))
})

test_that("a numeric exposure gives the per-unit trend", {
  dt <- d
  dt$.exposure <- dt$age
  cox <- coxph(Surv(ttdeath, death) ~ age, trial)
  tr <- fit_type("hr", data = dt)
  expect_equal(tr$level, "")
  expect_equal(tr$estimate, exp(coef(cox)[["age"]]))
  lin <- lm(response ~ age, trial)
  expect_equal(fit_type("diff", data = dt)$estimate, coef(lin)[["age"]])
  lb <- glm(response ~ age, trial, family = binomial("log"), start = coef(glm(response ~ age, trial, family = poisson)))
  expect_equal(fit_type("rr", data = dt, arguments = list(approach = "glm_startp"))$estimate, exp(coef(lb)[["age"]]))
  expect_error(fit_type("rr", data = dt), "categorical exposure")
})

test_that("the joint model has a single reference and the strata read their own coefficients", {
  dj <- d
  dj$.exposure <- factor(paste(dj$grade, dj$trt, sep = "\r"))
  res <- fit_type("hr", "+ age", dj)
  cox <- coxph(Surv(ttdeath, death) ~ joint + age, transform(trial, joint = factor(paste(grade, trt))))
  expect_equal(row_of(res, paste("II", "Drug B", sep = "\r"))$estimate, exp(coef(cox)[["jointII Drug B"]]))
  expect_equal(row_of(res, paste("I", "Drug B", sep = "\r"))$estimate, exp(coef(cox)[["jointI Drug B"]]))
  expect_false(paste("I", "Drug A", sep = "\r") %in% res$level)
})

test_that("survival contrasts use the table's curves", {
  res <- rift_fit_survdiff("survdiff", d, 0.95, list(timepoint = 12), NULL, FALSE, fenv)
  ref <- rift_survival_difference(Surv(ttdeath, death) ~ trt, trial, time = 12)
  expect_equal(res$level, "Drug B")
  expect_equal(res$estimate, ref$estimate)
  expect_equal(res$conf.low, ref$conf.low)
  ratio <- rift_fit_survdiff("cumincratio", d, 0.9, list(timepoint = 12, approach = "mover"), NULL, FALSE, fenv)
  ref2 <- rift_survival_ratio(Surv(ttdeath, death) ~ trt, trial, time = 12, estimand = "cuminc", conf.level = 0.9)
  expect_equal(ratio$estimate, ref2$estimate)
  expect_equal(ratio$conf.high, ref2$conf.high)
  sq <- rift_fit_survdiff("survdiff", d, 0.95, list(timepoint = 12, approach = "squareadd"), NULL, FALSE, fenv)
  expect_equal(sq$std.error, rift_survival_difference(Surv(ttdeath, death) ~ trt, trial, time = 12, approach = "squareadd")$std.error)
  expect_error(rift_fit_survdiff("survdiff", d, 0.95, list(), NULL, FALSE, fenv), "`timepoint`")
  one <- d[d$trt == "Drug A", ]
  expect_error(rift_fit_survdiff("survdiff", one, 0.95, list(timepoint = 12), NULL, FALSE, fenv), "at least two exposure levels")
})

test_that("rift_model_cells() writes the reference, the estimates, -- and the nmin text", {
  res <- data.frame(level = c("b", "c"), estimate = c(1.5, NA), std.error = c(0.2, NA), statistic = c(2, NA),
                    p.value = c(0.04, NA), conf.low = c(1.1, NA), conf.high = c(2.0, NA))
  cells <- rift_model_cells(res, c("a", "b", "c", "d"), c(TRUE, FALSE, FALSE, FALSE), ratio = TRUE, digits = 2,
                            decrease = NULL, scale = 1, suffix = "", to = ", ", reference_label = "(reference)",
                            nmin = 0, counts = c(a = 5L, b = 5L, c = 5L), error = NA)
  expect_equal(vapply(cells, `[[`, character(1), "cell"), c("1 (reference)", "1.50 (1.10, 2.00)", "--", "--"))
  expect_equal(cells[[2]]$stats$p.value, 0.04)
  expect_equal(cells[[2]]$fmt$p.value, "0.040")
  expect_equal(cells[[1]]$stats$estimate, 1)
  sparse <- rift_model_cells(res, c("a", "b"), c(TRUE, FALSE), FALSE, 0, NULL, 100, "%", ", ", "(ref)", nmin = 10,
                             counts = c(a = 3L, b = 20L), error = NA)
  expect_equal(sparse[[1]]$cell, "-- (<10)")
  expect_equal(sparse[[2]]$cell, "150% (110, 200)")
  none <- rift_model_cells(NULL, c("a", "b"), c(TRUE, FALSE), TRUE, 2, NULL, 1, "", ", ", "(reference)", 0, c(a = 1L, b = 1L), "boom")
  expect_equal(none[[2]]$cell, "--")
  expect_error(rift_formula(".outcome", "+ age )", fenv), "`confounders` column")
})
