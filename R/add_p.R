#' Add p-values
#'
#' Adds a column of p-values to a table created by [tbl_summary()], comparing
#' each variable across the levels of the `by` variable.
#'
#' @param x (`tbl_summary`)\cr A table created with [tbl_summary()] with a
#'   `by` variable.
#' @param test ([formula-list][syntax])\cr The statistical test for each
#'   variable, e.g. `list(all_continuous() ~ "t.test", all_categorical() ~ "fisher.test")`.
#'   See the section below for the defaults and [?tests][tests] for the
#'   available tests and how to write your own.
#' @param pvalue_fun (`function`)\cr Function that rounds and formats the
#'   p-values. Default is `label_style_pvalue()`. The function takes a numeric
#'   vector and returns a character vector, e.g.
#'   `pvalue_fun = label_style_pvalue(digits = 2)`.
#' @param group ([selector][select_helpers])\cr Column identifying the pairs or
#'   groups of correlated observations, used by the paired tests. Default is
#'   `NULL`. See [tests] for the methods that use it.
#' @param include ([selector][select_helpers])\cr Variables to compute a
#'   p-value for. Default is `everything()`.
#' @param test.args ([formula-list][syntax])\cr Additional arguments passed to
#'   the tests, as a named list per variable. To assume equal variances in
#'   every t-test, use `test.args = all_tests("t.test") ~ list(var.equal = TRUE)`.
#' @param adj.vars ([selector][select_helpers])\cr Variables to adjust for
#'   in an ANCOVA: with `adj.vars`, the default test for a continuous
#'   variable when `by` has two levels is `"ancova"`,
#'   `lm(variable ~ by + adj.vars)`. Default is `NULL`.
#' @param ... Not used.
#'
#' @section test argument:
#' See [?tests][tests] for the available tests, pseudo-code showing exactly
#' how each p-value is computed, and the interface for custom test functions.
#'
#' The default test depends on the summary type of the variable and on the
#' number of levels of the `by` variable:
#' - `"wilcox.test"` for continuous variables when `by` has two levels.
#' - `"kruskal.test"` for continuous variables when `by` has more than two
#'   levels.
#' - `"chisq.test.no.correct"` for categorical and dichotomous variables when
#'   every expected cell count is 5 or more, and `"fisher.test"` when any
#'   expected cell count is below 5.
#' - `"ancova"` for continuous variables when `adj.vars` is given and `by`
#'   has two levels.
#'
#' There is no default for paired data, nor for categorical variables with
#' `adj.vars`. When `group` is specified, name the test for every variable,
#' e.g. `test = everything() ~ "paired.t.test"`.
#'
#' The test used for each variable is recorded in the `test_name` column of
#' `x$table_body`, and the method names appear in the footnote of the
#' p-value column.
#'
#' @return A table of class `c("tbl_summary", "ltsummary")` with a `p.value`
#'   column. The full test results (`statistic`, `parameter`, `estimate`,
#'   `conf.low`, `conf.high`) are stored as hidden columns.
#' @family add statistics
#' @seealso [tests] for the test registry and custom tests, [bold_p()] to
#'   highlight small p-values, and [all_tests()] to select variables by test.
#' @seealso [add_p_cross] for the arguments of `add_p()` on a cross table.
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # the default tests: Wilcoxon rank sum for age, chi-squared or Fisher for grade
#' trial |>
#'   tbl_summary(by = trt, include = c(age, grade)) |>
#'   add_p()
#'
#' # Example 2 ----------------------------------
#' # choose the tests and pass arguments to them
#' trial |>
#'   tbl_summary(by = trt, include = c(age, marker), missing = "no") |>
#'   add_p(
#'     # perform t-test for all variables
#'     test = everything() ~ "t.test",
#'     # assume equal variance in the t-test
#'     test.args = all_tests("t.test") ~ list(var.equal = TRUE),
#'     pvalue_fun = label_style_pvalue(digits = 2)
#'   )
#'
#' # Example 3 ----------------------------------
#' # more than two groups: Kruskal-Wallis and chi-squared by default
#' trial |>
#'   tbl_summary(by = grade, include = c(age, response), missing = "no") |>
#'   add_p()
#'
#' # Example 4 ----------------------------------
#' # a custom test: a function returning a list with a p-value and a method
#' welch_anova <- function(data, variable, by, ...) {
#'   res <- oneway.test(data[[variable]] ~ as.factor(data[[by]]))
#'   list(p.value = res$p.value, method = "Welch's ANOVA")
#' }
#' trial |>
#'   tbl_summary(by = grade, include = c(age, marker), missing = "no") |>
#'   add_p(test = all_continuous() ~ welch_anova)
add_p <- function(x,
                  test = NULL,
                  pvalue_fun = label_style_pvalue(digits = 1),
                  group = NULL,
                  include = everything(),
                  test.args = NULL,
                  adj.vars = NULL,
                  ...) {
  check_ltsummary(x)
  UseMethod("lts_add_p")
}

# Dispatch goes through generics with package-specific names so that methods
# for the shared "tbl_summary" class never collide with gtsummary's when both
# packages are attached (decisions/0002).
#' @exportS3Method
#' @noRd
lts_add_p.tbl_summary <- function(x,
                                  test = NULL,
                                  pvalue_fun = label_style_pvalue(digits = 1),
                                  group = NULL,
                                  include = everything(),
                                  test.args = NULL,
                                  adj.vars = NULL,
                                  ...) {
  updated_call_list <- c(x$call_list, list(add_p = match.call()))
  env <- parent.frame()
  if (is.null(x$inputs$by)) {
    abort("Cannot run `add_p()` when the `tbl_summary(by)` argument was not included.")
  }
  if (is.null(test)) test <- theme_element("add_p.tbl_summary-arg:test")
  if (missing(pvalue_fun)) pvalue_fun <- theme_element("pkgwide-fn:pvalue_fun", pvalue_fun)
  check_function(pvalue_fun)
  data <- x$inputs$data
  include <- eval_select(substitute(include), x$inputs$include, env = env, meta = table_meta(x), arg = "include")
  group <- select_group(substitute(group), data, env)
  adj.vars <- select_adj_vars(substitute(adj.vars), data, env)

  x <- add_p_impl(x, include = include, test = test, test.args = test.args, group = group,
                  adj.vars = adj.vars, pvalue_fun = pvalue_fun, env = env)
  x$call_list <- updated_call_list
  x
}

select_group <- function(expr, data, env) {
  group <- eval_select(expr, names(data), env = env, data = data, arg = "group")
  if (length(group) > 1L) {
    abort("The `group` argument must select a single column.")
  }
  if (length(group)) group else NULL
}

select_adj_vars <- function(expr, data, env) {
  adj.vars <- eval_select(expr, names(data), env = env, data = data, arg = "adj.vars")
  if (length(adj.vars)) adj.vars else NULL
}

# Standard-evaluation core shared with add_difference() and the tbl_cross
# method: `include`, `group` and `adj.vars` are resolved column names,
# `test`, `test.args` and `estimate_fun` are as the user passed them.
add_p_impl <- function(x, include, test, test.args, group, adj.vars = NULL, pvalue_fun, env,
                       conf.level = 0.95, estimate_fun = NULL, calling_fun = "add_p") {
  data <- x$inputs$data
  by <- x$inputs$by
  meta <- table_meta(x)
  test <- resolve_formula_list(test, include, env = env, arg = "test", meta = meta, data = data)

  tests <- lapply(include, function(variable) {
    value <- test[[variable]] %||%
      default_test(data, variable, by, group, x$inputs$type[[variable]], adj.vars, calling_fun)
    if (is.null(value)) {
      abort(
        "There is no default test for variable \"", variable, "\". Set a value in the `test` ",
        "argument or exclude it with `include = -", variable, "`."
      )
    }
    resolve_test(value, variable, env, calling_fun)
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

  # estimate_fun may select by test, so it is resolved after the test names
  if (!is.null(estimate_fun)) {
    estimate_fun <- resolve_formula_list(estimate_fun, include, env = env, arg = "estimate_fun",
                                         meta = table_meta(x), data = data)
    check_formula_list_values(estimate_fun, "estimate_fun", is.function, "a function")
  }

  results <- lapply(include, function(variable) {
    run_test(
      tests[[variable]], data = data, variable = variable, by = by, group = group,
      type = x$inputs$type[[variable]], value = x$inputs$value[[variable]],
      test.args = test.args[[variable]], conf.level = conf.level, tbl = x, adj.vars = adj.vars
    )
  })
  names(results) <- include
  add_test_results(x, results, pvalue_fun, calling_fun, conf.level = conf.level, adj.vars = adj.vars,
                   estimate_fun = estimate_fun)
}

test_result_columns <- c("estimate", "std.error", "parameter", "statistic", "conf.low", "conf.high", "p.value")

# Join test results to the label rows, style the new columns, and record
# the raw results in x$stats. For add_difference(), the estimate and the
# merged interval are shown and formatted per variable with `estimate_fun`.
add_test_results <- function(x, results, pvalue_fun, calling_fun, conf.level = 0.95, adj.vars = NULL,
                             estimate_fun = NULL) {
  include <- names(results)
  df_results <- lapply(include, function(variable) {
    res <- results[[variable]]$result
    out <- data.frame(variable = variable, stringsAsFactors = FALSE)
    for (col in test_result_columns) {
      out[[col]] <- if (!is.null(res[[col]])) as.numeric(res[[col]]) else NA_real_
    }
    out
  })
  df_results <- do.call(rbind, df_results)
  # a column is added when any method returned the statistic, even as NA
  returned <- unique(unlist(lapply(results, function(r) names(r$result))))
  present <- intersect(test_result_columns, returned)
  new_columns <- setdiff(present, names(x$table_body))
  if (!length(new_columns)) {
    abort(
      "Columns ", paste0("\"", present, "\"", collapse = ", "), " are already present in the ",
      "table (some may be hidden), and no new columns were added. Remove them with ",
      "`modify_table_body()` before calling `", calling_fun, "()` again."
    )
  }

  methods <- translate_string(unlist(lapply(results, function(r) r$result$method)))
  footnote <- if (length(methods)) paste(unique(methods), collapse = "; ")

  x <- modify_table_body(x, function(body) {
    idx <- match(body$variable, df_results$variable)
    for (col in new_columns) {
      body[[col]] <- ifelse(body$row_type == "label", df_results[[col]][idx], NA_real_)
    }
    body
  })

  if ("p.value" %in% new_columns) {
    x <- .modify_table_styling(
      x, "p.value", label = paste0("**", translate_string("p-value"), "**"), hide = FALSE,
      fmt_fun = pvalue_fun, footnote = footnote
    )
  }
  if ("estimate" %in% new_columns) {
    x <- .modify_table_styling(
      x, "estimate", hide = calling_fun == "add_p",
      label = paste0("**", translate_string(if (is.null(adj.vars)) "Difference" else "Adjusted Difference"), "**"),
      footnote = footnote
    )
  }
  if ("std.error" %in% new_columns) {
    x <- .modify_table_styling(
      x, "std.error", hide = TRUE, label = paste0("**", translate_string("SE"), "**"),
      fmt_fun = label_style_sigfig(digits = 3), footnote = footnote,
      footnote_abbrev = translate_string("SE = Standard Error")
    )
  }
  for (col in intersect(c("parameter", "statistic"), new_columns)) {
    x <- .modify_table_styling(
      x, col, hide = TRUE, label = paste0("**", translate_string(if (col == "parameter") "Parameter" else "Statistic"), "**"),
      fmt_fun = label_style_sigfig(digits = 3), footnote = footnote
    )
  }
  if ("conf.low" %in% new_columns) {
    x <- .modify_table_styling(
      x, "conf.low", hide = calling_fun == "add_p",
      label = paste0("**", conf.level * 100, "% ", translate_string("CI"), "**"),
      footnote = footnote, footnote_abbrev = translate_string("CI = Confidence Interval")
    )
  }
  if (calling_fun == "add_difference" && all(c("conf.low", "conf.high") %in% new_columns)) {
    x <- .modify_table_styling(
      x, "conf.low", rows = rows_predicate(quote(!is.na(conf.low))),
      cols_merge_pattern = paste0("{conf.low}", theme_element("pkgwide-str:ci.sep", ", "), "{conf.high}")
    )
  }
  estimate_columns <- intersect(c("estimate", "conf.low", "conf.high"), new_columns)
  for (variable in names(estimate_fun)) {
    x <- .modify_table_styling(
      x, estimate_columns, rows = rows_predicate(bquote(variable %in% .(variable))),
      fmt_fun = estimate_fun[[variable]]
    )
  }
  x <- fill_header_stats(x)

  rows <- list()
  for (variable in include) {
    res <- results[[variable]]
    for (col in c(test_result_columns, "method")) {
      if (is.null(res$result[[col]])) next
      rows[[length(rows) + 1L]] <- list(
        variable = variable, variable_level = NA_character_, group_level = NA_character_,
        column = if (col %in% new_columns) col else NA_character_, context = "test",
        stat_name = col, stat = res$result[[col]],
        stat_fmt = if (col == "p.value") pvalue_fun(res$result[[col]]) else as.character(res$result[[col]]),
        warning = res$warning, error = res$error
      )
    }
    if (!is.null(res$error) && !is.na(res$error) && !length(res$result$p.value)) {
      rows[[length(rows) + 1L]] <- list(
        variable = variable, variable_level = NA_character_, group_level = NA_character_,
        column = "p.value", context = "test", stat_name = "p.value", stat = NA_real_,
        stat_fmt = NA_character_, warning = res$warning, error = res$error
      )
    }
  }
  stats <- bind_stat_rows(rows)
  x$stats[[calling_fun]] <- stats
  report_stat_conditions(stats[!duplicated(stats$variable), , drop = FALSE], paste0(calling_fun, "()"), by_variable = TRUE)
  x
}
