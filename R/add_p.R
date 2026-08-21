#' Add p-values
#'
#' Adds a column of p-values comparing the `by` groups. By default
#' continuous variables are compared with the Wilcoxon rank sum test (two
#' groups) or the Kruskal-Wallis test (more groups), and categorical variables
#' with Pearson's chi-squared test, or Fisher's exact test when any expected
#' cell count is below 5. See [tests] for the built-in tests and how to
#' supply your own.
#'
#' @param x (`tbl_summary`)\cr A table created with [tbl_summary()] with a
#'   `by` variable.
#' @param test ([formula-list][syntax])\cr Tests by variable, e.g.
#'   `list(all_continuous() ~ "t.test", all_categorical() ~ "fisher.test")`.
#'   See [tests].
#' @param pvalue_fun (`function`)\cr Function that formats the p-values.
#' @param group ([selector][selectors])\cr Column identifying paired
#'   observations, required by the paired tests.
#' @param include ([selector][selectors])\cr Variables to compute a p-value
#'   for.
#' @param test.args ([formula-list][syntax])\cr Named lists of extra
#'   arguments passed to the test functions, e.g.
#'   `list(all_tests("fisher.test") ~ list(simulate.p.value = TRUE))`.
#' @param adj.vars Not supported; adjusted comparisons are not available in
#'   ltsummary.
#' @param ... Not used.
#'
#' @return An ltsummary object with a `p.value` column.
#' @family add statistics
#' @export
#' @examples
#' tbl_summary(trial, by = trt, include = c(age, grade, response)) |>
#'   add_p()
#'
#' tbl_summary(trial, by = trt, include = c(age, grade)) |>
#'   add_p(
#'     test = list(all_continuous() ~ "t.test", all_categorical() ~ "fisher.test"),
#'     pvalue_fun = label_style_pvalue(digits = 2)
#'   )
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
  if (!is.null(adj.vars)) {
    abort("The `adj.vars` argument is not supported in ltsummary.")
  }
  check_function(pvalue_fun)
  data <- x$inputs$data
  by <- x$inputs$by
  variables <- x$inputs$include
  meta <- table_meta(x)
  include <- eval_select(substitute(include), variables, env = env, meta = meta, arg = "include")
  group <- eval_select(substitute(group), names(data), env = env, data = data, arg = "group")
  if (length(group) > 1L) {
    abort("The `group` argument must select a single column.")
  }
  group <- if (length(group)) group else NULL

  test <- resolve_formula_list(test, include, env = env, arg = "test", meta = meta, data = data)

  tests <- lapply(include, function(variable) {
    value <- test[[variable]] %||% default_test(data, variable, by, group, x$inputs$type[[variable]])
    if (is.null(value)) {
      abort(
        "There is no default test for variable \"", variable, "\". Set a value in the `test` ",
        "argument or exclude it with `include = -", variable, "`."
      )
    }
    resolve_test(value, variable, env)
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
      test.args = test.args[[variable]], conf.level = 0.95, tbl = x
    )
  })
  names(results) <- include
  x <- add_test_results(x, results, pvalue_fun, "add_p")
  x$call_list <- updated_call_list
  x
}

test_result_columns <- c("estimate", "std.error", "parameter", "statistic", "conf.low", "conf.high", "p.value")

# Join test results to the label rows, style the new columns, and record
# the raw results in x$stats.
add_test_results <- function(x, results, pvalue_fun, calling_fun, conf.level = 0.95) {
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
  present <- test_result_columns[vapply(test_result_columns, function(col) any(!is.na(df_results[[col]])), logical(1))]
  present <- union(present, "p.value")
  new_columns <- setdiff(present, names(x$table_body))
  if (!length(new_columns)) {
    abort(
      "Columns ", paste0("\"", present, "\"", collapse = ", "), " are already present in the ",
      "table (some may be hidden), and no new columns were added. Remove them with ",
      "`modify_table_body()` before calling `", calling_fun, "()` again."
    )
  }

  methods <- unlist(lapply(results, function(r) r$result$method))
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
      label = paste0("**", translate_string("Difference"), "**"), footnote = footnote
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
