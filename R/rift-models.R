# Comparative cells of a results table (tbl_rift()): one model per design
# row, the exposure levels against the first level, the trend per unit of a
# numeric variable, and the survival contrasts at a time point.

# The environment model formulas are built in: a child of the caller's, so
# `confounders` can name functions and objects of the session, with the
# survival helpers bound so `Surv()`, `strata()` and `cluster()` resolve
# without survival being attached.
rift_model_env <- function(env) {
  fenv <- new.env(parent = env)
  if (requireNamespace("survival", quietly = TRUE)) {
    fenv$Surv <- survival::Surv
    fenv$strata <- survival::strata
    fenv$cluster <- survival::cluster
  }
  fenv
}

rift_formula <- function(lhs, confounders, env) {
  text <- paste(lhs, "~ .exposure", confounders)
  tryCatch(
    stats::as.formula(text, env = env),
    error = function(e) {
      abort(
        "Could not build the model formula `", text, "` from the `confounders` column of ",
        "`design`: ", conditionMessage(e)
      )
    }
  )
}

# Fit the model of a comparative type and tidy it on the reported scale.
# Returns a data frame with `level` (the exposure level of each
# coefficient, "" for a numeric trend) and estimate, std.error, statistic,
# p.value, conf.low and conf.high. Errors, including non-convergence, are
# raised and captured by the caller.
rift_fit <- function(base_type, df, confounders, ci, arguments, fenv, time2 = FALSE) {
  glm_fit <- function(family, what, lhs = ".outcome") {
    fit <- stats::glm(rift_formula(lhs, confounders, fenv), data = df, family = family)
    check_converged(fit, what)
  }
  res <- switch(base_type,
    hr = {
      lhs <- if (time2) "Surv(.time_orig, .time2, .event)" else "Surv(.time, .event)"
      robust <- rift_argument(arguments, "robust", logical = TRUE)
      args <- list(rift_formula(lhs, confounders, fenv), data = df)
      if (!is.null(robust)) args$robust <- robust
      tidy_model(do.call(survival::coxph, args), conf.level = ci, exponentiate = TRUE)
    },
    or = tidy_model(glm_fit(stats::binomial(), "logistic model"), conf.level = ci, exponentiate = TRUE),
    irr = tidy_model(glm_fit(stats::poisson(), "Poisson model"), conf.level = ci, exponentiate = TRUE),
    irrrob = {
      fit <- glm_fit(stats::poisson(), "Poisson model")
      tidy_wald(fit, ci, exponentiate = TRUE, vcov = vcov_sandwich(fit))
    },
    diff = tidy_model(stats::lm(rift_formula(".outcome", confounders, fenv), data = df), conf.level = ci),
    fold = tidy_model(glm_fit(stats::gaussian(link = "log"), "log-linear model"), conf.level = ci, exponentiate = TRUE),
    foldlog = tidy_model(stats::lm(rift_formula("log(.outcome)", confounders, fenv), data = df), conf.level = ci, exponentiate = TRUE),
    rr = , rd = {
      approach <- rift_argument(arguments, "approach", default = "margstd_delta", choices = risk_approaches)
      formula <- rift_formula(".outcome", confounders, fenv)
      if (is.factor(df$.exposure)) {
        out <- fit_risk_regression(formula, df, ".exposure", base_type, approach, ci)
        out <- out[!out$reference, , drop = FALSE]
        out$term <- paste0(".exposure", out$level)
        out
      } else {
        switch(approach,
          margstd_delta = abort(
            "Marginal standardization (the default `approach`) needs a categorical exposure; ",
            "a `trend` needs `arguments = list(approach = \"glm\")`, `\"glm_startp\"` or `\"robpoisson\"`."
          ),
          glm = risk_glm(formula, df, base_type, ci, start = FALSE),
          glm_startp = risk_glm(formula, df, base_type, ci, start = TRUE),
          robpoisson = risk_robpoisson(formula, df, base_type, ci)
        )
      }
    }
  )
  res <- res[startsWith(res$term, ".exposure"), , drop = FALSE]
  res$level <- substring(res$term, nchar(".exposure") + 1L)
  for (col in c("std.error", "statistic", "p.value")) {
    if (is.null(res[[col]])) res[[col]] <- NA_real_
  }
  res[c("level", "estimate", "std.error", "statistic", "p.value", "conf.low", "conf.high")]
}

# The survival contrasts: Kaplan-Meier or Aalen-Johansen estimates per level
# at the time point, contrasted with rift_survival_difference()'s arithmetic.
rift_fit_survdiff <- function(base_type, df, ci, arguments, event_type, time2, fenv) {
  timepoint <- rift_argument(arguments, "timepoint", numeric = TRUE)
  if (is.null(timepoint)) {
    abort("type \"", base_type, "\" needs a `timepoint` in the `arguments` column of `design`.")
  }
  estimand <- if (startsWith(base_type, "surv")) "survival" else "cuminc"
  type <- if (endsWith(base_type, "diff")) "diff" else "ratio"
  approach <- rift_argument(arguments, "approach", default = "mover", choices = c("mover", "squareadd"))
  lhs <- if (time2) "Surv(.time_orig, .time2, .event_compete)" else "Surv(.time, .event_compete)"
  fit <- do.call(survival::survfit, list(formula = rift_formula(lhs, "", fenv), data = df, conf.int = ci))
  multistate <- inherits(fit, "survfitms")
  if (multistate && estimand == "survival") {
    abort("type \"", base_type, "\" is not meaningful with competing events; use \"cumincdiff\" or \"cumincratio\".")
  }
  if (is.null(fit$strata) || length(fit$strata) < 2L) {
    abort("The survival contrast needs at least two exposure levels with observations.")
  }
  at <- survfit_at_times(fit, timepoint, type = if (!multistate && estimand == "cuminc") "risk" else NULL,
                         term = ".exposure", state = event_type)
  if (at$level[1] != levels(df$.exposure)[1]) {
    abort("The reference level \"", levels(df$.exposure)[1], "\" has no observations.")
  }
  res <- survdiff_from_estimates(at$estimate, at$conf.low, at$conf.high, at$std.error, type, approach, ci)
  data.frame(level = at$level[-1], res, stringsAsFactors = FALSE)
}

# The cell of each exposure level from the fitted model: the reference text,
# "estimate (low, high)", "--" when the level has no finite estimate, and the
# nmin text for a sparse level. `levels` are the model's levels (joint levels
# for a "_joint" row), `reference` marks the one that is the reference.
rift_model_cells <- function(res, levels, reference, ratio, digits, decrease, scale, suffix, to,
                             reference_label, nmin, counts, error) {
  null_value <- if (ratio) 1 else 0
  out <- lapply(seq_along(levels), function(j) {
    lvl <- levels[j]
    if (reference[j]) {
      stats <- list(estimate = null_value)
      fmt <- list(estimate = rift_number(null_value, digits))
      cell <- rift_reference_cell(null_value, reference_label)
    } else {
      row <- if (is.null(res)) res else res[res$level == lvl, , drop = FALSE]
      if (is.null(row) || !nrow(row) || is.na(row$estimate) ||
          any(!is.finite(c(row$estimate, row$conf.low, row$conf.high)))) {
        stats <- list(estimate = NA_real_, conf.low = NA_real_, conf.high = NA_real_)
        fmt <- list(estimate = "--", conf.low = "--", conf.high = "--")
        cell <- "--"
      } else {
        stats <- as.list(row[c("estimate", "std.error", "statistic", "p.value", "conf.low", "conf.high")])
        fmt <- list(
          estimate = rift_number(row$estimate, digits, decrease, scale),
          std.error = style_sigfig(row$std.error, digits = 3),
          statistic = style_sigfig(row$statistic, digits = 3),
          p.value = style_pvalue(row$p.value),
          conf.low = rift_number(row$conf.low, digits, decrease, scale),
          conf.high = rift_number(row$conf.high, digits, decrease, scale)
        )
        cell <- rift_ci_cell(row$estimate, row$conf.low, row$conf.high, digits, to, decrease, scale, suffix)
      }
    }
    # a level without observations has no count; the trend has one count
    count <- if (nzchar(lvl)) counts[lvl] else counts[[1]]
    if (is.na(count)) count <- 0L
    if (count < nmin) {
      cell <- rift_suppressed_cell(nmin)
    }
    list(cell = cell, stats = stats, fmt = fmt)
  })
  out
}
