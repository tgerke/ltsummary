skip_if_not_installed("survival")
library(survival)
z <- qnorm(0.975)

test_that("survdiff_from_estimates() applies MOVER, square-and-add and the log scale", {
  # hand numbers: a reference level and two others
  e <- c(0.80, 0.60, 0.90)
  l <- c(0.70, 0.45, 0.82)
  u <- c(0.87, 0.72, 0.95)
  se <- c(0.04, 0.07, 0.03)
  m <- survdiff_from_estimates(e, l, u, se, "diff", "mover", 0.95)
  d <- e[2:3] - e[1]
  lo <- d - sqrt((e[2:3] - l[2:3])^2 + (u[1] - e[1])^2)
  hi <- d + sqrt((u[2:3] - e[2:3])^2 + (e[1] - l[1])^2)
  expect_equal(m$estimate, d)
  expect_equal(m$conf.low, lo)
  expect_equal(m$conf.high, hi)
  expect_equal(m$std.error, (hi - lo) / (2 * z))
  expect_equal(m$statistic, d / m$std.error)
  expect_equal(m$p.value, 2 * pnorm(-abs(m$statistic)))
  s <- survdiff_from_estimates(e, l, u, se, "diff", "squareadd", 0.9)
  se_d <- sqrt(se[2:3]^2 + se[1]^2)
  expect_equal(s$std.error, se_d)
  expect_equal(s$conf.low, d - qnorm(0.95) * se_d)
  expect_equal(s$conf.high, d + qnorm(0.95) * se_d)
  r <- survdiff_from_estimates(e, l, u, se, "ratio", "mover", 0.95)
  le <- log(e)
  ll <- log(l)
  lu <- log(u)
  ld <- le[2:3] - le[1]
  expect_equal(r$estimate, e[2:3] / e[1])
  expect_equal(r$conf.low, exp(ld - sqrt((le[2:3] - ll[2:3])^2 + (lu[1] - le[1])^2)))
  expect_equal(r$conf.high, exp(ld + sqrt((lu[2:3] - le[2:3])^2 + (le[1] - ll[1])^2)))
  expect_equal(r$std.error, (log(r$conf.high) - log(r$conf.low)) / (2 * z))
})

fit_trt <- survfit(Surv(ttdeath, death) ~ trt, trial)
s12 <- summary(fit_trt, times = 12, extend = TRUE)

test_that("rift_survival_difference() contrasts the Kaplan-Meier estimates at a time", {
  res <- rift_survival_difference(Surv(ttdeath, death) ~ trt, trial, time = 12)
  expect_equal(names(res), c("level", "reference", "estimate", "std.error", "statistic", "p.value", "conf.low", "conf.high", "method"))
  expect_equal(res$level, "Drug B")
  expect_equal(res$reference, "Drug A")
  e <- s12$surv
  l <- s12$lower
  u <- s12$upper
  expect_equal(res$estimate, e[2] - e[1])
  expect_equal(res$conf.low, e[2] - e[1] - sqrt((e[2] - l[2])^2 + (u[1] - e[1])^2))
  expect_equal(res$conf.high, e[2] - e[1] + sqrt((u[2] - e[2])^2 + (e[1] - l[1])^2))
  expect_equal(res$method, "Survival difference (MOVER)")
  # the same from the fitted object, whose own level is used
  expect_equal(rift_survival_difference(fit_trt, time = 12), res)
  sq <- rift_survival_difference(fit_trt, time = 12, approach = "squareadd")
  se <- sqrt(s12$std.err[2]^2 + s12$std.err[1]^2)
  expect_equal(sq$std.error, se)
  expect_equal(sq$conf.low, e[2] - e[1] - z * se)
  expect_equal(sq$method, "Survival difference (Z-test)")
  # another level: the limits of the fit are used
  fit90 <- survfit(Surv(ttdeath, death) ~ trt, trial, conf.int = 0.9)
  s90 <- summary(fit90, times = 12, extend = TRUE)
  r90 <- rift_survival_difference(Surv(ttdeath, death) ~ trt, trial, time = 12, conf.level = 0.9)
  expect_equal(r90$conf.high, s90$surv[2] - s90$surv[1] + sqrt((s90$upper[2] - s90$surv[2])^2 + (s90$surv[1] - s90$lower[1])^2))
  expect_equal(rift_survival_difference(fit90, time = 12), r90)
  expect_error(rift_survival_difference(fit90, time = 12, conf.level = 0.95), "conf.int = 0.9")
})

test_that("the cumulative incidence contrast is the survival contrast with the sign and limits reversed", {
  sd <- rift_survival_difference(fit_trt, time = 12)
  cd <- rift_survival_difference(fit_trt, time = 12, estimand = "cuminc")
  expect_equal(cd$estimate, -sd$estimate)
  expect_equal(cd$conf.low, -sd$conf.high)
  expect_equal(cd$conf.high, -sd$conf.low)
  expect_equal(cd$method, "Cumulative incidence difference (MOVER)")
  cr <- rift_survival_ratio(fit_trt, time = 12, estimand = "cuminc")
  c_est <- 1 - s12$surv
  c_low <- 1 - s12$upper
  c_high <- 1 - s12$lower
  lc <- log(c_est[2]) - log(c_est[1])
  expect_equal(cr$estimate, c_est[2] / c_est[1])
  expect_equal(cr$conf.low, exp(lc - sqrt((log(c_est[2]) - log(c_low[2]))^2 + (log(c_high[1]) - log(c_est[1]))^2)))
  expect_equal(cr$method, "Cumulative incidence ratio (MOVER)")
  sr <- rift_survival_ratio(Surv(ttdeath, death) ~ trt, trial, time = 12)
  expect_equal(sr$estimate, s12$surv[2] / s12$surv[1])
  expect_equal(sr$method, "Survival ratio (MOVER)")
})

test_that("three levels give two rows, and competing events use the Aalen-Johansen state", {
  fit_grade <- survfit(Surv(ttdeath, death) ~ grade, trial)
  res <- rift_survival_difference(fit_grade, time = 18)
  s <- summary(fit_grade, times = 18, extend = TRUE)
  expect_equal(res$level, c("II", "III"))
  expect_equal(res$estimate, s$surv[2:3] - s$surv[1])
  set.seed(1123)
  trial2 <- trial
  trial2$death_cr <- factor(ifelse(
    trial2$death == 0, "censor",
    ifelse(runif(nrow(trial2)) < 0.5, "death from cancer", "death other causes")
  ))
  fit_cr <- survfit(Surv(ttdeath, death_cr) ~ trt, trial2)
  sc <- summary(fit_cr, times = 12, extend = TRUE)
  j <- match("death other causes", sc$states)
  cr <- rift_survival_difference(fit_cr, time = 12, estimand = "cuminc", state = "death other causes")
  e <- sc$pstate[, j]
  l <- sc$lower[, j]
  u <- sc$upper[, j]
  expect_equal(cr$estimate, e[2] - e[1])
  expect_equal(cr$conf.low, e[2] - e[1] - sqrt((e[2] - l[2])^2 + (u[1] - e[1])^2))
  expect_message(first <- rift_survival_difference(fit_cr, time = 12, estimand = "cuminc"), "death from cancer")
  expect_equal(first$estimate, unname(sc$pstate[2, 2] - sc$pstate[1, 2]))
  expect_error(rift_survival_difference(fit_cr, time = 12), "estimand = \"cuminc\"")
  expect_error(rift_survival_difference(fit_cr, time = 12, estimand = "cuminc", state = "other"), "not a state")
  expect_error(rift_survival_difference(fit_trt, time = 12, state = "x"), "competing-events")
})

test_that("the input is validated", {
  expect_error(rift_survival_difference(Surv(ttdeath, death) ~ 1, trial, time = 12), "exactly one stratifying")
  expect_error(rift_survival_difference(Surv(ttdeath, death) ~ trt + grade, trial, time = 12), "exactly one stratifying")
  one <- trial
  one$arm <- factor("a")
  expect_error(rift_survival_difference(Surv(ttdeath, death) ~ arm, one, time = 12), "at least two levels")
  expect_error(rift_survival_difference(fit_trt), "`time`")
  expect_error(rift_survival_difference(fit_trt, time = c(1, 2)), "`time`")
  expect_error(rift_survival_difference("fit", time = 12), "formula or a survfit")
  expect_error(rift_survival_difference(Surv(ttdeath, death) ~ trt, time = 12), "`data`")
  expect_error(rift_survival_difference(fit_trt, time = 12, estimand = "risk"), "`estimand`")
  expect_error(rift_survival_difference(fit_trt, time = 12, approach = "wald"), "`approach`")
  expect_error(rift_survival_difference(survfit(coxph(Surv(ttdeath, death) ~ age, trial)), time = 12), "survfitcox")
})

test_that("the square-and-add difference reproduces cardx", {
  skip_if_not_installed("cardx")
  skip_if_not(exists("ard_survival_survfit_diff", asNamespace("cardx")))
  skip_if_not_installed("broom")
  ard <- as.data.frame(cardx::ard_survival_survfit_diff(fit_trt, times = 12))
  value <- function(name) ard$stat[ard$stat_name == name][[1]]
  sq <- rift_survival_difference(fit_trt, time = 12, approach = "squareadd")
  # cardx subtracts the level from the reference
  expect_equal(sq$estimate, -value("estimate"))
  expect_equal(sq$std.error, value("std.error"))
  expect_equal(sq$conf.low, -value("conf.high"))
  expect_equal(sq$conf.high, -value("conf.low"))
  expect_equal(sq$p.value, value("p.value"))
})
