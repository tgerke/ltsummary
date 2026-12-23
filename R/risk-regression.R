#' Model-based risk ratios and risk differences
#'
#' @description
#' `rift_risk_ratio()` and `rift_risk_difference()` estimate the ratio and the
#' difference of the risk of a binary outcome between the levels of an
#' exposure, each level against the first, optionally adjusted for
#' covariates, with a confidence interval. They are the estimators behind the
#' `"rr"` and `"rd"` rows of [tbl_rift()], exported so they can be called on
#' their own, passed to [add_difference()] as a custom method, or wrapped in a
#' `stat_fns` function of [tbl_custom_summary()].
#'
#' Four approaches are available, all computed in base R:
#'
#' * `"margstd_delta"` (the default): marginal standardization after
#'   logistic regression. The model `outcome ~ by + adj.vars` is fit with
#'   `glm(family = binomial())`, every observation's risk is predicted with
#'   the exposure set to each level in turn, the predictions are averaged per
#'   level, and the ratio or difference of the averages is reported with a
#'   delta-method standard error (Localio, Margolis and Berlin, 2007). Without
#'   covariates this is the crude risk ratio with its log-scale interval and
#'   the crude risk difference with its Wald interval.
#' * `"glm"`: a binomial model with a log link (ratio) or an identity link
#'   (difference) (Wacholder, 1986). These models often fail to converge.
#' * `"glm_startp"`: the same binomial model started at the coefficients of
#'   the Poisson model with the same link (Spiegelman and Hertzmark, 2005).
#' * `"robpoisson"`: a Poisson model with a log link (ratio) or an identity
#'   link (difference) with the HC0 sandwich variance (Zou, 2004).
#'
#' The limits are large-sample (Wald) limits at `conf.level`, on the log scale
#' for ratios. The names of the approaches are those of the risks package,
#' which computes the same estimates.
#'
#' @param data (`data.frame`)\cr A data frame.
#' @param variable (`string`)\cr The outcome column: `0`/`1`, logical, or a
#'   column whose event value is given in `value`.
#' @param by (`string`)\cr The exposure column, a factor, character or
#'   logical. Its first level is the reference.
#' @param adj.vars (`character`)\cr Covariates added to the model. Default is
#'   `NULL`.
#' @param value The value of `variable` that counts as the event. Default is
#'   `NULL`, which uses `1` for a `0`/`1` variable, `TRUE` for a logical, and
#'   the `yes` of a yes/no variable.
#' @param approach (`string`)\cr One of `"margstd_delta"`, `"glm"`,
#'   `"glm_startp"` and `"robpoisson"`, described above.
#' @param conf.level (`scalar numeric`)\cr Confidence level. Default is
#'   `0.95`.
#' @param test.args (named `list`)\cr An `approach` given here wins over the
#'   argument, so `add_difference(test.args = ~ list(approach = "robpoisson"))`
#'   reaches the function. Default is an empty list.
#' @param ... Not used. Accepted so that the functions can be passed to
#'   [add_difference()], which calls them with more arguments.
#'
#' @return A data frame with one row per level of `by` other than the first:
#'   `level`, `reference` (the first level), `estimate`, `std.error` (on the
#'   log scale for a ratio), `statistic`, `p.value`, `conf.low`, `conf.high`
#'   and `method`. With a two-level `by` the frame has one row, the shape
#'   [add_difference()] expects from a custom method.
#'
#' @section In add_difference():
#' `add_difference(test = ~ "rift_risk_ratio")` compares the second level of
#' `by` with the first, the direction of a regression coefficient and the
#' opposite of `"prop.test"`, which subtracts the second from the first.
#' `add_difference()` formats a dichotomous variable's estimate as a
#' percentage by default, so pass `estimate_fun = ~ label_style_ratio()` for
#' a ratio, and rename the header with `modify_header()`.
#'
#' @references
#' Localio AR, Margolis DJ, Berlin JA. Relative risks and confidence intervals
#' were easily computed indirectly from multivariable logistic regression.
#' J Clin Epidemiol 2007;60:874-82.
#'
#' Wacholder S. Binomial regression in GLIM: estimating risk ratios and risk
#' differences. Am J Epidemiol 1986;123:174-84.
#'
#' Spiegelman D, Hertzmark E. Easy SAS calculations for risk or prevalence
#' ratios and differences. Am J Epidemiol 2005;162:199-200.
#'
#' Zou G. A modified Poisson regression approach to prospective studies with
#' binary data. Am J Epidemiol 2004;159:702-6.
#'
#' Stopsack KH. risks: Estimate risk ratios and risk differences using
#' regression. R package, \url{https://stopsack.github.io/risks/}.
#'
#' @family results tables
#' @name rift_risk
#' @examples
#' # Example 1 ----------------------------------
#' # the crude risk ratio and risk difference of response by treatment
#' rift_risk_ratio(trial, variable = "response", by = "trt")
#' rift_risk_difference(trial, variable = "response", by = "trt")
#'
#' # Example 2 ----------------------------------
#' # adjusted for grade, with a Poisson model and robust variance
#' rift_risk_ratio(
#'   trial, "response", "trt",
#'   adj.vars = "grade", approach = "robpoisson"
#' )
#'
#' # Example 3 ----------------------------------
#' # as a custom method of add_difference()
#' trial |>
#'   tbl_summary(by = trt, include = response, missing = "no") |>
#'   add_difference(
#'     test = ~ "rift_risk_ratio",
#'     estimate_fun = ~ label_style_ratio()
#'   ) |>
#'   modify_header(estimate = "**Risk Ratio**")
NULL

#' @rdname rift_risk
#' @export
rift_risk_ratio <- function(data,
                            variable,
                            by,
                            adj.vars = NULL,
                            value = NULL,
                            approach = c("margstd_delta", "glm", "glm_startp", "robpoisson"),
                            conf.level = 0.95,
                            test.args = list(),
                            ...) {
  rift_risk_estimator(data, variable, by, adj.vars, value, approach, conf.level, test.args, "rr")
}

#' @rdname rift_risk
#' @export
rift_risk_difference <- function(data,
                                 variable,
                                 by,
                                 adj.vars = NULL,
                                 value = NULL,
                                 approach = c("margstd_delta", "glm", "glm_startp", "robpoisson"),
                                 conf.level = 0.95,
                                 test.args = list(),
                                 ...) {
  rift_risk_estimator(data, variable, by, adj.vars, value, approach, conf.level, test.args, "rd")
}

risk_approaches <- c("margstd_delta", "glm", "glm_startp", "robpoisson")

rift_risk_estimator <- function(data, variable, by, adj.vars, value, approach, conf.level,
                                test.args, estimand) {
  check_data_frame(data)
  check_string(variable)
  check_string(by)
  check_character(adj.vars, allow_null = TRUE)
  check_conf_level(conf.level)
  if (!is.list(test.args)) {
    abort("The `test.args` argument must be a list.")
  }
  if (!is.null(test.args$approach)) {
    approach <- test.args$approach
  }
  approach <- arg_match(approach, risk_approaches)
  missing_cols <- setdiff(c(variable, by, adj.vars), names(data))
  if (length(missing_cols)) {
    abort_missing_columns(missing_cols, names(data), "data")
  }
  df <- data
  df$.outcome <- rift_binary_outcome(data[[variable]], value, variable)
  df$.exposure <- rift_exposure_factor(data[[by]], by)
  formula <- stats::reformulate(c(".exposure", backtick(adj.vars)), response = ".outcome")
  res <- fit_risk_regression(formula, df, ".exposure", estimand, approach, conf.level)
  out <- res[!res$reference, , drop = FALSE]
  data.frame(
    level = out$level, reference = res$level[res$reference][1],
    out[c("estimate", "std.error", "statistic", "p.value", "conf.low", "conf.high", "method")],
    stringsAsFactors = FALSE, row.names = NULL
  )
}

# A binary outcome as 0/1 with missing values kept. `value` names the event;
# without it, 0/1, logical and yes/no variables are recognised.
rift_binary_outcome <- function(x, value, variable) {
  if (!is.null(value)) {
    if (length(value) != 1L) {
      abort("The `value` argument for variable \"", variable, "\" must be a single value.")
    }
    return(ifelse(is.na(x), NA_real_, as.numeric(as.character(x) == as.character(value))))
  }
  if (is.logical(x)) {
    return(as.numeric(x))
  }
  values <- unique(stats::na.omit(x))
  if (is.numeric(x) && all(values %in% c(0, 1))) {
    return(as.numeric(x))
  }
  default <- default_dichotomous_value(x)
  if (!is.null(default)) {
    return(ifelse(is.na(x), NA_real_, as.numeric(as.character(x) == as.character(default))))
  }
  abort(
    "Variable \"", variable, "\" must be a binary outcome coded 0/1 or FALSE/TRUE, ",
    "or the event value must be given in `value`."
  )
}

# The exposure as a factor: factors keep their levels, characters are sorted,
# logicals order FALSE before TRUE. A numeric exposure is an error, unlike
# rifttable's coercion with a warning, because a continuous variable would
# become one column per value.
rift_exposure_factor <- function(x, variable, all_levels = FALSE) {
  if (is.factor(x)) {
    return(if (all_levels) x else factor(x))
  }
  if (is.logical(x)) {
    return(if (all_levels) factor(x, levels = c(FALSE, TRUE)) else factor(x))
  }
  if (is.character(x)) {
    return(factor(x))
  }
  abort(
    "The exposure variable \"", variable, "\" must be a factor, character or logical, ",
    "not ", class_label(x), "."
  )
}

# One row per level of the exposure factor `exposure` in `data`, the first
# level as the reference: level, reference, estimate, std.error, statistic,
# p.value, conf.low, conf.high, method. Errors (a model that cannot be fit
# or did not converge) are raised; callers that build tables capture them.
fit_risk_regression <- function(formula, data, exposure, estimand, approach, conf.level) {
  levels <- levels(data[[exposure]])
  if (is.null(levels)) {
    abort(
      "Marginal standardization and the binomial models need a categorical exposure; ",
      "\"", exposure, "\" is ", class_label(data[[exposure]]), "."
    )
  }
  res <- switch(approach,
    margstd_delta = risk_margstd_delta(formula, data, exposure, estimand, conf.level),
    glm = risk_glm(formula, data, estimand, conf.level, start = FALSE),
    glm_startp = risk_glm(formula, data, estimand, conf.level, start = TRUE),
    robpoisson = risk_robpoisson(formula, data, estimand, conf.level)
  )
  # models return one coefficient per non-reference level, named after it
  if (!is.null(res$term)) {
    res <- res[match(paste0(exposure, levels[-1]), res$term), , drop = FALSE]
    res$level <- levels[-1]
  }
  ref <- data.frame(
    level = levels[1], estimate = if (estimand == "rr") 1 else 0, std.error = NA_real_,
    statistic = NA_real_, p.value = NA_real_, conf.low = NA_real_, conf.high = NA_real_,
    stringsAsFactors = FALSE
  )
  columns <- c("level", "estimate", "std.error", "statistic", "p.value", "conf.low", "conf.high")
  out <- rbind(ref, res[columns])
  out$reference <- c(TRUE, rep(FALSE, length(levels) - 1L))
  out$method <- risk_method_label(estimand, approach)
  rownames(out) <- NULL
  out
}

risk_method_label <- function(estimand, approach) {
  what <- if (estimand == "rr") "Risk ratio" else "Risk difference"
  how <- switch(approach,
    margstd_delta = "marginal standardization, delta method",
    glm = if (estimand == "rr") "log-binomial model" else "identity-binomial model",
    glm_startp = if (estimand == "rr") "log-binomial model, Poisson starting values" else "identity-binomial model, Poisson starting values",
    robpoisson = "Poisson model, robust variance"
  )
  paste0(what, " (", how, ")")
}

check_converged <- function(fit, what) {
  if (!isTRUE(fit$converged)) {
    abort("The ", what, " did not converge.")
  }
  invisible(fit)
}

# Marginal standardization after logistic regression. With the exposure set
# to level k in every row, p_k is the mean predicted risk and g_k the
# gradient of that mean with respect to the coefficients, mean of
# p_i (1 - p_i) x_i. The variance of log(p_k / p_1) is d' V d with
# d = g_k / p_k - g_1 / p_1, and of p_k - p_1 with d = g_k - g_1, V being
# the coefficient covariance (Localio et al., 2007; the risks package).
risk_margstd_delta <- function(formula, data, exposure, estimand, conf.level) {
  fit <- stats::glm(formula, data = data, family = stats::binomial())
  check_converged(fit, "logistic model")
  mf <- stats::model.frame(fit)
  beta <- stats::coef(fit)
  ok <- !is.na(beta)
  beta <- beta[ok]
  V <- stats::vcov(fit, complete = FALSE)
  levels <- levels(mf[[exposure]])
  tt <- stats::delete.response(stats::terms(fit))
  preds <- lapply(levels, function(lvl) {
    mf_k <- mf
    mf_k[[exposure]] <- factor(rep(lvl, nrow(mf)), levels = levels)
    X <- stats::model.matrix(tt, mf_k, contrasts.arg = fit$contrasts)[, ok, drop = FALSE]
    p <- stats::plogis(drop(X %*% beta))
    list(p = mean(p), g = colMeans(X * (p * (1 - p))))
  })
  p <- vapply(preds, `[[`, numeric(1), "p")
  G <- do.call(rbind, lapply(preds, `[[`, "g"))
  if (estimand == "rr") {
    estimate <- log(p / p[1])
    D <- sweep(G / p, 2, G[1, ] / p[1])
  } else {
    estimate <- p - p[1]
    D <- sweep(G, 2, G[1, ])
  }
  se <- sqrt(rowSums((D %*% V) * D))
  z <- stats::qnorm((1 + conf.level) / 2)
  out <- data.frame(
    term = paste0(exposure, levels), estimate = estimate, std.error = se,
    statistic = estimate / se, p.value = 2 * stats::pnorm(-abs(estimate / se)),
    conf.low = estimate - z * se, conf.high = estimate + z * se, stringsAsFactors = FALSE
  )
  exponentiate_tidy(out[-1, , drop = FALSE], estimand == "rr")
}

# Binomial model with a log or identity link, optionally started at the
# coefficients of the Poisson model with the same link.
risk_glm <- function(formula, data, estimand, conf.level, start) {
  link <- if (estimand == "rr") "log" else "identity"
  start_values <- NULL
  if (start) {
    pfit <- stats::glm(formula, data = data, family = stats::poisson(link = link))
    start_values <- stats::coef(pfit)
    start_values[is.na(start_values)] <- 0
  }
  fit <- stats::glm(formula, data = data, family = stats::binomial(link = link), start = start_values)
  check_converged(fit, paste0(if (estimand == "rr") "log" else "identity", "-binomial model"))
  tidy_wald(fit, conf.level, exponentiate = estimand == "rr")
}

# Poisson model with the sandwich variance (Zou, 2004).
risk_robpoisson <- function(formula, data, estimand, conf.level) {
  link <- if (estimand == "rr") "log" else "identity"
  fit <- stats::glm(formula, data = data, family = stats::poisson(link = link))
  check_converged(fit, "Poisson model")
  tidy_wald(fit, conf.level, exponentiate = estimand == "rr", vcov = vcov_sandwich(fit))
}
