#' Summary table of a continuous variable
#'
#' `tbl_continuous()` summarizes a continuous variable within the levels of
#' one or more categorical variables, e.g. the median age by tumor grade. The
#' categorical variables form the rows of the table, one row per level, and
#' the cells hold statistics of the continuous variable. The interface is
#' that of `gtsummary::tbl_continuous()`.
#'
#' @param data (`data.frame`)\cr A data frame.
#' @param variable ([selector][select_helpers])\cr A single column of `data`:
#'   the continuous variable to summarize. It does not appear as a row of the
#'   table; its label opens the footnote, e.g. `"Age: Median (Q1, Q3)"`.
#' @param include ([selector][select_helpers])\cr The categorical variables
#'   that form the rows of the table. Default is `everything()`; the `by`
#'   variable and `variable` are never summarized.
#' @param digits ([formula-list][syntax])\cr How the statistics are rounded:
#'   integers or formatting functions, keyed by the `include` variables. When
#'   not specified, the defaults are guessed from the values of `variable` by
#'   [assign_summary_digits()].
#' @param by ([selector][select_helpers])\cr A single column of `data`. The
#'   statistics are stratified by its levels, one column per level. Rows with
#'   a missing `by` value are dropped with a message. Default is `NULL`.
#' @param statistic ([formula-list][syntax])\cr The statistics shown for each
#'   `include` variable, as a string with statistic names in curly braces.
#'   The statistics describe `variable`, so the continuous statistics of
#'   [tbl_summary()] are available: `{median}`, `{mean}`, `{sd}`, `{var}`,
#'   `{min}`, `{max}`, `{sum}`, `{p##}` percentiles, the missing-data
#'   statistics, and the name of any function of one argument. Default is
#'   `everything() ~ "{median} ({p25}, {p75})"`.
#' @param label ([formula-list][syntax])\cr Variable labels. Labels of the
#'   `include` variables title their row groups; the label of `variable`
#'   changes the footnote. The default for each variable is its `label`
#'   attribute, or the column name when there is none.
#' @param value ([formula-list][syntax])\cr The level of an `include` variable
#'   to show on a single row, e.g. `value = list(grade = "III")`. Default is
#'   `NULL`, which shows every level.
#'
#' @return A table of class `c("tbl_continuous", "ltsummary")`.
#' @family table builders
#' @seealso [add_p_continuous] for the p-values of a `tbl_continuous` table,
#'   and [add_overall()] and [inline_text()], which also work on them.
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # median age by tumor grade
#' trial |>
#'   tbl_continuous(variable = age, include = grade)
#'
#' # Example 2 ----------------------------------
#' # stratified by treatment, with a custom statistic
#' trial |>
#'   tbl_continuous(
#'     variable = age,
#'     by = trt,
#'     include = c(grade, stage),
#'     statistic = ~"{mean} ({sd})",
#'     digits = ~1
#'   )
#'
#' # Example 3 ----------------------------------
#' # a single row per variable with `value`
#' trial |>
#'   tbl_continuous(
#'     variable = age,
#'     by = trt,
#'     include = c(grade, response),
#'     value = list(grade = "III"),
#'     label = list(grade = "Grade III")
#'   )
tbl_continuous <- function(data,
                           variable,
                           include = everything(),
                           digits = NULL,
                           by = NULL,
                           statistic = everything() ~ "{median} ({p25}, {p75})",
                           label = NULL,
                           value = NULL) {
  check_data_frame(data)
  env <- parent.frame()
  variable <- if (missing(variable)) {
    character()
  } else {
    eval_select(substitute(variable), names(data), env = env, data = data, arg = "variable")
  }
  by <- eval_select(substitute(by), names(data), env = env, data = data, arg = "by")
  include <- eval_select(substitute(include), names(data), env = env, data = data, arg = "include")

  tbl_continuous_impl(
    data = data, variable = variable, include = include, digits = digits, by = by,
    statistic = statistic, label = label, value = value, env = env, call = match.call()
  )
}

# Standard-evaluation core shared with add_overall(): `variable`, `by` and
# `include` are character vectors, everything else is as passed by the user.
tbl_continuous_impl <- function(data, variable, include, digits, by, statistic, label,
                                value, env, call) {
  data <- as.data.frame(data, stringsAsFactors = FALSE)
  if (!nrow(data) || !ncol(data)) {
    abort("The `data` argument must have at least one row and one column.")
  }
  if (length(variable) != 1L) {
    abort("The `variable` argument must be length 1.")
  }
  if (length(by) > 1L) {
    abort(
      "The `by` argument must be length 1 or empty. ",
      "Use `tbl_strata()` for more than one `by` variable."
    )
  }
  by <- if (length(by)) by else NULL
  data <- drop_missing_by_obs(data, by)
  include <- setdiff(include, c(by, variable))
  if (!length(include)) {
    abort("The `include` argument must select at least one variable.")
  }
  check_variable_classes(data, c(include, by, variable))

  # every include variable is categorical unless `value` makes it dichotomous;
  # gtsummary 2.5.1 never auto-dichotomizes here (observed: `response` shows
  # level rows 0 and 1) and never summarizes an include variable as continuous
  value <- resolve_formula_list(value, include, env, "value", data = data)
  type <- rep_named(include, list("categorical"))
  for (v in names(value)) {
    if (!is.null(value[[v]])) type[[v]] <- "dichotomous"
  }
  meta <- data.frame(name = include, var_type = unlist(type), stringsAsFactors = FALSE)
  value <- assign_default_values(data, include, value, type)

  statistic <- resolve_formula_list(statistic, include, env, "statistic", meta = meta, data = data)
  statistic <- fill_formula_defaults(statistic, include, "{median} ({p25}, {p75})")
  for (v in include) {
    if (!(is.character(statistic[[v]]) && length(statistic[[v]]) == 1L && !is.na(statistic[[v]]))) {
      abort("The value passed in the `statistic` argument for variable \"", v, "\" must be a string.")
    }
    # the statistics describe the continuous `variable`, so continuous rules apply
    check_statistic_available(statistic[[v]], "continuous", v, env)
  }

  # `label` covers the include variables and the continuous variable itself
  label_meta <- rbind(
    meta, data.frame(name = variable, var_type = "continuous", stringsAsFactors = FALSE)
  )
  label <- resolve_formula_list(label, c(include, variable), env, "label", meta = label_meta, data = data)
  check_formula_list_values(label, "label", function(v) is.character(v) && length(v) == 1L && !is.na(v), "a string")
  label <- fill_formula_defaults(label, c(include, variable), function(v) attr(data[[v]], "label") %||% v)

  digits <- resolve_formula_list(digits, include, env, "digits", meta = meta, data = data)
  # the digits describe the continuous variable: the defaults are guessed from
  # its values, not the include variable's (observed in gtsummary 2.5.1:
  # variable = marker gives 2 decimals whatever the include variable)
  data_digits <- data
  for (v in include) data_digits[[v]] <- data[[variable]]
  digits <- assign_summary_digits(data_digits, statistic, rep_named(include, list("continuous")), digits)

  res <- compute_continuous_stats(data, by, variable, include, type, value, statistic, digits, env)
  report_stat_conditions(res$stats, "tbl_continuous()")
  table_body <- build_summary_body(
    include, type, label[include], statistic, missing = rep_named(include, list("no")),
    missing_text = "Unknown", missing_stat = "{N_miss}", res$stats, res$df_by
  )

  x <- new_ltsummary(
    table_body,
    stats = list(tbl_continuous = res$stats),
    df_by = res$df_by,
    inputs = list(
      data = data, variable = variable, include = include, digits = digits, by = by,
      statistic = statistic, label = label, value = value, type = type, env = env
    ),
    call_list = list(tbl_continuous = call),
    class = "tbl_continuous"
  )
  add_summary_styling(x, statistic, type, res$df_by, by, footnote_prefix = label[[variable]])
}

# Long-format statistics for tbl_continuous(): the continuous variable is
# summarized within each level of each include variable, by group. Same shape
# as compute_summary_stats(), so build_summary_body(), inline_text() and
# report_stat_conditions() work unchanged. The missing-data statistics count
# the continuous variable within the cell (observed in gtsummary 2.5.1:
# {N_obs} for grade I is the number of grade-I rows, {N_miss} the missing
# ages among them). Rows with a missing include value contribute to no cell,
# and unused factor levels keep a row of "NA" cells, both as observed.
compute_continuous_stats <- function(data, by, variable, include, type, value, statistic,
                                     digits, env) {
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

  for (v in include) {
    fct_all <- as_factor_full(data[[v]])
    fmt <- digits[[v]]
    stat_names <- unique(unlist(extract_braces(statistic[[v]])))
    keep <- if (type[[v]] == "dichotomous") as.character(value[[v]]) else levels(fct_all)
    for (g in gb$groups) {
      fct <- fct_all[g$idx]
      x_group <- data[[variable]][g$idx]
      for (lvl in keep) {
        x_cell <- x_group[!is.na(fct) & fct == lvl]
        n_obs <- length(x_cell)
        n_miss <- sum(is.na(x_cell))
        miss_stats <- list(N_obs = n_obs, N_miss = n_miss, N_nonmiss = n_obs - n_miss,
                           p_miss = n_miss / n_obs, p_nonmiss = (n_obs - n_miss) / n_obs)
        for (nm in names(miss_stats)) {
          add(v, lvl, g$level, g$column, "missing", nm, miss_stats[[nm]], fmt[[nm]])
        }
        x_obs <- x_cell[!is.na(x_cell)]
        for (nm in setdiff(stat_names, missing_stat_names)) {
          fn <- continuous_stat_fun(nm, env)
          res <- capture_stat(fn(x_obs))
          add(v, lvl, g$level, g$column, "summary", nm, res$value, fmt[[nm]], res$warning, res$error)
        }
      }
    }
  }
  list(stats = bind_stat_rows(rows), df_by = gb$df_by)
}

#' @exportS3Method
#' @noRd
lts_add_overall.tbl_continuous <- function(x, last = FALSE,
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
      "stratified with `tbl_continuous(by)`. Returning table unaltered."
    )
    return(x)
  }
  args <- x$inputs
  if (!is.null(statistic)) args$statistic <- statistic
  if (!is.null(digits)) args$digits <- digits
  tbl_overall <- tbl_continuous_impl(
    data = args$data, variable = args$variable, include = args$include, digits = args$digits,
    by = NULL, statistic = args$statistic, label = args$label, value = args$value,
    env = args$env %||% parent.frame(), call = NULL
  )
  x <- add_overall_merge(x, tbl_overall, last, col_label)
  x$call_list <- updated_call_list
  x
}

#' Add p-value to a continuous summary table
#'
#' Calculates and adds p-values to a table created with [tbl_continuous()],
#' comparing the continuous variable across the levels of each `include`
#' variable. Called as `add_p()` on a `tbl_continuous` object:
#' `add_p(x, test = NULL, pvalue_fun = label_style_pvalue(digits = 1), include = everything(), test.args = NULL, group = NULL, ...)`.
#'
#' The default test is `"anova_2way"` when the table has a `by` variable.
#' Without one, the defaults are those of `tbl_summary() |> add_p()` with the
#' roles swapped, the include variable playing `by`: `"wilcox.test"` when the
#' include variable takes two values and `"kruskal.test"` otherwise (a missing
#' value counts as one of the values, as in gtsummary). There is no default
#' when `group` is specified. See [?tests][tests] for the available tests;
#' the swapped tests cannot be used when the table has a `by` variable.
#'
#' @section Arguments:
#' * `x` (`tbl_continuous`)\cr A table created with [tbl_continuous()].
#' * `test` ([formula-list][syntax])\cr The test for each include
#'   variable, e.g. `list(grade = "anova_2way")`.
#' * `pvalue_fun` (`function`)\cr Function that rounds and formats the
#'   p-values. Default is `label_style_pvalue(digits = 1)`.
#' * `include` ([selector][select_helpers])\cr Variables to compute a
#'   p-value for. Default is `everything()`.
#' * `test.args` ([formula-list][syntax])\cr Additional arguments passed
#'   to the tests, as a named list per variable.
#' * `group` ([selector][select_helpers])\cr Column identifying the pairs
#'   or groups of correlated observations, for a custom test function. There is
#'   no default test with `group`: gtsummary's `"lme4"` and `"ancova_lme4"`
#'   need the lme4 package and are not available in ltsummary.
#' * `...` Not used.
#'
#' @return A `tbl_continuous` table with a `p.value` column.
#' @family add statistics
#' @seealso [add_p()], [tests]
#' @name add_p_continuous
#' @examples
#' # Example 1 ----------------------------------
#' # two-way ANOVA: age by grade, adjusted for treatment
#' trial |>
#'   tbl_continuous(variable = age, by = trt, include = grade) |>
#'   add_p()
#'
#' # Example 2 ----------------------------------
#' # without `by`: Kruskal-Wallis test of age across grades
#' trial |>
#'   tbl_continuous(variable = age, include = grade) |>
#'   add_p()
NULL

#' @exportS3Method
#' @noRd
lts_add_p.tbl_continuous <- function(x,
                                     test = NULL,
                                     pvalue_fun = label_style_pvalue(digits = 1),
                                     include = everything(),
                                     test.args = NULL,
                                     group = NULL,
                                     ...) {
  updated_call_list <- c(x$call_list, list(add_p = match.call()))
  env <- parent.frame()
  if (missing(pvalue_fun)) pvalue_fun <- theme_element("pkgwide-fn:pvalue_fun", pvalue_fun)
  check_function(pvalue_fun)
  data <- x$inputs$data
  include <- eval_select(substitute(include), x$inputs$include, env = env, meta = table_meta(x), arg = "include")
  group <- select_group(substitute(group), data, env)
  x <- add_p_continuous_impl(x, include = include, test = test, test.args = test.args,
                             group = group, pvalue_fun = pvalue_fun, env = env)
  x$call_list <- updated_call_list
  x
}

add_p_continuous_impl <- function(x, include, test, test.args, group, pvalue_fun, env) {
  data <- x$inputs$data
  by <- x$inputs$by
  meta <- table_meta(x)
  test <- resolve_formula_list(test, include, env = env, arg = "test", meta = meta, data = data)

  tests <- lapply(include, function(variable) {
    value <- test[[variable]] %||% default_continuous_test(data, variable, by, group)
    if (is.null(value)) {
      abort(
        "There is no default test for variable \"", variable, "\". Set a value in the `test` ",
        "argument or exclude it with `include = -", variable, "`."
      )
    }
    resolve_continuous_test(value, variable, env)
  })
  names(tests) <- include
  test_names <- vapply(tests, function(f) attr(f, "test_name") %||% NA_character_, character(1))

  x <- modify_table_body(x, function(body) {
    body$test_name <- test_names[body$variable]
    relocate_column(body, "test_name", after = "variable")
  })

  # resolved after the test names are known so `all_tests()` can select by test
  test.args <- resolve_formula_list(test.args, include, env = env, arg = "test.args",
                                    meta = table_meta(x), data = data)
  check_formula_list_values(
    test.args, "test.args",
    function(v) is.list(v) && !is.null(names(v)) && all(nzchar(names(v))),
    "a named list"
  )

  results <- lapply(include, function(variable) {
    run_test(
      tests[[variable]], data = data, variable = variable, by = by, group = group,
      type = x$inputs$type[[variable]], value = x$inputs$value[[variable]],
      test.args = test.args[[variable]], conf.level = 0.95, tbl = x,
      continuous_variable = x$inputs$variable
    )
  })
  names(results) <- include
  add_test_results(x, results, pvalue_fun, "add_p")
}

# The default test of `tbl_continuous() |> add_p()`, observed from gtsummary
# 2.5.1 (assign_tests.tbl_continuous): "anova_2way" with a `by` variable, and
# otherwise the tbl_summary continuous defaults with the roles swapped, where
# gtsummary counts a missing value as a level (`length(unique())`, not
# `na.omit()`): tbl_continuous(trial, variable = age, include = response) |>
# add_p() runs kruskal.test, matching kruskal.test(trial$age,
# as.factor(trial$response)) = 0.09062187, not wilcox.test's 0.09090819.
default_continuous_test <- function(data, variable, by, group) {
  if (!is.null(group)) {
    return(NULL) # the lme4 defaults are not mirrored (decisions/0012)
  }
  if (!is.null(by)) {
    return("anova_2way")
  }
  if (length(unique(data[[variable]])) == 2L) "wilcox.test" else "kruskal.test"
}

# Tests of tbl_continuous() |> add_p(): "anova_2way" plus tbl_summary's
# continuous tests with the roles swapped, the include variable playing `by`.
# The swapped tests cannot run when the table has a `by` variable; like
# gtsummary, the error is captured and the p-value left missing. gtsummary
# drops the confidence limits of the swapped tests but keeps the estimate
# (observed hidden columns), so the wrappers do the same. Not mirrored:
# "aov" (absent from the tbl_summary registry too), "lme4" and "ancova_lme4"
# (decisions/0012).
continuous_test_registry <- function() {
  swapped <- function(fun, test_name) {
    function(data, variable, by = NULL, continuous_variable, test.args = list(),
             conf.level = 0.95, ...) {
      if (!is.null(by)) {
        abort("The \"", test_name, "\" test cannot be used when the `by` argument is specified.")
      }
      res <- fun(data = data, variable = continuous_variable, by = variable,
                 test.args = test.args, conf.level = conf.level)
      res[setdiff(names(res), c("conf.low", "conf.high"))]
    }
  }
  list(
    anova_2way = list(fun = test_anova_2way, base = NULL),
    t.test = list(fun = swapped(test_t_test, "t.test"), base = stats::t.test),
    oneway.test = list(fun = swapped(test_oneway_test, "oneway.test"), base = stats::oneway.test),
    kruskal.test = list(fun = swapped(test_kruskal_test, "kruskal.test"), base = stats::kruskal.test),
    wilcox.test = list(fun = swapped(test_wilcox_test, "wilcox.test"), base = stats::wilcox.test),
    ancova = list(fun = swapped(test_ancova, "ancova"), base = NULL)
  )
}

# Resolve a `test` value for a tbl_continuous table, as resolve_test() does
# for tbl_summary tables.
resolve_continuous_test <- function(test, variable, env) {
  registry <- continuous_test_registry()
  if (is.character(test) && length(test) == 1L) {
    if (test %in% names(registry)) {
      return(structure(registry[[test]]$fun, test_name = test))
    }
    fn <- tryCatch(eval(parse(text = test, keep.source = FALSE)[[1]], envir = env), error = function(e) NULL)
    if (!is.function(fn)) {
      abort(
        "Could not process the `test` argument for variable \"", variable, "\": \"", test,
        "\" is neither a built-in test nor the name of a function. See `?tests` for the ",
        "built-in tests."
      )
    }
    return(structure(fn, test_name = NA_character_))
  }
  if (is.function(test)) {
    for (nm in names(registry)) {
      base <- registry[[nm]]$base
      if (!is.null(base) && identical(test, base)) {
        return(structure(registry[[nm]]$fun, test_name = nm))
      }
    }
    return(structure(test, test_name = NA_character_))
  }
  abort(
    "The value passed in the `test` argument for variable \"", variable,
    "\" must be a string or a function."
  )
}

# The omnibus F-test of lm(continuous_variable ~ variable + by), both
# predictors as factors and the include variable first. Reproduces gtsummary
# 2.5.1 exactly (observed: age ~ grade + trt on gtsummary::trial gives
# F = 0.220466685423754, p = 0.882103304124686).
test_anova_2way <- function(data, variable, by = NULL, continuous_variable, ...) {
  d <- data[c(continuous_variable, variable, by)]
  d[[variable]] <- factor(d[[variable]])
  if (!is.null(by)) d[[by]] <- factor(d[[by]])
  formula <- stats::reformulate(backtick(c(variable, by)), response = backtick(continuous_variable))
  fit <- stats::lm(formula, data = d)
  f <- summary(fit)$fstatistic
  data.frame(
    statistic = unname(f[1]),
    p.value = unname(stats::pf(f[1], f[2], f[3], lower.tail = FALSE)),
    method = "Two-way ANOVA",
    stringsAsFactors = FALSE
  )
}

#' @exportS3Method
#' @noRd
lts_inline_text.tbl_continuous <- function(x,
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
  # inline_text_from_stats() reads x$stats$tbl_summary; alias the continuous
  # stats the way the tbl_survfit method does
  x$stats$tbl_summary <- x$stats$tbl_continuous
  inline_text_summary_nse(x, substitute(variable), substitute(column), level, pattern,
                          pvalue_fun, env = parent.frame())
}
