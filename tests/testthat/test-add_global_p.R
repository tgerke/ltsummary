skip_if_not_installed("survival")
library(survival)

test_that("global_pvalue_fun() reproduces type III tests from direct refits", {
  # glm: likelihood-ratio test, identical to drop1() when there are no interactions
  m <- glm(response ~ age + grade, trial, family = binomial)
  g <- global_pvalue_fun(m)
  d1 <- drop1(m, test = "Chisq")
  expect_equal(names(g), c("term", "df", "statistic", "p.value"))
  expect_equal(g$term, c("age", "grade"))
  expect_equal(g$df, c(1, 2))
  expect_equal(g$statistic, d1$LRT[-1])
  expect_equal(g$p.value, d1$`Pr(>Chi)`[-1])
  # lm: F test on the term's coefficients, the same as refitting without them
  m2 <- lm(age ~ marker + grade + trt, trial)
  g2 <- global_pvalue_fun(m2)
  expect_equal(g2$p.value, drop1(m2, test = "F")$`Pr(>F)`[-1])
  # with an interaction, a main effect is tested with the interaction kept (type III)
  m3 <- lm(marker ~ age * trt + grade, trial)
  g3 <- global_pvalue_fun(m3)
  expect_equal(g3$term, c("age", "trt", "grade", "age:trt"))
  X <- model.matrix(m3)
  refit <- lm(model.response(model.frame(m3)) ~ X[, -which(attr(X, "assign") == 1)] - 1)
  f <- ((deviance(refit) - deviance(m3)) / 1) / (deviance(m3) / df.residual(m3))
  expect_equal(g3$statistic[1], f)
  expect_equal(g3$p.value[1], pf(f, 1, df.residual(m3), lower.tail = FALSE))
  # coxph: likelihood-ratio test from a refit on the model matrix
  cm <- coxph(Surv(ttdeath, death) ~ age + grade, trial)
  gc <- global_pvalue_fun(cm)
  reduced <- coxph(Surv(ttdeath, death) ~ age, trial)
  lr <- 2 * (cm$loglik[2] - reduced$loglik[2])
  expect_equal(gc$statistic[2], lr)
  expect_equal(gc$p.value[2], pchisq(lr, 2, lower.tail = FALSE))
  # type II respects marginality: the main effects of an interaction are not tested
  expect_equal(global_pvalue_fun(m3, type = "II")$term, c("grade", "age:trt"))
  expect_equal(global_pvalue_fun(m3, type = "II")$p.value, drop1(m3, test = "F")$`Pr(>F)`[-1])
  expect_snapshot(global_pvalue_fun(m, type = "IV"), error = TRUE)
})

test_that("global_pvalue_fun() matches car::Anova(type = 'III')", {
  skip_if_not_installed("car")
  models <- list(
    glm(response ~ age * trt + grade, trial, family = binomial),
    lm(marker ~ age * trt + grade, trial),
    coxph(Surv(ttdeath, death) ~ age * trt + grade, trial)
  )
  for (m in models) {
    mine <- global_pvalue_fun(m)
    car <- car::Anova(m, type = "III")
    pcol <- grep("^Pr", names(car), value = TRUE)
    expect_equal(mine$p.value, unname(car[[pcol]][match(mine$term, rownames(car))]), tolerance = 1e-10)
  }
})

test_that("add_global_p() puts the global p-value on the label row", {
  m <- glm(response ~ age + grade + marker, trial, family = binomial)
  x <- tbl_regression(m) |> add_global_p()
  g <- global_pvalue_fun(m)
  b <- x$table_body
  expect_equal(b$p.value[b$row_type == "label"], g$p.value)
  expect_true(all(is.na(b$p.value[b$row_type == "level"])))
  expect_equal(as.data.frame(x, col_labels = FALSE)$p.value[1:3], style_pvalue(g$p.value[1:2])[c(1, 2, NA)])
  expect_equal(names(x$stats$add_global_p), c("term", "df", "statistic", "p.value"))
  expect_equal(names(x$call_list), c("tbl_regression", "add_global_p"))
  kept <- tbl_regression(m) |> add_global_p(keep = TRUE)
  expect_equal(kept$table_body$p.value[kept$row_type == "level"], tbl_regression(m)$table_body$p.value[kept$row_type == "level"])
  expect_equal(kept$table_body$p.value[2], g$p.value[2])
  subset <- tbl_regression(m) |> add_global_p(include = grade)
  expect_equal(subset$table_body$p.value[1], tbl_regression(m)$table_body$p.value[1])
  expect_equal(subset$table_body$p.value[2], g$p.value[2])
  expect_identical(add_global_p(tbl_regression(m), include = character())$table_body, tbl_regression(m)$table_body)
  expect_snapshot(snap_body(x))
})

test_that("add_global_p() accepts another anova_fun and creates the p-value column if needed", {
  m <- lm(age ~ marker + grade, trial)
  custom <- function(x, ...) data.frame(term = c("marker", "grade"), p.value = c(0.01, 0.5))
  x <- tbl_regression(m) |> add_global_p(anova_fun = custom)
  expect_equal(x$table_body$p.value[x$table_body$row_type == "label"], c(0.01, 0.5))
  custom_tidy <- function(x, ...) data.frame(term = names(coef(x)), estimate = coef(x))
  no_p <- tbl_regression(m, tidy_fun = custom_tidy)
  expect_false("p.value" %in% names(no_p$table_body))
  expect_equal(cols_to_show(no_p), c("label", "estimate"))
  with_p <- add_global_p(no_p)
  expect_equal(with_p$table_body$p.value[1], global_pvalue_fun(m)$p.value[1])
  expect_equal(cols_to_show(with_p), c("label", "estimate", "p.value"))
  expect_snapshot(add_global_p(tbl_regression(m), anova_fun = function(x, ...) stop("no anova")), error = TRUE)
  expect_snapshot(add_global_p(tbl_regression(m), anova_fun = function(x, ...) data.frame(p = 1)), error = TRUE)
  expect_snapshot(add_global_p(tbl_regression(m), keep = "yes"), error = TRUE)
  expect_snapshot(add_global_p(tbl_summary(trial, include = age)), error = TRUE)
})

test_that("global_pvalue_fun() handles aliased terms, Wald tests, strata and single-term models", {
  aliased <- lm(age ~ marker + I(2 * marker), trial)
  g <- global_pvalue_fun(aliased)
  expect_equal(g$df, c(1, 0))
  expect_true(is.na(g$p.value[2]))
  # a survreg model gets the Wald chi-square of each term's coefficients
  sr <- survreg(Surv(ttdeath, death) ~ age + grade, trial)
  w <- global_pvalue_fun(sr)
  b <- coef(sr)[c("gradeII", "gradeIII")]
  V <- vcov(sr)[names(b), names(b)]
  chisq <- as.numeric(t(b) %*% solve(V) %*% b)
  expect_equal(w$statistic[2], chisq)
  expect_equal(w$p.value[2], pchisq(chisq, 2, lower.tail = FALSE))
  # a strata() term has no coefficients; a single term is tested against the null model
  cs <- coxph(Surv(ttdeath, death) ~ age + strata(grade), trial)
  s <- global_pvalue_fun(cs)
  expect_equal(s$term, c("age", "strata(grade)"))
  expect_equal(s$df, c(1, 0))
  one <- coxph(Surv(ttdeath, death) ~ age, trial)
  o <- global_pvalue_fun(one)
  expect_equal(o$statistic, 2 * diff(one$loglik))
  expect_equal(o$p.value, pchisq(2 * diff(one$loglik), 1, lower.tail = FALSE))
})
