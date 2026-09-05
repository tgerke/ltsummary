#' Survival table
#'
#' @description
#' Summarizes survival curves from `survival::survfit()` in a table: the
#' survival probability at given `times`, or the survival time at given
#' quantiles (`probs`), with confidence limits. The interface is that of
#' `gtsummary::tbl_survfit()`, and the survival package must be installed.
#'
#' `x` can be a single `survfit` object, a list of them, or a data frame.
#' With a data frame, a survfit model is fit for each variable in `include`
#' as the stratifying variable, with `y` as the outcome, e.g.
#' `tbl_survfit(trial, y = Surv(ttdeath, death), include = c(trt, grade), times = 12)`.
#' Each model may have at most one stratifying variable; a model without one
#' (`~ 1`) is shown on a single row labelled "Overall".
#'
#' @param x (`survfit`, `list` or `data.frame`)\cr A `survfit` object, a list
#'   of `survfit` objects, or a data frame.
#' @param times (`numeric`)\cr The times at which to report survival
#'   probabilities. One of `times` and `probs` must be given.
#' @param probs (`numeric`)\cr Probabilities in (0, 1) at which to report
#'   survival quantiles, e.g. `probs = 0.5` for the median survival time.
#' @param statistic (`string`)\cr The statistic shown in each cell, with
#'   statistic names in curly braces. Default is
#'   `"{estimate} ({conf.low}, {conf.high})"`; `{n.risk}` and `{std.error}`
#'   are also available with `times`.
#' @param label ([formula-list][syntax])\cr Labels for the stratifying
#'   variables, e.g. `list(trt = "Treatment")`, or a string that labels
#'   every model. The default for each is the `label` attribute of the
#'   variable in the model's data, or the variable name.
#' @param label_header (`string`)\cr The column header, with `{time}` or
#'   `{prob}` standing for the value of the column. Default is
#'   `"**Time {time}**"` with `times` and
#'   `"**{style_sigfig(prob, scale=100)}% Percentile**"` with `probs`.
#' @param estimate_fun (`function`)\cr Function that formats the estimate and
#'   its confidence limits. Default is `label_style_percent(suffix = "%")`
#'   for survival probabilities and [label_style_sigfig()] for survival
#'   times.
#' @param missing (`string`)\cr Text shown when an estimate cannot be
#'   computed, for example the median survival when fewer than half of the
#'   subjects had the event. Default is an em dash.
#' @param type (`string`)\cr Transformation of the survival probabilities
#'   reported with `times`, ignored with `probs`: `"survival"` (the default,
#'   the probability itself), `"risk"` (`1 - x`) or `"cumhaz"` (`-log(x)`).
#'   Not available for multi-state models.
#' @param y (`string` or expression)\cr With a data frame, the outcome used
#'   in every model, e.g. `Surv(ttdeath, death)` or
#'   `"Surv(ttdeath, death)"`.
#' @param include ([selector][select_helpers])\cr With a data frame, the
#'   columns to use as stratifying variables, one model each. Columns named
#'   in `y` are left out. Default is `everything()`.
#' @param conf.level (`scalar numeric`)\cr With a data frame, the confidence
#'   level of the models. Default is `0.95`. The models in a `survfit` object
#'   keep their own level.
#' @param ... Not used.
#'
#' @section Formula specification:
#' `add_p()` and `add_n()` re-fit from the formula and data of the
#' `survfit()` call, so both must be evaluable where `tbl_survfit()` is
#' called. A formula written in the call works; with a data frame passed to
#' `tbl_survfit()` the models are built so that they always are. See
#' [tbl_survfit_errors] for what to do when they are not.
#'
#' @section Multi-state models:
#' For a competing-risks model (a `Surv()` outcome with a factor status), the
#' table shows the probability of the first state after censoring, with a
#' message naming it. `type` cannot be used, and `add_nevent()` is not
#' available.
#'
#' @section Why this is not an S3 generic:
#' gtsummary's `tbl_survfit()` is a generic with `survfit`, `list` and
#' `data.frame` methods. When both packages are attached, a method of the
#' same name in ltsummary would be found by gtsummary's generic as well
#' (see [tbl_regression()]), so ltsummary exposes one plain function that
#' accepts the three kinds of input.
#'
#' @return A table of class `c("tbl_survfit", "ltsummary")`, with the
#'   `survfit` objects in `x$inputs$x`.
#' @family survival tables
#' @family table builders
#' @seealso [add_p_survfit], [add_n_survfit] and [add_nevent_survfit] for the
#'   columns that can be added, and [inline_text()] for reporting cells in
#'   text.
#' @export
#' @examplesIf requireNamespace("survival", quietly = TRUE)
#' library(survival)
#'
#' # Example 1 ----------------------------------
#' # a single survfit object, with a header for each time
#' tbl_survfit(
#'   survfit(Surv(ttdeath, death) ~ trt, trial),
#'   times = c(12, 24),
#'   label_header = "**{time} Month**"
#' )
#'
#' # Example 2 ----------------------------------
#' # a data frame: one model per variable, the median survival time
#' tbl_survfit(
#'   trial,
#'   y = "Surv(ttdeath, death)",
#'   include = c(trt, grade),
#'   probs = 0.5,
#'   label_header = "**Median Survival**"
#' )
#'
#' # Example 3 ----------------------------------
#' # a list of survfit objects, with a p-value and the counts
#' list(survfit(Surv(ttdeath, death) ~ 1, trial),
#'      survfit(Surv(ttdeath, death) ~ trt, trial)) |>
#'   tbl_survfit(times = c(12, 24)) |>
#'   add_n() |>
#'   add_nevent() |>
#'   add_p()
#'
#' # Example 4 ----------------------------------
#' # a competing-risks model: the probability of death from cancer
#' set.seed(1123)
#' trial2 <- trial
#' trial2$death_cr <- factor(ifelse(
#'   trial2$death == 0, "censor",
#'   ifelse(runif(nrow(trial2)) < 0.5, "death from cancer", "death other causes")
#' ))
#' survfit(Surv(ttdeath, death_cr) ~ grade, data = trial2) |>
#'   tbl_survfit(times = c(12, 24), label = "Tumor Grade")
tbl_survfit <- function(x,
                        times = NULL,
                        probs = NULL,
                        statistic = "{estimate} ({conf.low}, {conf.high})",
                        label = NULL,
                        label_header = ifelse(!is.null(times), "**Time {time}**", "**{style_sigfig(prob, scale=100)}% Percentile**"),
                        estimate_fun = ifelse(!is.null(times), label_style_percent(suffix = "%"), label_style_sigfig()),
                        missing = "\u2014",
                        type = NULL,
                        y = NULL,
                        include = everything(),
                        conf.level = 0.95,
                        ...) {
  call <- match.call()
  env <- parent.frame()
  if (missing(x)) {
    abort("The `x` argument cannot be missing.")
  }
  if (!requireNamespace("survival", quietly = TRUE)) {
    abort("The survival package must be installed to use `tbl_survfit()`.")
  }
  if (is.null(times) == is.null(probs)) {
    abort("Specify one and only one of arguments `times` and `probs`.")
  }
  if (!is.null(times) && (!is.numeric(times) || anyNA(times))) {
    abort("The `times` argument must be a numeric vector.")
  }
  if (!is.null(probs) && (!is.numeric(probs) || anyNA(probs) || any(probs <= 0 | probs >= 1))) {
    abort("The `probs` argument must be a numeric vector with values between 0 and 1.")
  }
  if (missing(statistic)) {
    statistic <- theme_element(
      "tbl_survfit-arg:statistic",
      paste0("{estimate} ({conf.low}", theme_element("pkgwide-str:ci.sep", ", "), "{conf.high})")
    )
  }
  if (missing(label_header)) label_header <- translate_string(label_header)
  check_string(statistic)
  check_string(label_header)
  check_function(estimate_fun)
  check_string(missing)
  if (!is.null(type)) {
    type <- arg_match(type, c("survival", "risk", "cumhaz"))
    if (!is.null(probs)) {
      abort("Cannot use the `type` argument when the `probs` argument is specified.")
    }
  }
  if (is.character(label)) {
    check_string(label)
  }

  if (is.data.frame(x)) {
    fits <- survfit_models(x, substitute(y), substitute(include), conf.level, env)
    models <- lapply(fits, function(fit) survfit_parts(fit, environment()))
  } else {
    fits <- if (inherits(x, "survfit")) list(x) else x
    if (!is.list(fits) || !all(vapply(fits, inherits, logical(1), "survfit"))) {
      abort("The `x` argument must be a survfit object, a list of survfit objects, or a data frame.")
    }
    models <- lapply(fits, survfit_parts, env = env)
  }
  n_overall <- 0L
  for (i in seq_along(models)) {
    if (is.null(models[[i]]$variable)) {
      n_overall <- n_overall + 1L
      models[[i]]$variable <- paste0("..overall_", n_overall, "..")
      models[[i]]$label <- translate_string("Overall")
    }
  }
  variables <- vapply(models, `[[`, character(1), "variable")
  if (anyDuplicated(variables)) {
    inform(
      "The survfit objects are not uniquely identified by the stratifying variable names. ",
      "This could cause issues in subsequent calls, such as `tbl_survfit() |> add_p()`."
    )
    variables <- make.unique(variables, sep = "_")
    for (i in seq_along(models)) models[[i]]$variable <- variables[i]
  }
  names(models) <- variables
  names(fits) <- variables

  label <- if (is.character(label)) {
    rep_named(variables, list(label))
  } else {
    resolve_formula_list(label, variables, env = env, arg = "label")
  }
  check_formula_list_values(label, "label", function(v) is.character(v) && length(v) == 1L && !is.na(v), "a string")
  for (v in variables) {
    if (!is.null(label[[v]])) models[[v]]$label <- label[[v]]
  }

  values <- if (!is.null(times)) times else probs
  stat_cols <- paste0("stat_", seq_along(values))
  rows <- list()
  for (v in variables) {
    rows <- c(rows, survfit_stat_rows(models[[v]], times, probs, type, estimate_fun, missing))
  }
  stats <- bind_stat_rows(rows)
  check_survfit_statistic(statistic, stats)
  body <- build_survfit_body(models, statistic, stats, stat_cols)

  res <- new_ltsummary(
    body,
    stats = list(tbl_survfit = stats),
    models = models,
    inputs = list(
      x = fits, times = times, probs = probs, statistic = statistic, label = label,
      label_header = label_header, estimate_fun = estimate_fun, missing = missing, type = type
    ),
    call_list = list(tbl_survfit = call),
    class = "tbl_survfit"
  )
  res <- .modify_table_styling(
    res, "label", label = paste0("**", translate_string("Characteristic"), "**"), hide = FALSE
  )
  res <- .modify_table_styling(
    res, "label", rows = rows_predicate(quote(row_type %in% c("level", "missing"))), indent = 4L
  )
  res <- .modify_table_styling(res, stat_cols, hide = FALSE)
  stat_col_name <- if (!is.null(times)) "modify_stat_time" else "modify_stat_prob"
  res$table_styling$header[[stat_col_name]] <- NA_real_
  res$table_styling$header[[stat_col_name]][match(stat_cols, res$table_styling$header$column)] <- values
  res <- modify_header(res, all_stat_cols() ~ label_header)
  res$call_list <- list(tbl_survfit = call)
  res
}

# The data frame route: one survfit model per variable in `include`, with
# `y` as the outcome. `Surv` resolves through the formula environment even
# when survival is not attached.
survfit_models <- function(data, y_expr, include_expr, conf.level, env) {
  check_conf_level(conf.level)
  y <- uvregression_variable(y_expr, data, env, "y")
  if (is.null(y)) {
    abort("The `y` argument cannot be missing when `x` is a data frame.")
  }
  fenv <- new.env(parent = env)
  fenv$Surv <- survival::Surv
  outcome <- tryCatch(eval(str2lang(y), data, fenv), error = function(e) NULL)
  if (!inherits(outcome, "Surv")) {
    abort(
      "The `y` argument must be a string or expression that evaluates to an object of class ",
      "<Surv>, most often created with `survival::Surv()`."
    )
  }
  include <- eval_select(include_expr, names(data), env = env, data = data, arg = "include")
  include <- setdiff(include, all.vars(str2lang(y)))
  if (!length(include)) {
    abort("No variables were selected in the `include` argument.")
  }
  lapply(include, function(variable) {
    formula <- stats::reformulate(backtick(variable), response = str2lang(y), env = fenv)
    do.call(survival::survfit, list(formula = formula, data = data, conf.int = conf.level))
  })
}

backtick <- function(x) {
  ifelse(make.names(x) != x & !grepl("^`.*`$", x), paste0("`", x, "`"), x)
}

# What a model contributes to the table: its stratifying variable, the
# label, and the formula and data of the call when they can be evaluated
# (`add_p()` and `add_n()` need them).
survfit_parts <- function(fit, env) {
  if (inherits(fit, "survfitcox")) {
    abort("The `x` argument cannot be a survfit object computed from a Cox model (class <survfitcox>).")
  }
  cl <- fit$call
  formula <- tryCatch(eval(cl$formula, envir = env), error = function(e) NULL)
  if (!inherits(formula, "formula")) formula <- NULL
  data <- tryCatch(eval(cl$data, envir = env), error = function(e) NULL)
  if (!is.data.frame(data)) data <- NULL
  term <- if (!is.null(formula)) attr(stats::terms(formula), "term.labels") else character()
  variable <- if (!is.null(formula)) all.vars(formula[[3]])[1] else NA_character_
  if (length(term) > 1L) {
    abort(
      "`tbl_survfit()` supports survfit objects with no more than one stratifying variable. ",
      "The model is stratified by ", paste0("\"", all.vars(formula[[3]]), "\"", collapse = ", "), "."
    )
  }
  stratified <- !is.null(fit$strata)
  if (stratified && is.na(variable)) {
    variable <- sub("=.*$", "", names(fit$strata)[1])
  }
  label <- if (stratified && !is.null(data) && !is.na(variable)) attr(data[[variable]], "label") %||% variable else variable
  list(
    fit = fit, formula = formula, data = data, stratified = stratified,
    variable = if (stratified) variable, label = if (stratified) label,
    term = if (length(term)) term else NA_character_
  )
}

# Level of a stratum, without the "term=" prefix survival adds.
strata_levels <- function(strata, term) {
  strata <- as.character(strata)
  if (is.na(term)) {
    return(sub("^[^=]*=", "", strata))
  }
  prefix <- paste0(term, "=")
  ifelse(startsWith(strata, prefix), substr(strata, nchar(prefix) + 1L, nchar(strata)), strata)
}

# Long-format statistics of one model: estimate, confidence limits (and at
# `times`, the number at risk and the standard error) per stratum and column.
survfit_stat_rows <- function(model, times, probs, type, estimate_fun, missing) {
  fit <- model$fit
  if (!is.null(times)) {
    df <- survfit_at_times(fit, times, type, model$term)
  } else {
    df <- survfit_at_probs(fit, probs, model$term)
  }
  fmt_estimate <- function(v) if (is.na(v)) missing else format_stat(v, estimate_fun)
  fmt_number <- label_style_number(digits = 1)
  rows <- list()
  for (i in seq_len(nrow(df))) {
    for (nm in setdiff(names(df), c("level", "column"))) {
      value <- df[[nm]][i]
      rows[[length(rows) + 1L]] <- list(
        variable = model$variable, variable_level = df$level[i], group_level = NA_character_,
        column = df$column[i], context = "survfit", stat_name = nm, stat = value,
        stat_fmt = if (nm %in% c("estimate", "conf.low", "conf.high")) fmt_estimate(value) else format_stat(value, fmt_number),
        warning = NA_character_, error = NA_character_
      )
    }
  }
  rows
}

# `state` names the state of a multi-state model to read; without it the
# first state after censoring is used, with a message.
survfit_at_times <- function(fit, times, type, term, state = NULL) {
  start.time <- 0
  if (min(fit$time) < 0) {
    inform(
      "Negative times have been observed, so the minimum observed time is used as the start time."
    )
    start.time <- min(fit$time)
  }
  s <- summary(survival::survfit0(fit, start.time), times = times, extend = TRUE)
  if (inherits(s, "summary.survfitms")) {
    if (!is.null(type)) {
      abort("Cannot use the `type` argument with multi-state survfit models.")
    }
    if (is.null(state)) {
      state <- setdiff(s$states, "(s0)")[1]
      inform("Multi-state model detected. Showing probabilities into state '", state, "'.")
    }
    j <- match(state, colnames(s$pstate))
    if (is.na(j)) {
      abort(
        "State \"", state, "\" is not a state of the model. Available: ",
        paste0("\"", setdiff(s$states, "(s0)"), "\"", collapse = ", "), "."
      )
    }
    estimate <- s$pstate[, j]
    lower <- s$lower[, j]
    upper <- s$upper[, j]
    std.error <- s$std.err[, j]
    n.risk <- s$n.risk[, 1]
  } else {
    estimate <- s$surv
    lower <- s$lower
    upper <- s$upper
    std.error <- s$std.err
    n.risk <- s$n.risk
  }
  type <- type %||% "survival"
  if (type == "risk") {
    conf.low <- 1 - upper
    conf.high <- 1 - lower
    estimate <- 1 - estimate
  } else if (type == "cumhaz") {
    conf.low <- -log(upper)
    conf.high <- -log(lower)
    estimate <- -log(estimate)
  } else {
    conf.low <- lower
    conf.high <- upper
  }
  data.frame(
    level = if (!is.null(s$strata)) strata_levels(s$strata, term) else NA_character_,
    column = paste0("stat_", match(s$time, times)),
    n.risk = as.numeric(n.risk), estimate = as.numeric(estimate), std.error = as.numeric(std.error),
    conf.low = as.numeric(conf.low), conf.high = as.numeric(conf.high),
    stringsAsFactors = FALSE
  )
}

survfit_at_probs <- function(fit, probs, term) {
  q <- stats::quantile(fit, probs = probs)
  as_matrix <- function(m) if (is.matrix(m)) m else matrix(m, nrow = 1L)
  estimate <- as_matrix(q$quantile)
  lower <- as_matrix(q$lower)
  upper <- as_matrix(q$upper)
  level <- if (!is.null(fit$strata)) strata_levels(rownames(estimate), term) else NA_character_
  data.frame(
    level = rep(level, times = length(probs)),
    column = rep(paste0("stat_", seq_along(probs)), each = nrow(estimate)),
    estimate = as.numeric(estimate), conf.low = as.numeric(lower), conf.high = as.numeric(upper),
    stringsAsFactors = FALSE
  )
}

check_survfit_statistic <- function(statistic, stats) {
  requested <- extract_braces(statistic)[[1]]
  available <- unique(stats$stat_name)
  if (!length(requested)) {
    abort("The `statistic` argument must reference at least one statistic in curly braces, e.g. \"{estimate}\".")
  }
  bad <- setdiff(requested, available)
  if (length(bad)) {
    abort(
      "Statistic \"", bad[1], "\" in the `statistic` argument is not available. Select among ",
      paste0("\"", available, "\"", collapse = ", "), "."
    )
  }
  invisible(statistic)
}

# One label row per model; stratified models add one level row per stratum.
build_survfit_body <- function(models, statistic, stats, stat_cols) {
  rows <- list()
  add_row <- function(variable, var_label, row_type, label, cells) {
    rows[[length(rows) + 1L]] <<- c(
      list(variable = variable, var_label = var_label, row_type = row_type, label = label),
      stats::setNames(as.list(cells), stat_cols)
    )
  }
  for (v in names(models)) {
    m <- models[[v]]
    cells_for <- function(level) {
      vapply(stat_cols, function(col) {
        sub_braces(statistic, stat_fmt_list(stats, v, col, variable_level = level))
      }, character(1), USE.NAMES = FALSE)
    }
    if (m$stratified) {
      add_row(v, m$label, "label", m$label, rep(NA_character_, length(stat_cols)))
      levels <- unique(stats$variable_level[stats$variable == v & !is.na(stats$variable_level)])
      for (lvl in levels) add_row(v, m$label, "level", lvl, cells_for(lvl))
    } else {
      add_row(v, m$label, "label", m$label, cells_for(NULL))
    }
  }
  body <- as.data.frame(
    lapply(names(rows[[1]]), function(nm) vapply(rows, function(r) as.character(r[[nm]]), character(1))),
    stringsAsFactors = FALSE
  )
  names(body) <- names(rows[[1]])
  body
}

# The formula and data of a model, for add_p() and add_n(); both come from
# the survfit() call.
survfit_formula_data <- function(model, fun) {
  if (is.null(model$formula) || is.null(model$data)) {
    abort(
      "There was an error executing `", fun, "()`. The formula and data of the original ",
      "`survival::survfit()` call for \"", model$variable, "\" could not be evaluated. ",
      "See `?tbl_survfit_errors` for a possible solution."
    )
  }
  model[c("formula", "data")]
}

#' Add p-value to a survival table
#'
#' Calculates and adds a p-value comparing the survival curves of each
#' stratified model in a table created with [tbl_survfit()]. Called as
#' `add_p()` on a `tbl_survfit` object.
#'
#' @section Arguments:
#' * `x` (`tbl_survfit`)\cr A table created with [tbl_survfit()].
#' * `test` (`string` or [formula-list][syntax])\cr The test: one of
#'   `"logrank"`, `"survdiff"`, `"petopeto_gehanwilcoxon"`, `"coxph_lrt"`,
#'   `"coxph_wald"` and `"coxph_score"`. A string applies to every model; a
#'   formula list sets the test per variable, e.g.
#'   `list(trt ~ "logrank", grade ~ "survdiff")`. Default is `"logrank"`.
#'   See [tests] for how each is computed.
#' * `test.args` (named `list` or [formula-list][syntax])\cr Additional
#'   arguments passed to the test, e.g. `list(rho = 0.5)` for a test of the
#'   G-rho family with `test = "survdiff"`. A named list applies to every
#'   model; a formula list sets the arguments per variable.
#' * `pvalue_fun` (`function`)\cr Function that rounds and formats the
#'   p-values. Default is `label_style_pvalue(digits = 1)`.
#' * `include` ([selector][select_helpers])\cr The stratified models to
#'   compute a p-value for. Default is `everything()`.
#' * `...` Not used.
#'
#' @section Note:
#' The p-values are computed by `survival::survdiff()` or
#' `survival::coxph()` from the formula and data of the original `survfit()`
#' call, so both must be evaluable; see the formula specification section
#' of [tbl_survfit()] and [tbl_survfit_errors].
#'
#' @return A `tbl_survfit` table with a `p.value` column.
#' @family survival tables
#' @name add_p_survfit
#' @examplesIf requireNamespace("survival", quietly = TRUE)
#' library(survival)
#'
#' tbl <- list(
#'   survfit(Surv(ttdeath, death) ~ grade, trial),
#'   survfit(Surv(ttdeath, death) ~ trt, trial)
#' ) |>
#'   tbl_survfit(times = c(12, 24))
#'
#' # Example 1 ----------------------------------
#' tbl |>
#'   add_p()
#'
#' # Example 2 ----------------------------------
#' # a test of the G-rho family, with `rho` passed to `survdiff()`
#' tbl |>
#'   add_p(test = "survdiff", test.args = list(rho = 0.5))
NULL

survfit_tests <- c("logrank", "survdiff", "petopeto_gehanwilcoxon", "coxph_lrt", "coxph_wald", "coxph_score")

#' @exportS3Method
#' @noRd
lts_add_p.tbl_survfit <- function(x,
                                  test = "logrank",
                                  test.args = NULL,
                                  pvalue_fun = label_style_pvalue(digits = 1),
                                  include = everything(),
                                  ...) {
  updated_call_list <- c(x$call_list, list(add_p = match.call()))
  env <- parent.frame()
  if (missing(pvalue_fun)) pvalue_fun <- theme_element("pkgwide-fn:pvalue_fun", pvalue_fun)
  check_function(pvalue_fun)
  stratified <- names(x$models)[vapply(x$models, `[[`, logical(1), "stratified")]
  include <- eval_select(substitute(include), stratified, env = env, meta = table_meta(x), arg = "include")
  if (!length(include)) {
    abort("There are no stratified models selected, and `add_p()` cannot be run.")
  }

  if (is.character(test)) {
    check_string(test)
    test <- rep_named(include, list(test))
  } else {
    test <- resolve_formula_list(test, stratified, env = env, arg = "test", meta = table_meta(x))
    test <- fill_formula_defaults(test, include, "logrank")
  }
  check_formula_list_values(
    test, "test",
    function(v) is.character(v) && length(v) == 1L && v %in% survfit_tests,
    paste0("one of ", paste0("\"", survfit_tests, "\"", collapse = ", "))
  )
  test_names <- unlist(test[include])
  x <- modify_table_body(x, function(body) {
    body$test_name <- test_names[body$variable]
    relocate_column(body, "test_name", after = "variable")
  })

  if (is.list(test.args) && !inherits(test.args, "formula") &&
      !any(vapply(test.args, inherits, logical(1), "formula")) && !is.null(names(test.args))) {
    test.args <- rep_named(include, list(test.args))
  } else {
    test.args <- resolve_formula_list(test.args, stratified, env = env, arg = "test.args", meta = table_meta(x))
    test.args <- test.args[intersect(names(test.args), include)]
  }
  check_formula_list_values(
    test.args, "test.args",
    function(v) is.list(v) && !is.null(names(v)) && all(nzchar(names(v))),
    "a named list"
  )

  for (variable in include) survfit_formula_data(x$models[[variable]], "add_p")
  results <- lapply(include, function(variable) {
    model <- x$models[[variable]]
    fun <- function(...) run_survfit_test(test_names[[variable]], model, test.args[[variable]] %||% list())
    run_test(fun, data = NULL, variable = variable, by = NULL, group = NULL, type = NULL,
             value = NULL, test.args = NULL, conf.level = 0.95, tbl = x)
  })
  names(results) <- include
  x <- add_test_results(x, results, pvalue_fun, "add_p")
  x$call_list <- updated_call_list
  x
}

run_survfit_test <- function(test, model, test.args) {
  parts <- survfit_formula_data(model, "add_p")
  switch(test,
    logrank = survdiff_test(parts$formula, parts$data, rho = 0),
    petopeto_gehanwilcoxon = survdiff_test(parts$formula, parts$data, rho = 1),
    survdiff = do.call(survdiff_test, c(list(parts$formula, parts$data), test.args)),
    coxph_lrt = coxph_test(parts$formula, parts$data, "log", test.args),
    coxph_wald = coxph_test(parts$formula, parts$data, "wald", test.args),
    coxph_score = coxph_test(parts$formula, parts$data, "sc", test.args)
  )
}

# survdiff(): the chi-square statistic on the strata with a positive expected
# count (as broom::glance() counts the degrees of freedom).
survdiff_test <- function(formula, data, rho = 0, ...) {
  res <- survival::survdiff(formula, data = data, rho = rho, ...)
  expected <- if (is.matrix(res$exp)) rowSums(res$exp) else res$exp
  df <- sum(expected > 0) - 1L
  method <- if (rho == 0) {
    "Log-rank test"
  } else if (rho == 1) {
    "Peto & Peto modification of Gehan-Wilcoxon test"
  } else if (rho == 1.5) {
    "Tarone-Ware test"
  } else {
    paste0("G-rho test (\u03c1 = ", rho, ")")
  }
  data.frame(
    statistic = unname(res$chisq), df = df,
    p.value = stats::pchisq(res$chisq, df, lower.tail = FALSE), method = method,
    stringsAsFactors = FALSE
  )
}

# coxph(): the likelihood ratio, Wald or score test of summary(), the
# statistics broom::glance() reports as statistic.log, .wald and .sc.
coxph_test <- function(formula, data, type, test.args) {
  fit <- do.call(survival::coxph, c(list(formula, data = data), test.args))
  s <- summary(fit)
  test <- switch(type, log = s$logtest, wald = s$waldtest, sc = s$sctest)
  data.frame(
    statistic = unname(test[["test"]]), p.value = unname(test[["pvalue"]]),
    method = switch(type, log = "Cox regression (LRT)", wald = "Cox regression (Wald)", sc = "Cox regression (Score)"),
    stringsAsFactors = FALSE
  )
}

#' Add N to a survival table
#'
#' Adds a column with the number of observations in each model of a table
#' created with [tbl_survfit()], on the label rows. Called as `add_n()` on a
#' `tbl_survfit` object. The count is the number of observations the curves
#' were estimated from, `sum(x$n)` of the `survfit` object.
#'
#' @section Arguments:
#' * `x` (`tbl_survfit`)\cr A table created with [tbl_survfit()].
#' * `...` Not used.
#'
#' @return A `tbl_survfit` table with an `N` column.
#' @family survival tables
#' @name add_n_survfit
#' @examplesIf requireNamespace("survival", quietly = TRUE)
#' library(survival)
#' fit1 <- survfit(Surv(ttdeath, death) ~ 1, trial)
#' fit2 <- survfit(Surv(ttdeath, death) ~ trt, trial)
#'
#' # Example 1 ----------------------------------
#' list(fit1, fit2) |>
#'   tbl_survfit(times = c(12, 24)) |>
#'   add_n()
NULL

#' @exportS3Method
#' @noRd
lts_add_n.tbl_survfit <- function(x, ...) {
  updated_call_list <- c(x$call_list, list(add_n = match.call()))
  counts <- vapply(x$models, function(m) sum(m$fit$n), numeric(1))
  x <- add_survfit_count(x, counts, "N", paste0("**", translate_string("N"), "**"), after = "label")
  x$call_list <- updated_call_list
  x
}

#' Add number of events to a survival table
#'
#' Adds a column with the number of events observed in each model of a table
#' created with [tbl_survfit()], on the label rows. Called as `add_nevent()`
#' on a `tbl_survfit` object. Multi-state models are not supported.
#'
#' @section Arguments:
#' * `x` (`tbl_survfit`)\cr A table created with [tbl_survfit()].
#' * `...` Not used.
#'
#' @return A `tbl_survfit` table with an `nevent` column.
#' @family survival tables
#' @name add_nevent_survfit
#' @examplesIf requireNamespace("survival", quietly = TRUE)
#' library(survival)
#' fit1 <- survfit(Surv(ttdeath, death) ~ 1, trial)
#' fit2 <- survfit(Surv(ttdeath, death) ~ trt, trial)
#'
#' # Example 1 ----------------------------------
#' list(fit1, fit2) |>
#'   tbl_survfit(times = c(12, 24)) |>
#'   add_n() |>
#'   add_nevent()
NULL

#' @exportS3Method
#' @noRd
lts_add_nevent.tbl_survfit <- function(x, ...) {
  updated_call_list <- c(x$call_list, list(add_nevent = match.call()))
  if (any(vapply(x$models, function(m) inherits(m$fit, "survfitms"), logical(1)))) {
    abort(
      "Each of the survfit objects must have class <survfit> only. ",
      "Multi-state models are not supported by `add_nevent()`."
    )
  }
  counts <- vapply(x$models, function(m) sum(m$fit$n.event), numeric(1))
  after <- if ("N" %in% names(x$table_body)) "N" else "label"
  x <- add_survfit_count(x, counts, "nevent", paste0("**", translate_string("Event N"), "**"), after = after)
  x$call_list <- updated_call_list
  x
}

add_survfit_count <- function(x, counts, column, header, after) {
  if (column %in% names(x$table_body)) {
    abort("Column \"", column, "\" is already present in the table.")
  }
  x <- modify_table_body(x, function(body) {
    body[[column]] <- ifelse(body$row_type == "label", unname(counts[body$variable]), NA_real_)
    relocate_column(body, column, after = after)
  })
  x <- .modify_table_styling(x, column, label = header, fmt_fun = label_style_number(), hide = FALSE)
  fill_header_stats(x)
}

#' @exportS3Method
#' @noRd
lts_inline_text.tbl_survfit <- function(x,
                                        variable = NULL,
                                        level = NULL,
                                        pattern = NULL,
                                        time = NULL,
                                        prob = NULL,
                                        column = NULL,
                                        estimate_fun = x$inputs$estimate_fun,
                                        pvalue_fun = label_style_pvalue(prepend_p = TRUE),
                                        ...) {
  env <- parent.frame()
  if (missing(pvalue_fun)) pvalue_fun <- theme_element("pkgwide-fn:prependpvalue_fun", pvalue_fun)
  check_function(pvalue_fun)
  check_function(estimate_fun)
  check_string(pattern, allow_null = TRUE)
  check_string(level, allow_null = TRUE)
  column <- eval_select(substitute(column), names(x$table_body), env = env, arg = "column")
  if (sum(!is.null(time), !is.null(prob), length(column) > 0L) != 1L) {
    abort("Specify one and only one of `time`, `prob`, and `column` arguments.")
  }
  if (!is.null(time)) {
    if (!is.numeric(time) || length(time) != 1L || !time %in% x$inputs$times) {
      abort("The `time` argument must be one of ", paste(x$inputs$times, collapse = ", "), ".")
    }
    column <- paste0("stat_", match(time, x$inputs$times))
  }
  if (!is.null(prob)) {
    if (!is.numeric(prob) || length(prob) != 1L || !prob %in% x$inputs$probs) {
      abort("The `prob` argument must be one of ", paste(x$inputs$probs, collapse = ", "), ".")
    }
    column <- paste0("stat_", match(prob, x$inputs$probs))
  }
  if (length(column) != 1L) {
    abort("The `column` argument must select a single column.")
  }
  variable <- eval_select(substitute(variable), unique(x$table_body$variable), env = env,
                          meta = table_meta(x), arg = "variable")
  if (!length(variable)) {
    variable <- x$table_body$variable[1]
  }
  if (length(variable) != 1L) {
    abort("The `variable` argument must select a single variable.")
  }

  # the estimates are re-formatted with `estimate_fun` for patterns
  stats <- x$stats$tbl_survfit
  is_est <- stats$stat_name %in% c("estimate", "conf.low", "conf.high")
  stats$stat_fmt[is_est] <- vapply(stats$stat[is_est], function(v) {
    if (is.na(v)) x$inputs$missing else format_stat(v, estimate_fun)
  }, character(1))
  x$stats$tbl_summary <- stats
  inline_text_summary(x, variable = variable, column = column, level = level, pattern = pattern,
                      pvalue_fun = pvalue_fun)
}

#' Common sources of error with tbl_survfit()
#'
#' @description
#' When [add_n()] and [add_p()] are run after [tbl_survfit()], the formula
#' and data of the original `survival::survfit()` call are evaluated again
#' to count observations or compare the curves. They are evaluated where
#' `tbl_survfit()` was called, so the functions fail when the data frame is
#' not available there, for example when the model was fit inside a function
#' or a loop. Two ways to avoid the error:
#'
#' 1. Let `tbl_survfit()` build the models by passing it the data frame.
#'    This works when the models are stratified. Instead of
#'    ```r
#'    survfit(Surv(ttdeath, death) ~ trt, trial) |>
#'      tbl_survfit(times = c(12, 24))
#'    ```
#'    use
#'    ```r
#'    trial |>
#'      tbl_survfit(y = Surv(ttdeath, death), include = trt, times = c(12, 24))
#'    ```
#'
#' 2. Fit the model with the data frame inlined in the call, so that the
#'    `survfit` object carries its own data:
#'    ```r
#'    fit <- do.call(survfit, list(Surv(ttdeath, death) ~ 1, data = trial))
#'    tbl_survfit(fit, times = c(12, 24))
#'    ```
#'
#' @family survival tables
#' @name tbl_survfit_errors
NULL
