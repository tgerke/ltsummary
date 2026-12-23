#' Incidence rate per person-time
#'
#' @description
#' The number of events over the person-time at risk, scaled to `factor`
#' person-time units, with a confidence interval. This is the estimator
#' behind the `"rate"` rows of [tbl_rift()], exported so it can be called on
#' its own or wrapped in a `stat_fns` function of [tbl_custom_summary()].
#'
#' With `d` events over person-time `T` and `z` the normal quantile at
#' `conf.level`, the limits are:
#'
#' * `"normal-log"` (the default): `exp(log(d / T) ± z / sqrt(d))`, the
#'   interval rifttable reports.
#' * `"normal"`: `d / T ± z * sqrt(d) / T`.
#' * `"exact"`: the Poisson interval of `stats::poisson.test()`, as
#'   [ratio_summary()] reports; only computed when `d` is a whole number.
#'
#' @param data (`data.frame`)\cr A data frame.
#' @param event (`string`)\cr The column of event indicators (`0`/`1` or
#'   logical) or event counts.
#' @param time (`string`)\cr The column of person-time.
#' @param factor (`scalar numeric`)\cr The rate is reported per this much
#'   person-time. Default is `1000`.
#' @param conf.level (`scalar numeric`)\cr Confidence level. Default is
#'   `0.95`.
#' @param conf.type (`string`)\cr One of `"normal-log"`, `"normal"` and
#'   `"exact"`.
#' @param na.rm (`scalar logical`)\cr Whether rows with a missing event or
#'   time are dropped. Default is `TRUE`.
#' @param ... Not used. Accepted so that the function can be wrapped in
#'   functions that receive more arguments.
#'
#' @return A one-row data frame: `events`, `time`, `estimate` (the rate per
#'   `factor` person-time), `conf.low`, `conf.high` and `method`.
#' @family results tables
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # deaths per 1000 person-months
#' rift_rate(trial, event = "death", time = "ttdeath")
#'
#' # Example 2 ----------------------------------
#' # per 100 person-months, by grade, in a custom summary table
#' trial |>
#'   tbl_custom_summary(
#'     include = grade,
#'     stat_fns = ~ function(data, ...) {
#'       rift_rate(data, "death", "ttdeath", factor = 100)
#'     },
#'     statistic = ~ "{estimate} ({conf.low}, {conf.high})",
#'     digits = ~ 1
#'   ) |>
#'   modify_footnote_header(
#'     "Deaths per 100 person-months (95% CI)",
#'     columns = all_stat_cols()
#'   )
rift_rate <- function(data,
                      event,
                      time,
                      factor = 1000,
                      conf.level = 0.95,
                      conf.type = c("normal-log", "normal", "exact"),
                      na.rm = TRUE,
                      ...) {
  check_data_frame(data)
  check_string(event)
  check_string(time)
  if (!is.numeric(factor) || length(factor) != 1L || is.na(factor) || factor <= 0) {
    abort("The `factor` argument must be a positive number.")
  }
  check_conf_level(conf.level)
  conf.type <- arg_match(conf.type, c("normal-log", "normal", "exact"))
  check_scalar_logical(na.rm)
  missing_cols <- setdiff(c(event, time), names(data))
  if (length(missing_cols)) {
    abort_missing_columns(missing_cols, names(data), "data")
  }
  e <- data[[event]]
  t <- data[[time]]
  if (is.logical(e)) e <- as.numeric(e)
  if (!is.numeric(e) || !is.numeric(t)) {
    abort("The `event` and `time` columns must be numeric or logical.")
  }
  if (na.rm) {
    ok <- !is.na(e) & !is.na(t)
    e <- e[ok]
    t <- t[ok]
  }
  res <- rift_rate_ci(sum(e), sum(t), factor, conf.level, conf.type)
  data.frame(
    events = sum(e), time = sum(t), estimate = res$estimate, conf.low = res$conf.low,
    conf.high = res$conf.high, method = paste0("Incidence rate (", conf.type, ")"),
    stringsAsFactors = FALSE
  )
}

# The rate and its limits per `factor` person-time; NA when the counts are
# missing, and the exact interval only for whole-number counts.
rift_rate_ci <- function(events, time, factor, conf.level, conf.type) {
  z <- stats::qnorm((1 + conf.level) / 2)
  rate <- events / time
  limits <- if (is.na(events) || is.na(time)) {
    c(NA_real_, NA_real_)
  } else {
    switch(conf.type,
      "normal-log" = rate * exp(c(-1, 1) * z / sqrt(events)),
      normal = rate + c(-1, 1) * z * sqrt(events) / time,
      exact = if (events %% 1 == 0) {
        as.numeric(stats::poisson.test(events, time, conf.level = conf.level)$conf.int)
      } else {
        c(NA_real_, NA_real_)
      }
    )
  }
  list(estimate = rate * factor, conf.low = limits[1] * factor, conf.high = limits[2] * factor)
}
