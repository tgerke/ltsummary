# trial: response is 0/1 with 7 missing values; trt has two levels
d <- trial[!is.na(trial$response), ]
tab <- table(d$trt, d$response)
n1 <- sum(tab["Drug A", ])
n2 <- sum(tab["Drug B", ])
p1 <- tab["Drug A", "1"] / n1
p2 <- tab["Drug B", "1"] / n2
z <- qnorm(0.975)

test_that("without covariates, marginal standardization gives the crude risk ratio with Katz limits", {
  rr <- rift_risk_ratio(trial, "response", "trt")
  expect_equal(names(rr), c("level", "reference", "estimate", "std.error", "statistic", "p.value", "conf.low", "conf.high", "method"))
  expect_equal(rr$level, "Drug B")
  expect_equal(rr$reference, "Drug A")
  expect_equal(rr$estimate, unname(p2 / p1))
  # the delta method on the saturated logistic model is the Katz variance
  se_log <- sqrt((1 - p1) / (n1 * p1) + (1 - p2) / (n2 * p2))
  # glm stops iterating at a deviance change of 1e-8, which leaves the
  # covariance a few 1e-7 away from the closed form
  expect_equal(rr$std.error, unname(se_log), tolerance = 1e-5)
  expect_equal(rr$conf.low, unname(p2 / p1 * exp(-z * se_log)), tolerance = 1e-5)
  expect_equal(rr$conf.high, unname(p2 / p1 * exp(z * se_log)), tolerance = 1e-5)
  expect_equal(rr$statistic, unname(log(p2 / p1) / se_log), tolerance = 1e-5)
  expect_equal(rr$p.value, unname(2 * pnorm(-abs(log(p2 / p1) / se_log))), tolerance = 1e-5)
  expect_equal(rr$method, "Risk ratio (marginal standardization, delta method)")

  rd <- rift_risk_difference(trial, "response", "trt")
  expect_equal(rd$estimate, unname(p2 - p1))
  se_d <- sqrt(p1 * (1 - p1) / n1 + p2 * (1 - p2) / n2)
  expect_equal(rd$std.error, unname(se_d), tolerance = 1e-5)
  expect_equal(rd$conf.low, unname(p2 - p1 - z * se_d), tolerance = 1e-5)
  expect_equal(rd$conf.high, unname(p2 - p1 + z * se_d), tolerance = 1e-5)
  expect_equal(rd$method, "Risk difference (marginal standardization, delta method)")
})

test_that("with covariates, the delta-method standard error matches a numerical gradient", {
  fit <- glm(response ~ trt + grade + age, d, family = binomial)
  mf <- model.frame(fit)
  tt <- delete.response(terms(fit))
  risk_at <- function(beta, lvl) {
    mf2 <- mf
    mf2$trt <- factor(lvl, levels = c("Drug A", "Drug B"))
    mean(plogis(drop(model.matrix(tt, mf2) %*% beta)))
  }
  beta <- coef(fit)
  numerical_se <- function(f) {
    h <- 1e-6
    grad <- vapply(seq_along(beta), function(j) {
      up <- beta
      up[j] <- up[j] + h
      down <- beta
      down[j] <- down[j] - h
      (f(up) - f(down)) / (2 * h)
    }, numeric(1))
    sqrt(drop(t(grad) %*% vcov(fit) %*% grad))
  }
  log_rr <- function(b) log(risk_at(b, "Drug B") / risk_at(b, "Drug A"))
  rr <- rift_risk_ratio(trial, "response", "trt", adj.vars = c("grade", "age"))
  expect_equal(log(rr$estimate), log_rr(beta))
  expect_equal(rr$std.error, numerical_se(log_rr), tolerance = 1e-6)
  expect_equal(rr$conf.low, exp(log_rr(beta) - z * numerical_se(log_rr)), tolerance = 1e-6)
  rd_fun <- function(b) risk_at(b, "Drug B") - risk_at(b, "Drug A")
  rd <- rift_risk_difference(trial, "response", "trt", adj.vars = c("grade", "age"), conf.level = 0.9)
  expect_equal(rd$estimate, rd_fun(beta))
  expect_equal(rd$std.error, numerical_se(rd_fun), tolerance = 1e-6)
  expect_equal(rd$conf.high, rd_fun(beta) + qnorm(0.95) * numerical_se(rd_fun), tolerance = 1e-6)
})

test_that("a three-level exposure gives one row per level against the first", {
  rr <- rift_risk_ratio(trial, "response", "grade")
  expect_equal(rr$level, c("II", "III"))
  expect_equal(rr$reference, c("I", "I"))
  tab3 <- table(d$grade, d$response)
  p <- tab3[, "1"] / rowSums(tab3)
  expect_equal(rr$estimate, unname(p[c("II", "III")] / p[["I"]]))
})

test_that("the binomial and Poisson approaches are the models' Wald estimates", {
  # log-binomial without covariates converges from glm's own start
  fit_log <- glm(response ~ trt, d, family = binomial("log"))
  rr <- rift_risk_ratio(trial, "response", "trt", approach = "glm")
  se <- sqrt(vcov(fit_log)["trtDrug B", "trtDrug B"])
  expect_equal(rr$estimate, exp(coef(fit_log)[["trtDrug B"]]))
  expect_equal(rr$std.error, unname(se))
  expect_equal(rr$conf.low, exp(coef(fit_log)[["trtDrug B"]] - z * se), ignore_attr = TRUE)
  expect_equal(rr$method, "Risk ratio (log-binomial model)")

  fit_id <- glm(response ~ trt, d, family = binomial("identity"))
  rd <- rift_risk_difference(trial, "response", "trt", approach = "glm")
  expect_equal(rd$estimate, coef(fit_id)[["trtDrug B"]])
  expect_equal(rd$conf.high, coef(fit_id)[["trtDrug B"]] + z * sqrt(vcov(fit_id)["trtDrug B", "trtDrug B"]), ignore_attr = TRUE)
  expect_equal(rd$method, "Risk difference (identity-binomial model)")

  # with a covariate, the Poisson starting values
  start <- coef(glm(response ~ trt + age, d, family = poisson))
  fit_start <- glm(response ~ trt + age, d, family = binomial("log"), start = start)
  rrs <- rift_risk_ratio(trial, "response", "trt", adj.vars = "age", approach = "glm_startp")
  expect_equal(rrs$estimate, exp(coef(fit_start)[["trtDrug B"]]))
  expect_equal(rrs$std.error, sqrt(vcov(fit_start)["trtDrug B", "trtDrug B"]), ignore_attr = TRUE)
  expect_equal(rrs$method, "Risk ratio (log-binomial model, Poisson starting values)")

  fit_p <- glm(response ~ trt + grade, d, family = poisson)
  V <- vcov_sandwich(fit_p)
  rob <- rift_risk_ratio(trial, "response", "trt", adj.vars = "grade", approach = "robpoisson")
  expect_equal(rob$estimate, exp(coef(fit_p)[["trtDrug B"]]))
  expect_equal(rob$std.error, sqrt(V["trtDrug B", "trtDrug B"]), ignore_attr = TRUE)
  expect_equal(rob$conf.high, exp(coef(fit_p)[["trtDrug B"]] + z * sqrt(V["trtDrug B", "trtDrug B"])), ignore_attr = TRUE)
  expect_equal(rob$method, "Risk ratio (Poisson model, robust variance)")
  fit_pi <- glm(response ~ trt, d, family = poisson("identity"))
  robd <- rift_risk_difference(trial, "response", "trt", approach = "robpoisson")
  expect_equal(robd$estimate, coef(fit_pi)[["trtDrug B"]])
  expect_equal(robd$std.error, sqrt(vcov_sandwich(fit_pi)["trtDrug B", "trtDrug B"]), ignore_attr = TRUE)
})

test_that("the estimates match the risks package", {
  skip_if_not_installed("risks", "0.4.3")
  skip_if_not_installed("broom")
  compare <- function(mine, theirs) {
    tidy <- broom::tidy(theirs, conf.int = TRUE, exponentiate = TRUE)
    row <- tidy[tidy$term == "trtDrug B", ]
    expect_equal(mine$estimate, row$estimate, tolerance = 1e-6)
    expect_equal(mine$conf.low, row$conf.low, tolerance = 1e-6)
    expect_equal(mine$conf.high, row$conf.high, tolerance = 1e-6)
  }
  compare(
    rift_risk_ratio(trial, "response", "trt", adj.vars = "grade"),
    risks::riskratio(response ~ trt + grade, data = d, approach = "margstd_delta")
  )
  compare(
    rift_risk_ratio(trial, "response", "trt", adj.vars = "grade", approach = "robpoisson"),
    risks::riskratio(response ~ trt + grade, data = d, approach = "robpoisson")
  )
  compare(
    rift_risk_ratio(trial, "response", "trt", adj.vars = "age", approach = "glm_startp"),
    risks::riskratio(response ~ trt + age, data = d, approach = "glm_startp")
  )
  rd <- rift_risk_difference(trial, "response", "trt", adj.vars = "grade")
  tidy <- broom::tidy(risks::riskdiff(response ~ trt + grade, data = d, approach = "margstd_delta"), conf.int = TRUE)
  row <- tidy[tidy$term == "trtDrug B", ]
  expect_equal(rd$estimate, row$estimate, tolerance = 1e-6)
  expect_equal(rd$conf.low, row$conf.low, tolerance = 1e-6)
})

test_that("the outcome is recognised as 0/1, logical, yes/no or by value", {
  base <- rift_risk_ratio(trial, "response", "trt")$estimate
  dl <- trial
  dl$response <- dl$response == 1
  expect_equal(rift_risk_ratio(dl, "response", "trt")$estimate, base)
  dy <- trial
  dy$response <- factor(ifelse(dy$response == 1, "yes", "no"))
  expect_equal(rift_risk_ratio(dy, "response", "trt")$estimate, base)
  df <- trial
  df$response <- factor(ifelse(df$response == 1, "responder", "other"))
  expect_equal(rift_risk_ratio(df, "response", "trt", value = "responder")$estimate, base)
  expect_error(rift_risk_ratio(df, "response", "trt"), "binary outcome")
  expect_error(rift_risk_ratio(trial, "age", "trt"), "binary outcome")
  expect_error(rift_risk_ratio(trial, "response", "age"), "must be a factor, character or logical")
  expect_error(rift_risk_ratio(trial, "response", "arm"), "arm")
  expect_error(rift_risk_ratio(trial, "response", "trt", approach = "boot"), "`approach`")
  expect_error(rift_risk_ratio(trial, "response", "trt", conf.level = 95), "`conf.level`")
  expect_error(rift_risk_ratio(trial, "response", "trt", test.args = "x"), "`test.args`")
  expect_error(rift_risk_ratio(trial, "response", "trt", value = 1:2), "single value")
})

test_that("test.args passes the approach, and the functions work in add_difference() and tbl_custom_summary()", {
  via_args <- rift_risk_ratio(trial, "response", "trt", test.args = list(approach = "robpoisson"))
  expect_equal(via_args$method, "Risk ratio (Poisson model, robust variance)")
  x <- trial |>
    tbl_summary(by = trt, include = response, missing = "no") |>
    add_difference(test = ~ "rift_risk_ratio", estimate_fun = ~ label_style_ratio()) |>
    modify_header(estimate = "**Risk Ratio**")
  rr <- rift_risk_ratio(trial, "response", "trt")
  expect_equal(x$table_body$estimate, rr$estimate)
  expect_equal(x$table_body$conf.low, rr$conf.low)
  expect_equal(x$table_body$p.value, rr$p.value)
  expect_equal(as.data.frame(x, col_labels = FALSE)$estimate, style_ratio(rr$estimate))
  expect_true(any(grepl("marginal standardization", finalize_styling(x)$footnote_header$footnote)))
  y <- trial |>
    tbl_summary(by = trt, include = response, missing = "no") |>
    add_difference(test = ~ "rift_risk_difference", test.args = ~ list(approach = "robpoisson"))
  expect_equal(y$table_body$estimate, rift_risk_difference(trial, "response", "trt", approach = "robpoisson")$estimate)
  # per grade, the risk ratio of response by treatment
  cs <- trial |>
    tbl_custom_summary(
      include = grade,
      stat_fns = ~ function(data, ...) rift_risk_ratio(data, "response", "trt"),
      statistic = ~ "{estimate} ({conf.low}, {conf.high})",
      digits = ~ 2
    )
  by_grade <- rift_risk_ratio(trial[trial$grade == "I", ], "response", "trt")
  expect_equal(cs$table_body$stat_0[2], paste0(style_number(by_grade$estimate, 2), " (", style_number(by_grade$conf.low, 2), ", ", style_number(by_grade$conf.high, 2), ")"))
})

test_that("a model that cannot be fit is an error naming it", {
  expect_error(check_converged(list(converged = FALSE), "log-binomial model"), "log-binomial model did not converge")
  expect_error(fit_risk_regression(response ~ age, d, "age", "rr", "margstd_delta", 0.95), "categorical exposure")
})
