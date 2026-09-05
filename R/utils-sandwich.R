# Heteroskedasticity-consistent covariance of the coefficients of a glm or lm,
# as sandwich::vcovHC(type = "HC0") computes it: B (U'U) B, where B is the
# model-based unscaled covariance (the bread, summary()$cov.unscaled) and U
# holds the per-observation score contributions (the meat): for a glm the
# working residuals times the working weights times the model matrix, for an
# lm the residuals times the prior weights times the model matrix. The
# dispersion of a gaussian family cancels between bread and meat, so B needs
# no scaling. With `cluster`, the scores are summed within clusters first,
# the form of sandwich::vcovCL(type = "HC0"); `adjust` applies its G/(G - 1)
# factor. Aliased coefficients are dropped from the result.
vcov_sandwich <- function(fit, cluster = NULL, adjust = FALSE) {
  X <- stats::model.matrix(fit)
  aliased <- is.na(stats::coef(fit))
  X <- X[, !aliased, drop = FALSE]
  B <- summary(fit)$cov.unscaled
  weights <- if (inherits(fit, "glm")) fit$weights else fit$weights %||% rep(1, nrow(X))
  U <- X * (fit$residuals * weights)
  if (!is.null(cluster)) {
    if (length(cluster) != nrow(X)) {
      abort(
        "The `cluster` argument must have one value per observation used in the model (",
        nrow(X), "), not ", length(cluster), "."
      )
    }
    U <- rowsum(U, as.character(cluster), reorder = FALSE)
    if (adjust) {
      U <- U * sqrt(nrow(U) / (nrow(U) - 1))
    }
  }
  V <- B %*% crossprod(U) %*% B
  dimnames(V) <- dimnames(B)
  V
}

# The coefficient table of a fitted model with normal (Wald) limits, on the
# link scale or exponentiated; `vcov` replaces the model-based covariance,
# e.g. with vcov_sandwich(). broom's shape: term, estimate, std.error,
# statistic, p.value, conf.low, conf.high.
tidy_wald <- function(fit, conf.level = 0.95, exponentiate = FALSE, vcov = NULL) {
  coefs <- stats::coef(fit)
  ok <- !is.na(coefs)
  V <- vcov %||% stats::vcov(fit)
  se <- sqrt(diag(V))[names(coefs)[ok]]
  z <- stats::qnorm((1 + conf.level) / 2)
  out <- data.frame(
    term = names(coefs), estimate = unname(coefs), std.error = NA_real_, statistic = NA_real_,
    p.value = NA_real_, conf.low = NA_real_, conf.high = NA_real_, stringsAsFactors = FALSE
  )
  out$std.error[ok] <- se
  out$statistic[ok] <- out$estimate[ok] / se
  out$p.value[ok] <- 2 * stats::pnorm(-abs(out$statistic[ok]))
  out$conf.low[ok] <- out$estimate[ok] - z * se
  out$conf.high[ok] <- out$estimate[ok] + z * se
  exponentiate_tidy(out, exponentiate)
}
