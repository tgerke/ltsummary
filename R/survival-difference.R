#' Differences and ratios of survival at a time point
#'
#' @description
#' `rift_survival_difference()` and `rift_survival_ratio()` compare the
#' Kaplan-Meier survival probability, or the cumulative incidence, at a time
#' point between the levels of a stratifying variable, each level against the
#' first, with a confidence interval. They are the estimators behind the
#' `"survdiff"`, `"cumincdiff"`, `"survratio"` and `"cumincratio"` rows of
#' [tbl_rift()], exported so they can be called on their own or wrapped in a
#' custom method of [add_difference()] or a `stat_fns` function of
#' [tbl_custom_summary()]. The survival package must be installed.
#'
#' The per-level estimates and their limits are those of
#' `summary(survival::survfit(), times = time, extend = TRUE)`: Greenwood
#' standard errors and, by default, log-transformed limits. With competing
#' events (a factor status in `Surv()`), the curves are Aalen-Johansen
#' cumulative incidences of `state`. The limits of a difference come from the
#' MOVER method of Zou and Donner (2008), which recovers the interval of a
#' difference from the two levels' own intervals and so keeps their
#' asymmetry: for the difference `d = e_i - e_1` with limits `(l, u)` around
#' each estimate `e`, the lower limit is
#' `d - sqrt((e_i - l_i)^2 + (u_1 - e_1)^2)` and the upper limit is
#' `d + sqrt((u_i - e_i)^2 + (e_1 - l_1)^2)`. `approach = "squareadd"`
#' instead adds the squared standard errors (Altman and Andersen, 1999), the
#' Z-test difference cardx computes. Ratios always use MOVER on the log
#' scale. The standard error, statistic and p-value are derived from the
#' limits.
#'
#' @param x (`formula` or `survfit`)\cr A formula `Surv(time, event) ~ group`
#'   evaluated in `data`, or a fitted `survival::survfit()` object stratified
#'   by one variable. A `survfit` object keeps its own confidence level.
#' @param data (`data.frame`)\cr The data frame the formula refers to.
#' @param time (`scalar numeric`)\cr The time point.
#' @param estimand (`string`)\cr `"survival"` (the default) or `"cuminc"`,
#'   the cumulative incidence `1 - survival`. Only `"cuminc"` is available
#'   with competing events.
#' @param approach (`string`)\cr For differences, `"mover"` (the default) or
#'   `"squareadd"`.
#' @param conf.level (`scalar numeric`)\cr Confidence level. Default is
#'   `0.95`.
#' @param state (`string`)\cr With competing events, the state whose
#'   cumulative incidence is compared. Default is the first state after
#'   censoring, with a message.
#' @param ... Not used. Accepted so that the functions can be wrapped in
#'   custom methods that receive more arguments.
#'
#' @return A data frame with one row per level other than the first: `level`,
#'   `reference` (the first level), `estimate`, `std.error` (on the log scale
#'   for a ratio), `statistic`, `p.value`, `conf.low`, `conf.high` and
#'   `method`.
#'
#' @references
#' Zou GY, Donner A. Construction of confidence limits about effect measures:
#' a general approach. Stat Med 2008;27:1693-702.
#'
#' Altman DG, Andersen PK. Calculating the number needed to treat for trials
#' where the outcome is time to an event. BMJ 1999;319:1492-5.
#'
#' Stopsack KH. rifttable: Results tables to bridge the rift between
#' epidemiologists and their data. R package,
#' \url{https://stopsack.github.io/rifttable/}.
#'
#' @family results tables
#' @name rift_survival
#' @examplesIf requireNamespace("survival", quietly = TRUE)
#' library(survival)
#'
#' # Example 1 ----------------------------------
#' # the difference in 12-month survival, Drug B against Drug A
#' rift_survival_difference(Surv(ttdeath, death) ~ trt, trial, time = 12)
#'
#' # Example 2 ----------------------------------
#' # the ratio of the 12-month risk of death, from a survfit object
#' fit <- survfit(Surv(ttdeath, death) ~ grade, trial)
#' rift_survival_ratio(fit, time = 12, estimand = "cuminc")
NULL

#' @rdname rift_survival
#' @export
rift_survival_difference <- function(x,
                                     data = NULL,
                                     time,
                                     estimand = c("survival", "cuminc"),
                                     approach = c("mover", "squareadd"),
                                     conf.level = 0.95,
                                     state = NULL,
                                     ...) {
  rift_survival_contrast(x, data, time, estimand, "diff", approach, conf.level, state,
                         level_given = !missing(conf.level))
}

#' @rdname rift_survival
#' @export
rift_survival_ratio <- function(x,
                                data = NULL,
                                time,
                                estimand = c("survival", "cuminc"),
                                conf.level = 0.95,
                                state = NULL,
                                ...) {
  rift_survival_contrast(x, data, time, estimand, "ratio", "mover", conf.level, state,
                         level_given = !missing(conf.level))
}

rift_survival_contrast <- function(x, data, time, estimand, type, approach, conf.level, state,
                                   level_given) {
  if (!requireNamespace("survival", quietly = TRUE)) {
    abort("The survival package must be installed to compare survival curves.")
  }
  estimand <- arg_match(estimand, c("survival", "cuminc"))
  approach <- arg_match(approach, c("mover", "squareadd"))
  if (missing(time) || !is.numeric(time) || length(time) != 1L || is.na(time)) {
    abort("The `time` argument must be a single number.")
  }
  check_conf_level(conf.level)
  check_string(state, allow_null = TRUE)
  if (inherits(x, "formula")) {
    check_data_frame(data)
    fit <- rift_survfit(x, data, conf.level, env = environment(x) %||% parent.frame())
    term <- attr(stats::terms(x), "term.labels")
    if (length(term) != 1L) {
      abort("The formula must have exactly one stratifying variable on its right-hand side.")
    }
  } else if (inherits(x, "survfit")) {
    if (inherits(x, "survfitcox")) {
      abort("The `x` argument cannot be a survfit object computed from a Cox model (class <survfitcox>).")
    }
    fit <- x
    if (level_given && !isTRUE(all.equal(fit$conf.int, conf.level))) {
      abort(
        "The survfit object was fit with `conf.int = ", fit$conf.int, "`; pass the formula and ",
        "data to use another `conf.level`."
      )
    }
    conf.level <- fit$conf.int
    term <- if (!is.null(fit$strata)) sub("=.*$", "", names(fit$strata)[1]) else NA_character_
  } else {
    abort("The `x` argument must be a formula or a survfit object, not ", class_label(x), ".")
  }
  if (is.null(fit$strata) || length(fit$strata) < 2L) {
    abort("The survival curves must be stratified by a variable with at least two levels.")
  }
  multistate <- inherits(fit, "survfitms")
  if (multistate && estimand == "survival") {
    abort("With competing events only `estimand = \"cuminc\"` is available.")
  }
  if (!multistate && !is.null(state)) {
    abort("The `state` argument applies to competing-events (multi-state) curves only.")
  }
  df <- survfit_at_times(
    fit, time, type = if (!multistate && estimand == "cuminc") "risk" else NULL, term = term,
    state = state
  )
  res <- survdiff_from_estimates(df$estimate, df$conf.low, df$conf.high, df$std.error, type,
                                 approach, conf.level)
  data.frame(
    level = df$level[-1], reference = df$level[1], res,
    method = survdiff_method_label(estimand, type, approach), stringsAsFactors = FALSE
  )
}

# survfit() from a formula and data, with Surv() resolvable whether or not
# survival is attached (the tbl_survfit() route).
rift_survfit <- function(formula, data, conf.level, env) {
  fenv <- new.env(parent = env)
  fenv$Surv <- survival::Surv
  environment(formula) <- fenv
  do.call(survival::survfit, list(formula = formula, data = data, conf.int = conf.level))
}

survdiff_method_label <- function(estimand, type, approach) {
  what <- if (estimand == "survival") "Survival" else "Cumulative incidence"
  paste0(
    what, if (type == "diff") " difference (" else " ratio (",
    if (type == "diff" && approach == "squareadd") "Z-test" else "MOVER", ")"
  )
}

# Contrasts of each estimate with the first: the MOVER limits of Zou and
# Donner (2008) from each level's own limits, or for differences the
# square-and-add of the standard errors. Ratios are contrasted on the log
# scale. The standard error is read back from the limits, the statistic and
# two-sided p-value from it.
survdiff_from_estimates <- function(estimate, conf.low, conf.high, std.error, type, approach,
                                    conf.level) {
  z <- stats::qnorm((1 + conf.level) / 2)
  if (type == "ratio") {
    e <- log(estimate)
    l <- log(conf.low)
    u <- log(conf.high)
  } else {
    e <- estimate
    l <- conf.low
    u <- conf.high
  }
  i <- seq_along(e)[-1]
  d <- e[i] - e[1]
  if (type == "diff" && approach == "squareadd") {
    se <- sqrt(std.error[i]^2 + std.error[1]^2)
    lo <- d - z * se
    hi <- d + z * se
  } else {
    lo <- d - sqrt((e[i] - l[i])^2 + (u[1] - e[1])^2)
    hi <- d + sqrt((u[i] - e[i])^2 + (e[1] - l[1])^2)
    se <- (hi - lo) / (2 * z)
  }
  statistic <- d / se
  out <- data.frame(
    estimate = d, std.error = se, statistic = statistic,
    p.value = 2 * stats::pnorm(-abs(statistic)), conf.low = lo, conf.high = hi
  )
  if (type == "ratio") {
    out$estimate <- exp(d)
    out$conf.low <- exp(lo)
    out$conf.high <- exp(hi)
  }
  out
}
