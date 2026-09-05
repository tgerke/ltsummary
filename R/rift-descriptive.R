# Descriptive cells of a results table (tbl_rift()), computed for one group
# at a time: the rows of one exposure level, or every row for the overall
# column. Each function returns the cell text, the statistics behind it and
# their formatted values, which feed the long `stats` frame that
# inline_text() reads.

rift_descriptive_cell <- function(family, g, row, digits, ci, to, global, event_type, time2) {
  if (row$base_type == "total") {
    n <- nrow(g)
    return(list(cell = rift_count(n), stats = list(N = n, estimate = n), fmt = list(N = rift_count(n), estimate = rift_count(n))))
  }
  switch(family,
    binary = rift_binary_cell(g$.outcome, row$base_type, digits, ci, global$risk_percent, to),
    continuous = rift_continuous_cell(g$.outcome, row$base_type, digits, ci, to),
    event_time = rift_event_time_cell(
      g, row$base_type, digits, ci, global$factor, global$risk_percent, to,
      timepoint = rift_argument(row$arguments, "timepoint", numeric = TRUE),
      event_type = event_type, time2 = time2
    )
  )
}

# A risk as text, with the percent sign when shown as a percentage.
rift_risk_text <- function(x, digits, scale, suffix) {
  if (is.na(x) || !is.finite(x)) {
    return("--")
  }
  paste0(rift_number(x, digits, scale = scale), suffix)
}

# Binary outcomes: `y` is 0/1 with missing values kept, so a missing value
# makes the count, and every cell built on it, missing.
rift_binary_cell <- function(y, type, digits, ci, risk_percent, to) {
  n <- length(y)
  k <- sum(y)
  risk <- if (n) k / n else NA_real_
  scale <- if (risk_percent) 100 else 1
  suffix <- if (risk_percent) "%" else ""
  stats <- list(n = k, N = n, estimate = risk)
  fmt <- list(n = rift_count(k), N = rift_count(n), estimate = rift_risk_text(risk, digits, scale, suffix))
  cell <- switch(type,
    "outcomes" = fmt$n,
    "outcomes/total" = paste0(fmt$n, "/", fmt$N),
    "cases/controls" = paste0(fmt$n, "/", rift_count(n - k)),
    "risk" = fmt$estimate,
    "risk (ci)" = {
      limits <- if (is.na(k) || n == 0) {
        list(conf.low = NA_real_, conf.high = NA_real_)
      } else {
        # prop.test() warns about the chi-squared approximation on small
        # counts; the warning does not concern the interval
        suppressWarnings(proportion_ci(as.logical(y), "wilson.no.correct", ci))
      }
      stats$conf.low <- limits$conf.low
      stats$conf.high <- limits$conf.high
      fmt$conf.low <- rift_number(limits$conf.low, digits, scale = scale)
      fmt$conf.high <- rift_number(limits$conf.high, digits, scale = scale)
      rift_ci_cell(risk, limits$conf.low, limits$conf.high, digits, to, scale = scale, suffix = suffix)
    },
    "outcomes (risk)" = paste0(fmt$n, " (", fmt$estimate, ")"),
    "outcomes/total (risk)" = paste0(fmt$n, "/", fmt$N, " (", fmt$estimate, ")")
  )
  list(cell = cell, stats = stats, fmt = fmt)
}

# Continuous outcomes. A missing value makes every statistic missing, as in
# rifttable (drop the rows with `na_rm`); the mean interval is the normal
# interval rifttable reports, not the t interval of add_ci().
rift_continuous_cell <- function(y, type, digits, ci, to) {
  n <- length(y)
  na <- !n || anyNA(y)
  m <- if (na) NA_real_ else mean(y)
  stats <- list(N = n)
  fmt <- list(N = rift_count(n))
  num <- function(x) rift_number(x, digits)
  set <- function(name, value) {
    stats[[name]] <<- value
    fmt[[name]] <<- num(value)
  }
  cell <- switch(type,
    "total" = {
      set("estimate", n)
      rift_count(n)
    },
    "sum" = {
      set("estimate", if (na) NA_real_ else sum(y))
      fmt$estimate
    },
    "mean" = {
      set("estimate", m)
      fmt$estimate
    },
    "mean (sd)" = {
      set("estimate", m)
      set("sd", if (na || n < 2) NA_real_ else stats::sd(y))
      paste0(fmt$estimate, " (", fmt$sd, ")")
    },
    "sd" = {
      set("estimate", if (na || n < 2) NA_real_ else stats::sd(y))
      fmt$estimate
    },
    "mean (ci)" = {
      se <- if (na || n < 2) NA_real_ else sqrt(stats::var(y) / n)
      z <- stats::qnorm((1 + ci) / 2)
      set("estimate", m)
      set("conf.low", m - z * se)
      set("conf.high", m + z * se)
      rift_ci_cell(m, m - z * se, m + z * se, digits, to)
    },
    "geomean" = {
      set("estimate", if (na) NA_real_ else exp(mean(log(y))))
      fmt$estimate
    },
    "median" = {
      set("estimate", if (na) NA_real_ else stats::median(y))
      fmt$estimate
    },
    "median (iqr)" = {
      set("estimate", if (na) NA_real_ else stats::median(y))
      set("p25", if (na) NA_real_ else stats::quantile(y, 0.25, names = FALSE))
      set("p75", if (na) NA_real_ else stats::quantile(y, 0.75, names = FALSE))
      paste0(fmt$estimate, " (", fmt$p25, to, fmt$p75, ")")
    },
    "range" = {
      set("min", if (na) NA_real_ else min(y))
      set("max", if (na) NA_real_ else max(y))
      if (na) "--" else paste0(fmt$min, to, fmt$max)
    }
  )
  list(cell = cell, stats = stats, fmt = fmt)
}

# Event-time outcomes: counts and person-time by hand, rates with normal-log
# limits, and Kaplan-Meier (or Aalen-Johansen) quantities from one
# survival::survfit() per group.
rift_event_time_cell <- function(g, type, digits, ci, factor, risk_percent, to, timepoint,
                                 event_type, time2) {
  d <- sum(g$.event)
  pt <- sum(g$.time)
  n <- nrow(g)
  stats <- list(events = d, time = pt, N = n)
  fmt <- list(
    events = rift_count(d),
    time = rift_number(pt, if (type %in% c("time", "events/time")) digits else 0),
    N = rift_count(n)
  )
  set <- function(name, value, text) {
    stats[[name]] <<- value
    fmt[[name]] <<- text
  }
  scale <- if (risk_percent) 100 else 1
  suffix <- if (risk_percent) "%" else ""
  cell <- switch(type,
    "events" = fmt$events,
    "time" = fmt$time,
    "events/time" = paste0(fmt$events, "/", fmt$time),
    "events/total" = paste0(fmt$events, "/", fmt$N),
    "rate" = , "rate (ci)" = , "events/time (rate)" = {
      r <- rift_rate_ci(d, pt, factor, ci, "normal-log")
      set("estimate", r$estimate, rift_number(r$estimate, digits))
      set("conf.low", r$conf.low, rift_number(r$conf.low, digits))
      set("conf.high", r$conf.high, rift_number(r$conf.high, digits))
      switch(type,
        "rate" = fmt$estimate,
        "rate (ci)" = rift_ci_cell(r$estimate, r$conf.low, r$conf.high, digits, to),
        "events/time (rate)" = paste0(fmt$events, "/", fmt$time, " (", fmt$estimate, ")")
      )
    },
    "surv" = , "surv (ci)" = , "cuminc" = , "cuminc (ci)" = {
      cuminc <- startsWith(type, "cuminc")
      if (!is.null(event_type) && !cuminc) {
        abort("Survival (type \"surv\") is not estimated with competing events; use type \"cuminc\".")
      }
      fit <- rift_group_survfit(g, ci, time2)
      at <- timepoint %||% max(fit$time)
      est <- survfit_at_times(fit, at, type = if (cuminc && is.null(event_type)) "risk" else NULL,
                              term = NA_character_, state = event_type)
      set("estimate", est$estimate, rift_risk_text(est$estimate, digits, scale, suffix))
      set("conf.low", est$conf.low, rift_number(est$conf.low, digits, scale = scale))
      set("conf.high", est$conf.high, rift_number(est$conf.high, digits, scale = scale))
      set("timepoint", at, rift_number(at, 4))
      if (grepl("(ci)", type, fixed = TRUE)) {
        rift_ci_cell(est$estimate, est$conf.low, est$conf.high, digits, to, scale = scale, suffix = suffix)
      } else {
        fmt$estimate
      }
    },
    "medsurv" = , "medsurv (ci)" = {
      if (!is.null(event_type)) {
        warning("type \"medsurv\": note the presence of competing events; the other events are censored.", call. = FALSE)
      }
      fit <- rift_group_survfit(g, ci, time2, status = ".event")
      q <- survfit_at_probs(fit, 0.5, NA_character_)
      set("estimate", q$estimate, rift_number(q$estimate, digits))
      set("conf.low", q$conf.low, rift_number(q$conf.low, digits))
      set("conf.high", q$conf.high, rift_number(q$conf.high, digits))
      if (type == "medsurv") fmt$estimate else rift_ci_cell(q$estimate, q$conf.low, q$conf.high, digits, to)
    },
    "medfu" = , "medfu (iqr)" = {
      # reverse Kaplan-Meier: the events are censored and the censorings are events
      fit <- rift_group_survfit(g, ci, time2, status = ".event", reverse = TRUE)
      q <- survfit_at_probs(fit, c(0.5, 0.25, 0.75), NA_character_)
      set("estimate", q$estimate[1], rift_number(q$estimate[1], digits))
      set("p25", q$estimate[2], rift_number(q$estimate[2], digits))
      set("p75", q$estimate[3], rift_number(q$estimate[3], digits))
      if (type == "medfu") fmt$estimate else paste0(fmt$estimate, " (", fmt$p25, to, fmt$p75, ")")
    },
    "maxfu" = {
      set("estimate", if (n) max(g$.time) else NA_real_, rift_number(if (n) max(g$.time) else NA_real_, digits))
      fmt$estimate
    }
  )
  list(cell = cell, stats = stats, fmt = fmt)
}

# survfit() of one group, with Surv() resolvable whether or not survival is
# attached. `status` is the status column; `reverse` swaps events and
# censorings for the follow-up distribution.
rift_group_survfit <- function(g, ci, time2 = FALSE, status = ".event_compete", reverse = FALSE) {
  g$.status <- if (reverse) 1 - g[[status]] else g[[status]]
  fenv <- new.env(parent = baseenv())
  fenv$Surv <- survival::Surv
  formula <- stats::as.formula(
    if (time2) "Surv(.time_orig, .time2, .status) ~ 1" else "Surv(.time, .status) ~ 1", env = fenv
  )
  do.call(survival::survfit, list(formula = formula, data = g, conf.int = ci))
}
