#' Custom summary table
#'
#' @description
#' `tbl_custom_summary()` builds a summary table whose cells are computed by
#' functions you supply: means adjusted for covariates, rates, treatment
#' effects within subgroups, or anything else a function can return. The
#' table has the structure of [tbl_summary()], and `add_overall()`,
#' `add_p()`, `add_n()`, `add_stat_label()`, `inline_text()` and the styling
#' functions work on it the same way. [ratio_summary()] and
#' [proportion_summary()] build ready-made `stat_fns` functions.
#'
#' @section The `stat_fns` contract:
#' Each cell calls the variable's `stat_fns` function with these named
#' arguments, so the function should accept `...`:
#' * `x`: for a continuous variable, its non-missing values in the cell;
#'   `NULL` for categorical and dichotomous variables.
#' * `data`: the cell's rows. For a continuous variable, the `by`-level
#'   subset of `data` without the `by` column and without rows where the
#'   variable is missing. For a categorical variable, the rows of one
#'   (`by` level, variable level) cell, without the `by` column and the
#'   variable's own column; unused factor levels and empty cells are still
#'   called, with zero rows.
#' * `full_data`: the full data frame; for categorical variables, without
#'   rows where the variable is missing.
#' * `variable` (`string`): the variable name.
#' * `by` (`character`): the `by` column name; for categorical variables the
#'   variable's own name is appended, and without `by` it is `character(0)`
#'   for continuous variables.
#' * `strata`: `NULL`.
#'
#' The function must return a one-row data frame; each column becomes a
#' statistic available to `statistic` under the column's name. (gtsummary
#' 2.7.0 documents `type` and `stat_display` arguments, but does not pass
#' them; ltsummary matches what is passed.)
#'
#' @section Caution:
#' [add_p()] tests the *row* variable against the `by` variable, ignoring the
#' summarized values; make sure that test answers your question.
#' [add_ci()] does not work on custom summary tables.
#'
#' @param data (`data.frame`)\cr A data frame.
#' @param by ([selector][select_helpers])\cr A single column of `data`. The
#'   statistics are stratified by its levels, one column per level. Rows with
#'   a missing `by` value are dropped with a message. Default is `NULL`.
#' @param label ([formula-list][syntax])\cr Variable labels. The default for
#'   each variable is its `label` attribute, or the column name.
#' @param stat_fns ([formula-list][syntax])\cr The function computing the
#'   statistics of each variable; see the contract below. Required.
#' @param statistic ([formula-list][syntax])\cr The statistics shown for each
#'   variable, as a string whose curly-brace names are columns of the
#'   `stat_fns` return, e.g. `~"{mean} ({conf.low}, {conf.high})"`. The
#'   missing-data statistics (`{N_obs}`, `{N_miss}`, `{N_nonmiss}`,
#'   `{p_miss}`, `{p_nonmiss}`) are also available. Required.
#' @param digits ([formula-list][syntax])\cr How the statistics are rounded:
#'   integers or formatting functions, possibly named by statistic. When not
#'   specified, defaults are guessed from each variable's own values, as for
#'   a continuous variable; character and date statistics print as they are.
#' @param type ([formula-list][syntax])\cr The summary type. Unlike
#'   [tbl_summary()], `"continuous"` is accepted for any variable class,
#'   since the statistics come from `stat_fns`.
#' @param value ([formula-list][syntax])\cr The level of a variable to show
#'   on a single row.
#' @param missing,missing_text,missing_stat As in [tbl_summary()]: whether
#'   and how to show a missing-value row.
#' @param include ([selector][select_helpers])\cr Variables to summarize.
#'   Default is `everything()`.
#' @param overall_row (`scalar logical`)\cr Whether to add a first row
#'   summarizing all observations. Default is `FALSE`.
#' @param overall_row_last (`scalar logical`)\cr Whether to place the overall
#'   row last. Default is `FALSE`.
#' @param overall_row_label (`string`)\cr Label of the overall row. Default
#'   is `"Overall"`.
#'
#' @return A table of class `c("tbl_custom_summary", "tbl_summary", "ltsummary")`.
#' @family table builders
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # mean age by tumor grade and treatment
#' mean_age <- function(data, ...) {
#'   data.frame(mean_age = mean(data$age, na.rm = TRUE))
#' }
#' trial |>
#'   tbl_custom_summary(
#'     by = trt,
#'     include = grade,
#'     stat_fns = ~mean_age,
#'     statistic = ~"{mean_age}",
#'     digits = ~1,
#'     overall_row = TRUE
#'   ) |>
#'   add_overall(last = TRUE) |>
#'   modify_footnote_header("Mean age, years", columns = all_stat_cols())
#'
#' # Example 2 ----------------------------------
#' # response rate with its confidence interval
#' trial |>
#'   tbl_custom_summary(
#'     by = trt,
#'     include = c(stage, grade),
#'     stat_fns = ~proportion_summary("response", value = 1),
#'     statistic = ~"{prop}% ({conf.low}, {conf.high})",
#'     digits = ~label_style_percent(digits = 1)
#'   ) |>
#'   modify_footnote_header(
#'     "Response rate (95% CI)",
#'     columns = all_stat_cols()
#'   )
tbl_custom_summary <- function(data,
                               by = NULL,
                               label = NULL,
                               stat_fns,
                               statistic,
                               digits = NULL,
                               type = NULL,
                               value = NULL,
                               missing = c("ifany", "no", "always"),
                               missing_text = "Unknown",
                               missing_stat = "{N_miss}",
                               include = everything(),
                               overall_row = FALSE,
                               overall_row_last = FALSE,
                               overall_row_label = "Overall") {
  check_data_frame(data)
  env <- parent.frame()
  by <- eval_select(substitute(by), names(data), env = env, data = data, arg = "by")
  include <- eval_select(substitute(include), names(data), env = env, data = data, arg = "include")
  if (missing(overall_row_label)) {
    overall_row_label <- translate_string(overall_row_label)
  }
  if (missing(stat_fns)) {
    abort("The `stat_fns` argument cannot be missing.")
  }
  if (missing(statistic)) {
    statistic <- theme_element("tbl_summary-arg:statistic", NULL)
    if (is.null(statistic)) {
      abort("The `statistic` argument cannot be missing.")
    }
  }
  if (missing(missing)) {
    missing <- theme_element(
      "tbl_custom_summary-arg:missing", theme_element("tbl_summary-arg:missing", "ifany")
    )
  }
  missing <- arg_match(missing, c("ifany", "no", "always"))
  if (missing(missing_text)) {
    missing_text <- theme_element(
      "tbl_custom_summary-arg:missing_text",
      theme_element("tbl_summary-arg:missing_text", translate_string(missing_text))
    )
  }
  check_string(missing_text)
  if (missing(value)) {
    value <- theme_element("tbl_custom_summary-arg:value", theme_element("tbl_summary-arg:value", NULL))
  }
  if (missing(type)) {
    type <- theme_element("tbl_custom_summary-arg:type", theme_element("tbl_summary-arg:type", NULL))
  }
  if (missing(digits)) {
    digits <- theme_element("tbl_custom_summary-arg:digits", theme_element("tbl_summary-arg:digits", NULL))
  }

  tbl_custom_summary_impl(
    data = data, by = by, include = include, label = label, stat_fns = stat_fns,
    statistic = statistic, digits = digits, type = type, value = value,
    missing = missing, missing_text = missing_text, missing_stat = missing_stat,
    overall_row = overall_row, overall_row_last = overall_row_last,
    overall_row_label = overall_row_label, env = env, call = match.call()
  )
}

# Standard-evaluation core shared with add_overall(): `by` and `include` are
# character vectors, `missing`/`missing_text`/`overall_row_label` are final
# strings, everything else is as passed by the user.
tbl_custom_summary_impl <- function(data, by, include, label, stat_fns, statistic, digits,
                                    type, value, missing, missing_text, missing_stat,
                                    overall_row, overall_row_last, overall_row_label,
                                    env, call) {
  data <- as.data.frame(data, stringsAsFactors = FALSE)
  if (!nrow(data) || !ncol(data)) {
    abort("The `data` argument must have at least one row and one column.")
  }
  check_scalar_logical(overall_row)
  check_scalar_logical(overall_row_last)
  check_string(overall_row_label)
  if (length(by) > 1L) {
    abort(
      "The `by` argument must be length 1 or empty. ",
      "Use `tbl_strata()` for more than one `by` variable."
    )
  }
  by <- if (length(by)) by else NULL
  data <- drop_missing_by_obs(data, by)
  include <- setdiff(include, by)
  if (!length(include)) {
    abort("The `include` argument must select at least one variable.")
  }
  check_variable_classes(data, c(include, by))
  if (overall_row) {
    data$.overall <- rep(TRUE, nrow(data))
    attr(data$.overall, "label") <- overall_row_label
    include <- append(include, ".overall", after = if (overall_row_last) length(include) else 0L)
  }
  bad_missing_stat <- setdiff(extract_braces(missing_stat)[[1]], missing_stat_names)
  if (length(bad_missing_stat)) {
    abort(
      "The `missing_stat` argument may only use ",
      paste0("{", missing_stat_names, "}", collapse = ", "), "."
    )
  }

  value <- resolve_formula_list(value, include, env, "value", data = data)
  default_type <- assign_summary_type(data, include, value)
  meta <- data.frame(name = include, var_type = unlist(default_type), stringsAsFactors = FALSE)
  type <- resolve_formula_list(type, include, env, "type", meta = meta, data = data)
  check_formula_list_values(
    type, "type",
    function(v) is.character(v) && length(v) == 1L && v %in% summary_types,
    paste0("one of ", paste0("\"", summary_types, "\"", collapse = ", "))
  )
  type <- utils::modifyList(default_type, type)[include]
  # no check_continuous_classes(): `type = ~"continuous"` on a factor is legal
  # here, the statistics come from `stat_fns` (observed in gtsummary 2.5.1)
  meta$var_type <- unlist(type)
  value <- assign_default_values(data, include, value, type)

  statistic <- resolve_formula_list(statistic, include, env, "statistic", meta = meta, data = data)
  stat_fns <- resolve_formula_list(stat_fns, include, env, "stat_fns", meta = meta, data = data)
  for (v in include) {
    if (is.null(statistic[[v]])) {
      abort("The `statistic` argument has no value for variable \"", v, "\".")
    }
    ok <- is.character(statistic[[v]]) && !anyNA(statistic[[v]]) &&
      (length(statistic[[v]]) == 1L || type[[v]] == "continuous2")
    if (!ok) {
      abort(
        "The value passed in the `statistic` argument for variable \"", v, "\" must be ",
        if (type[[v]] == "continuous2") "a character vector." else "a string."
      )
    }
    if (is.null(stat_fns[[v]])) {
      abort("The `stat_fns` argument has no value for variable \"", v, "\".")
    }
    if (!is.function(stat_fns[[v]])) {
      abort("Each value passed in the `stat_fns` argument must be a function.")
    }
  }

  label <- resolve_formula_list(label, include, env, "label", meta = meta, data = data)
  check_formula_list_values(label, "label", function(v) is.character(v) && length(v) == 1L && !is.na(v), "a string")
  label <- fill_formula_defaults(label, include, function(v) attr(data[[v]], "label") %||% v)

  digits <- resolve_formula_list(digits, include, env, "digits", meta = meta, data = data)
  user_digits <- digits
  # every variable is treated as continuous for the digits guess, whatever its
  # type, with the defaults guessed from the variable's own values (observed
  # in gtsummary 2.5.1: a factor guesses 0 digits, a constant logical 4)
  digits <- assign_summary_digits(data, statistic, rep_named(include, list("continuous")), digits)

  res <- compute_custom_stats(data, by, include, type, value, statistic, stat_fns,
                              digits, user_digits)
  stats <- res$stats
  for (v in include) {
    requested <- setdiff(unique(unlist(extract_braces(statistic[[v]]))), missing_stat_names)
    available <- unique(stats$stat_name[stats$variable == v & stats$context == "summary"])
    bad <- setdiff(requested, available)
    if (length(bad)) {
      abort(
        "Statistic \"", bad[1], "\" is not available for variable \"", v, "\". Select among ",
        paste0("\"", unique(c(missing_stat_names, available)), "\"", collapse = ", "), "."
      )
    }
  }
  report_stat_conditions(stats, "tbl_custom_summary()")

  table_body <- build_summary_body(
    include, type, label[include], statistic, missing = rep_named(include, list(missing)),
    missing_text = missing_text, missing_stat = missing_stat, stats, res$df_by
  )
  x <- new_ltsummary(
    table_body,
    stats = list(tbl_custom_summary = stats),
    df_by = res$df_by,
    inputs = list(
      data = data, by = by, include = include, label = label, stat_fns = stat_fns,
      statistic = statistic, digits = digits, type = type, value = value,
      missing = missing, missing_text = missing_text, missing_stat = missing_stat,
      overall_row = overall_row, overall_row_last = overall_row_last,
      overall_row_label = overall_row_label, env = env
    ),
    call_list = list(tbl_custom_summary = call),
    class = c("tbl_custom_summary", "tbl_summary")
  )
  add_summary_styling(x, statistic, type, res$df_by, by)
}

# Long-format statistics for tbl_custom_summary(): each cell's statistics come
# from the variable's `stat_fns` function, called as gtsummary 2.5.1 calls it
# (observed with probe functions; see the contract in the roxygen above).
compute_custom_stats <- function(data, by, include, type, value, statistic, stat_fns,
                                 digits, user_digits) {
  gb <- summary_by_groups(data, by)
  rows <- list()
  add <- function(variable, variable_level, group_level, column, context, stat_name,
                  stat, fmt_fun, warning = NA_character_, error = NA_character_) {
    rows[[length(rows) + 1L]] <<- list(
      variable = variable, variable_level = as.character(variable_level),
      group_level = as.character(group_level), column = column, context = context,
      stat_name = stat_name, stat = stat, stat_fmt = format_stat(stat, fmt_fun),
      warning = warning, error = error
    )
  }
  call_fn <- function(fn, args) {
    warn <- NA_character_
    err <- NA_character_
    result <- withCallingHandlers(
      tryCatch(do.call(fn, args), error = function(e) {
        err <<- conditionMessage(e)
        NULL
      }),
      warning = function(w) {
        warn <<- conditionMessage(w)
        invokeRestart("muffleWarning")
      }
    )
    if (is.na(err) && (!is.data.frame(result) || nrow(result) != 1L)) {
      err <- "the `stat_fns` function must return a one-row data frame"
      result <- NULL
    }
    list(result = result, warning = warn, error = err)
  }

  for (v in include) {
    fmt <- digits[[v]]
    fmt_for <- function(stat_name, stat) {
      # a text statistic the user gave no formatter for is shown as is; the
      # user's digits may be a single value or function rather than a list
      user_fmt <- if (is.list(user_digits[[v]])) user_digits[[v]][[stat_name]]
      if ((is.character(stat) || inherits(stat, "Date")) && is.null(user_fmt)) {
        return(as.character)
      }
      fmt[[stat_name]]
    }
    stat_names <- unique(unlist(extract_braces(statistic[[v]])))
    emit <- function(res, variable_level, g) {
      if (!is.na(res$error)) {
        for (nm in setdiff(stat_names, missing_stat_names)) {
          add(v, variable_level, g$level, g$column, "summary", nm, NA_real_, fmt[[nm]],
              res$warning, res$error)
        }
        return(invisible())
      }
      for (nm in names(res$result)) {
        stat <- res$result[[nm]][[1]]
        add(v, variable_level, g$level, g$column, "summary", nm, stat, fmt_for(nm, stat),
            res$warning, res$error)
      }
    }
    categorical <- type[[v]] %in% c("categorical", "dichotomous")
    fct_all <- as_factor_full(data[[v]])
    # for categorical variables, `full_data` excludes rows where the variable
    # is missing; for continuous variables it is the full input (observed)
    full_data_v <- if (categorical) data[!is.na(data[[v]]), , drop = FALSE] else data
    for (g in gb$groups) {
      vals <- data[[v]][g$idx]
      n_obs <- length(vals)
      n_miss <- sum(is.na(vals))
      miss_stats <- list(N_obs = n_obs, N_miss = n_miss, N_nonmiss = n_obs - n_miss,
                         p_miss = n_miss / n_obs, p_nonmiss = (n_obs - n_miss) / n_obs)
      for (nm in names(miss_stats)) {
        add(v, NA_character_, g$level, g$column, "missing", nm, miss_stats[[nm]], fmt[[nm]])
      }
      if (!categorical) {
        keep <- g$idx[!is.na(vals)]
        cell_data <- data[keep, setdiff(names(data), by), drop = FALSE]
        res <- call_fn(stat_fns[[v]], list(
          x = data[[v]][keep], data = cell_data, full_data = full_data_v,
          variable = v, by = by %||% character(0), strata = NULL
        ))
        emit(res, NA_character_, g)
      } else {
        keep_lvls <- if (type[[v]] == "dichotomous") as.character(value[[v]]) else levels(fct_all)
        for (lvl in keep_lvls) {
          cell_idx <- g$idx[!is.na(fct_all[g$idx]) & fct_all[g$idx] == lvl]
          cell_data <- data[cell_idx, setdiff(names(data), c(by, v)), drop = FALSE]
          res <- call_fn(stat_fns[[v]], list(
            x = NULL, data = cell_data, full_data = full_data_v,
            variable = v, by = c(by, v), strata = NULL
          ))
          emit(res, lvl, g)
        }
      }
    }
  }
  list(stats = bind_stat_rows(rows), df_by = gb$df_by)
}

#' Summarize a ratio
#'
#' Builds a `stat_fns` function for [tbl_custom_summary()] that reports the
#' ratio of two sums, e.g. an event rate over exposure time, with a Poisson
#' confidence interval. The returned statistics are `{num}`, `{denom}`,
#' `{ratio}`, `{conf.low}` and `{conf.high}`; the interval is only computed
#' when the numerator sum is a whole number.
#'
#' @param numerator,denominator (`string`)\cr Column names of the summed
#'   variables.
#' @param na.rm (`scalar logical`)\cr Whether missing values are removed from
#'   the sums. Default is `TRUE`.
#' @param conf.level (`scalar numeric`)\cr Confidence level of the interval.
#'   Default is `0.95`.
#'
#' @return A function for the `stat_fns` argument of [tbl_custom_summary()].
#' @family custom summaries
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # deaths per patient-year of follow-up; `ttdeath` is in months
#' trial$years <- trial$ttdeath / 12
#' trial |>
#'   tbl_custom_summary(
#'     include = grade,
#'     stat_fns = ~ratio_summary("death", "years"),
#'     statistic = ~"{num}/{denom} = {ratio} ({conf.low}, {conf.high})",
#'     digits = ~c(0, 0, 2, 2, 2)
#'   ) |>
#'   modify_footnote_header(
#'     "Deaths/patient-years = rate (95% CI)",
#'     columns = all_stat_cols()
#'   )
ratio_summary <- function(numerator, denominator, na.rm = TRUE, conf.level = 0.95) {
  function(data, ...) {
    num <- sum(data[[numerator]], na.rm = na.rm)
    denom <- sum(data[[denominator]], na.rm = na.rm)
    ci <- if (num %% 1 == 0) {
      stats::poisson.test(num, denom, conf.level = conf.level)$conf.int
    } else {
      c(NA_real_, NA_real_)
    }
    data.frame(num = num, denom = denom, ratio = num / denom,
               conf.low = ci[1], conf.high = ci[2], stringsAsFactors = FALSE)
  }
}

#' Summarize a proportion
#'
#' Builds a `stat_fns` function for [tbl_custom_summary()] that reports the
#' proportion of observations equal to `value`, with a confidence interval.
#' The returned statistics are `{n}`, `{N}`, `{prop}`, `{conf.low}` and
#' `{conf.high}`.
#'
#' @param variable (`string`)\cr Column name of the summarized variable.
#' @param value The values of `variable` counted as events; several values
#'   may be given.
#' @param weights (`string`)\cr Column name of optional frequency weights;
#'   each row is repeated that many times. Default is `NULL`.
#' @param na.rm (`scalar logical`)\cr Whether missing values of `variable`
#'   are removed. Default is `TRUE`.
#' @param conf.level (`scalar numeric`)\cr Confidence level. Default `0.95`.
#' @param method (`string`)\cr The interval: `"wilson"` (the default),
#'   `"wilson.no.correct"`, `"wald"`, `"wald.no.correct"`, `"exact"`,
#'   `"agresti.coull"` or `"jeffreys"`, computed in base R as in [add_ci()].
#'   `"asymptotic"` is accepted as an alias of `"wald.no.correct"`.
#'
#' @return A function for the `stat_fns` argument of [tbl_custom_summary()].
#' @family custom summaries
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # response rate by grade and treatment
#' trial |>
#'   tbl_custom_summary(
#'     by = trt,
#'     include = grade,
#'     stat_fns = ~proportion_summary("response", value = 1),
#'     statistic = ~"{n}/{N} = {prop}% ({conf.low}, {conf.high})",
#'     digits = ~list(
#'       prop = label_style_percent(),
#'       conf.low = label_style_percent(),
#'       conf.high = label_style_percent()
#'     )
#'   ) |>
#'   modify_footnote_header(
#'     "Responders/N = % (95% CI)",
#'     columns = all_stat_cols()
#'   )
proportion_summary <- function(variable, value, weights = NULL, na.rm = TRUE,
                               conf.level = 0.95,
                               method = c("wilson", "wilson.no.correct", "wald",
                                          "wald.no.correct", "exact", "agresti.coull",
                                          "jeffreys")) {
  if (identical(method, "asymptotic")) {
    method <- "wald.no.correct"
  } else {
    method <- arg_match(
      method,
      c("wilson", "wilson.no.correct", "wald", "wald.no.correct", "exact",
        "agresti.coull", "jeffreys")
    )
  }
  if (!is.numeric(conf.level) || length(conf.level) != 1L || is.na(conf.level) ||
      conf.level <= 0 || conf.level >= 1) {
    abort("The `conf.level` argument must be a number between 0 and 1.")
  }
  check_scalar_logical(na.rm)
  if (missing(variable)) {
    abort("The `variable` argument cannot be missing.")
  }
  check_string(variable)
  check_string(weights, allow_null = TRUE)
  force(value)
  function(data, ...) {
    if (!is.null(weights)) {
      data <- data[rep(seq_len(nrow(data)), times = data[[weights]]), , drop = FALSE]
    }
    if (na.rm) {
      data <- data[!is.na(data[[variable]]), , drop = FALSE]
    }
    x <- data[[variable]] %in% value
    res <- proportion_ci(x, method, conf.level)
    data.frame(n = res$estimate * length(x), N = length(x), prop = res$estimate,
               conf.low = res$conf.low, conf.high = res$conf.high, stringsAsFactors = FALSE)
  }
}

#' @exportS3Method
#' @noRd
lts_add_overall.tbl_custom_summary <- function(x, last = FALSE,
                                               col_label = "**Overall**  \nN = {style_number(N)}",
                                               statistic = NULL, digits = NULL, ...) {
  updated_call_list <- c(x$call_list, list(add_overall = match.call()))
  check_scalar_logical(last)
  check_string(col_label)
  if (missing(col_label)) {
    col_label <- theme_element(
      "add_overall.tbl_summary-arg:col_label",
      paste0("**", translate_string("Overall"), "**  \nN = {style_number(N)}")
    )
  }
  if (is.null(x$inputs$by)) {
    inform(
      "Cannot add an overall column with `add_overall()` when the original table is not ",
      "stratified with `tbl_custom_summary(by)`. Returning table unaltered."
    )
    return(x)
  }
  args <- x$inputs
  if (!is.null(statistic)) args$statistic <- statistic
  if (!is.null(digits)) args$digits <- digits
  # the stored data and include already carry `.overall`, so the rebuild must
  # not add it again
  tbl_overall <- tbl_custom_summary_impl(
    data = args$data, by = NULL, include = args$include, label = args$label,
    stat_fns = args$stat_fns, statistic = args$statistic, digits = args$digits,
    type = args$type, value = args$value, missing = args$missing,
    missing_text = args$missing_text, missing_stat = args$missing_stat,
    overall_row = FALSE, overall_row_last = FALSE,
    overall_row_label = args$overall_row_label,
    env = args$env %||% parent.frame(), call = NULL
  )
  x <- add_overall_merge(x, tbl_overall, last, col_label)
  x$call_list <- updated_call_list
  x
}

#' @exportS3Method
#' @noRd
lts_inline_text.tbl_custom_summary <- function(x,
                                               variable,
                                               column = NULL,
                                               level = NULL,
                                               pattern = NULL,
                                               pvalue_fun = label_style_pvalue(prepend_p = TRUE),
                                               ...) {
  if (missing(variable)) {
    abort("The `variable` argument cannot be missing.")
  }
  if (missing(pvalue_fun)) pvalue_fun <- theme_element("pkgwide-fn:prependpvalue_fun", pvalue_fun)
  x$stats$tbl_summary <- x$stats$tbl_custom_summary
  inline_text_summary_nse(x, substitute(variable), substitute(column), level, pattern,
                          pvalue_fun, env = parent.frame())
}
