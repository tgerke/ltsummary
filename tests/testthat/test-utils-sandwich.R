# For a Poisson model with its canonical log link, the score of observation
# i is (y_i - mu_i) x_i, so the HC0 covariance is B (sum of squared scores)
# B with B = (X' diag(mu) X)^-1. glm's working residuals times working
# weights equal y - mu up to the last IRLS step, which is what sandwich
# uses and what vcov_sandwich() reproduces; the hand version agrees to 1e-4.
fit_pois <- glm(response ~ trt + age, trial, family = poisson)

test_that("vcov_sandwich() is the HC0 sandwich of a glm", {
  X <- model.matrix(fit_pois)
  mu <- fitted(fit_pois)
  B <- solve(crossprod(X * sqrt(mu)))
  U <- X * (fit_pois$y - mu)
  V <- vcov_sandwich(fit_pois)
  expect_equal(V, B %*% crossprod(U) %*% B, tolerance = 1e-4, ignore_attr = TRUE)
  expect_equal(dimnames(V), dimnames(vcov(fit_pois)))
  skip_if_not_installed("sandwich")
  expect_equal(V, sandwich::vcovHC(fit_pois, type = "HC0"), tolerance = 1e-12)
})

test_that("vcov_sandwich() is exact for an lm and drops aliased coefficients", {
  fit <- lm(age ~ trt + marker, trial)
  X <- model.matrix(fit)
  B <- solve(crossprod(X))
  U <- X * residuals(fit)
  expect_equal(vcov_sandwich(fit), B %*% crossprod(U) %*% B, tolerance = 1e-12, ignore_attr = TRUE)
  d <- trial
  d$age2 <- 2 * d$age
  fit2 <- glm(response ~ trt + age + age2, d, family = poisson)
  expect_true(is.na(coef(fit2)[["age2"]]))
  V2 <- vcov_sandwich(fit2)
  expect_equal(dim(V2), c(3L, 3L))
  expect_equal(V2, vcov_sandwich(fit_pois), tolerance = 1e-12)
  skip_if_not_installed("sandwich")
  expect_equal(vcov_sandwich(fit), sandwich::vcovHC(fit, type = "HC0"), tolerance = 1e-12)
})

test_that("clusters sum the scores first, with the optional G/(G - 1) factor", {
  used <- !is.na(trial$response) & !is.na(trial$age)
  cluster <- trial$grade[used]
  X <- model.matrix(fit_pois)
  B <- summary(fit_pois)$cov.unscaled
  U <- rowsum(X * (fit_pois$residuals * fit_pois$weights), as.character(cluster))
  expect_equal(vcov_sandwich(fit_pois, cluster = cluster), B %*% crossprod(U) %*% B, tolerance = 1e-12, ignore_attr = TRUE)
  expect_equal(
    vcov_sandwich(fit_pois, cluster = cluster, adjust = TRUE),
    vcov_sandwich(fit_pois, cluster = cluster) * 3 / 2, tolerance = 1e-12
  )
  expect_error(vcov_sandwich(fit_pois, cluster = trial$grade), "one value per observation")
  skip_if_not_installed("sandwich")
  expect_equal(
    vcov_sandwich(fit_pois, cluster = cluster),
    sandwich::vcovCL(fit_pois, cluster = cluster, type = "HC0", cadjust = FALSE), tolerance = 1e-12
  )
  expect_equal(
    vcov_sandwich(fit_pois, cluster = cluster, adjust = TRUE),
    sandwich::vcovCL(fit_pois, cluster = cluster, type = "HC0", cadjust = TRUE), tolerance = 1e-12
  )
})

test_that("tidy_wald() reports normal limits, exponentiated on request, with a vcov override", {
  tw <- tidy_wald(fit_pois, conf.level = 0.9)
  se <- sqrt(diag(vcov(fit_pois)))
  expect_equal(tw$term, names(coef(fit_pois)))
  expect_equal(tw$estimate, unname(coef(fit_pois)))
  expect_equal(tw$std.error, unname(se))
  expect_equal(tw$conf.low, unname(coef(fit_pois) - qnorm(0.95) * se))
  expect_equal(tw$conf.high, unname(coef(fit_pois) + qnorm(0.95) * se))
  expect_equal(tw$p.value, unname(2 * pnorm(-abs(coef(fit_pois) / se))))
  V <- vcov_sandwich(fit_pois)
  tr <- tidy_wald(fit_pois, exponentiate = TRUE, vcov = V)
  expect_equal(tr$estimate, unname(exp(coef(fit_pois))))
  expect_equal(tr$std.error, unname(sqrt(diag(V))))
  expect_equal(tr$conf.high, unname(exp(coef(fit_pois) + qnorm(0.975) * sqrt(diag(V)))))
  d <- trial
  d$age2 <- 2 * d$age
  ta <- tidy_wald(glm(response ~ trt + age + age2, d, family = poisson))
  expect_equal(ta$term, c("(Intercept)", "trtDrug B", "age", "age2"))
  expect_true(all(is.na(ta[4, -1])))
})
