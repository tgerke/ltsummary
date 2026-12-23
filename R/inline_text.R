#' Report statistics from tables inline
#'
#' Extracts and returns statistics from a [tbl_summary()], [tbl_continuous()],
#' [tbl_cross()], [tbl_survfit()], [tbl_rift()], [tbl_regression()] or
#' [tbl_uvregression()] table for inline reporting in a Quarto or R Markdown
#' document, so the sentence "The median age was
#' `` `r inline_text(tbl, variable = age, column = "Drug A")` `` years"
#' updates with the data. See the
#' [inline_text() tutorial](https://tgerke.github.io/ltsummary/articles/inline_text.html)
#' for detailed examples.
#'
#' @param x (`ltsummary`)\cr A table created with [tbl_summary()],
#'   [tbl_continuous()], [tbl_cross()], [tbl_survfit()], [tbl_rift()],
#'   [tbl_regression()] or [tbl_uvregression()]. Combined tables ([tbl_stack()], [tbl_merge()],
#'   [tbl_strata()], [tbl_strata_nested_stack()]) and tables built with
#'   [as_ltsummary()] are also accepted: the cell is addressed by `variable`,
#'   `level` and a `column` of `x$table_body` (e.g. `stat_1_2` in a merged
#'   table), or `pattern` is glued over the columns of the row. Those tables
#'   return the cell as the table formatted it, so `pvalue_fun` and
#'   `estimate_fun` do not apply to them.
#' @param variable ([selector][select_helpers])\cr A single variable of the
#'   table.
#' @param column ([selector][select_helpers])\cr For `tbl_summary` tables,
#'   the column of `x$table_body` to return, e.g. `stat_1` or `p.value`. The
#'   level of the `by` variable can be passed instead of the column name, e.g.
#'   `"Drug A"`. Defaults to the overall column `stat_0` when the table has
#'   one.
#' @param level (`string`)\cr For categorical variables, the level to report.
#' @param pattern (`string`)\cr A glue-style pattern with statistic names in
#'   curly braces. For `tbl_summary` tables with `column`, the statistics
#'   computed for that cell are available, e.g. `"{median} ({p25}, {p75})"` or
#'   `"{n}/{N} ({p}%)"`. Without `column`, the columns of the table row are
#'   available instead, e.g. `"{stat_1} vs. {stat_2} ({p.value})"`. For a
#'   [tbl_regression()] or [tbl_uvregression()] table the columns of the row
#'   are available, plus `conf.level`, and the default pattern is
#'   `"{estimate} ({conf.level*100}% CI {conf.low}, {conf.high}; {p.value})"`;
#'   combined tables have neither the default nor `conf.level`, so `column`
#'   or `pattern` must be given.
#' @param estimate_fun (`function`)\cr For regression tables, the function
#'   that formats the estimate and confidence limits. Default is the function
#'   the table was built with.
#' @param pvalue_fun (`function`)\cr Function that formats p-values in
#'   summary, cross, survival and regression tables. Default is
#'   `label_style_pvalue(prepend_p = TRUE)`, which gives `"p=0.12"` and
#'   `"p<0.001"`.
#' @param ... Arguments of the methods for cross tables and survival tables,
#'   described below.
#'
#' @section Survival tables:
#' For a table created with [tbl_survfit()], the column is selected by its
#' time or probability:
#' `inline_text(x, variable = NULL, level = NULL, pattern = NULL, time = NULL, prob = NULL, column = NULL, estimate_fun = x$inputs$estimate_fun, pvalue_fun = label_style_pvalue(prepend_p = TRUE))`.
#' Exactly one of `time`, `prob` and `column` (e.g. `column = p.value`) is
#' given; `variable` defaults to the first model of the table. The
#' statistics available in `pattern` are `estimate`, `conf.low`,
#' `conf.high`, and with `times` also `n.risk` and `std.error`, formatted by
#' `estimate_fun`; `p.value` is available after [add_p()].
#'
#' @section Results tables:
#' For a table created with [tbl_rift()], `variable` is the label of the
#' design row (made unique with `_1`, `_2`, ... when labels repeat, and
#' `row_<i>` for a blank label), `column` is a level of the exposure or a
#' column name (`stat_0` for the overall column, `trend` for the trend
#' column), and `pattern` may use the statistics behind the cell: for a
#' comparative row `estimate`, `conf.low`, `conf.high`, `std.error`,
#' `statistic` and `p.value`; for a descriptive row the counts (`n`, `N`,
#' `events`, `time`), `estimate`, and whatever the type computes (`sd`,
#' `p25`, `p75`, `min`, `max`, `conf.low`, `conf.high`, `timepoint`).
#'
#' @section Cross tables:
#' For a table created with [tbl_cross()], cells are selected by the levels
#' of the two variables instead of `variable` and `column`:
#' `inline_text(x, col_level, row_level = NULL, pvalue_fun = label_style_pvalue(prepend_p = TRUE))`.
#' `col_level` is a level of the `col` variable, `"stat_0"` for the total
#' column, or `"p.value"` for the p-value added by [add_p()]; `row_level` is
#' a level of the `row` variable or the margin text (`"Total"`), and defaults
#' to the row of the p-value.
#'
#' @return A string.
#' @family output
#' @export
#' @examples
#' t1 <- trial |>
#'   tbl_summary(by = trt, include = c(age, grade)) |>
#'   add_p()
#'
#' # Example 1 ----------------------------------
#' # a cell of the table, by level of `by` or by column name
#' inline_text(t1, variable = age, column = "Drug A")
#' inline_text(t1, variable = grade, level = "I", column = stat_2)
#' inline_text(t1, variable = grade, column = "p.value")
#'
#' # Example 2 ----------------------------------
#' # a pattern of the statistics behind a cell
#' inline_text(
#'   t1, variable = grade, level = "I", column = "Drug A",
#'   pattern = "{n}/{N} ({p}%)"
#' )
#' inline_text(
#'   t1, variable = age, column = "Drug B",
#'   pattern = "median {median} (IQR {p25} to {p75})"
#' )
#'
#' # Example 3 ----------------------------------
#' # a pattern of the columns of a row
#' inline_text(t1, variable = age, pattern = "{stat_1} vs. {stat_2} ({p.value})")
#'
#' # Example 4 ----------------------------------
#' # a regression table: the estimate, interval and p-value of a term
#' t2 <- glm(response ~ age + grade, trial, family = binomial) |>
#'   tbl_regression(exponentiate = TRUE)
#' inline_text(t2, variable = age)
#' inline_text(
#'   t2, variable = grade, level = "III",
#'   pattern = "OR {estimate}; {p.value}"
#' )
#'
#' # Example 5 ----------------------------------
#' # a cross table: cells by level, the total row, and the p-value
#' t3 <- trial |>
#'   tbl_cross(row = trt, col = response) |>
#'   add_p()
#' inline_text(t3, row_level = "Drug A", col_level = "1")
#' inline_text(t3, row_level = "Total", col_level = "1")
#' inline_text(t3, col_level = "p.value")
#'
#' @examplesIf requireNamespace("survival", quietly = TRUE)
#' # Example 6 ----------------------------------
#' # a survival table: the estimate at a time, and the p-value
#' library(survival)
#' t4 <- survfit(Surv(ttdeath, death) ~ trt, trial) |>
#'   tbl_survfit(times = c(12, 24)) |>
#'   add_p()
#' inline_text(t4, time = 24, level = "Drug B")
#' inline_text(
#'   t4, time = 24, level = "Drug B",
#'   pattern = "{estimate} [{conf.low}, {conf.high}]"
#' )
#' inline_text(t4, column = p.value)
inline_text <- function(x,
                        variable,
                        column = NULL,
                        level = NULL,
                        pattern = NULL,
                        pvalue_fun = label_style_pvalue(prepend_p = TRUE),
                        estimate_fun = NULL,
                        ...) {
  check_ltsummary(x)
  UseMethod("lts_inline_text")
}

#' @exportS3Method
#' @noRd
lts_inline_text.tbl_regression <- function(x,
                                           variable,
                                           level = NULL,
                                           pattern = "{estimate} ({conf.level*100}% CI {conf.low}, {conf.high}; {p.value})",
                                           estimate_fun = x$inputs$estimate_fun,
                                           pvalue_fun = label_style_pvalue(prepend_p = TRUE),
                                           ...) {
  env <- parent.frame()
  if (missing(pvalue_fun)) pvalue_fun <- theme_element("pkgwide-fn:prependpvalue_fun", pvalue_fun)
  check_function(estimate_fun)
  check_function(pvalue_fun)
  check_string(pattern)
  check_string(level, allow_null = TRUE)
  if (missing(variable)) {
    abort("The `variable` argument cannot be missing.")
  }
  variable <- eval_select(substitute(variable), unique(x$table_body$variable), env = env,
                          meta = table_meta(x), arg = "variable")
  if (length(variable) != 1L) {
    abort("The `variable` argument must select a single variable.")
  }
  for (col in intersect(c("p.value", "q.value"), names(x$table_body))) {
    x <- .modify_table_styling(x, col, fmt_fun = pvalue_fun)
  }
  for (col in intersect(c("estimate", "conf.low", "conf.high"), names(x$table_body))) {
    x <- .modify_table_styling(x, col, fmt_fun = estimate_fun)
  }
  df <- select_inline_row(x, variable, level)
  data <- as.list(df)
  data$conf.level <- x$inputs$conf.level
  check_pattern_columns(pattern, data)
  glue_lite(pattern, data = data)
}

#' @exportS3Method
#' @noRd
lts_inline_text.tbl_uvregression <- lts_inline_text.tbl_regression

# Fallback for tables without a method of their own: stacked and merged
# tables, and tables built with as_ltsummary(). The cell is addressed by
# `column` (a table_body column), or a `pattern` is glued over the row.
#' @exportS3Method
#' @noRd
lts_inline_text.ltsummary <- function(x,
                                      variable,
                                      column = NULL,
                                      level = NULL,
                                      pattern = NULL,
                                      ...) {
  env <- parent.frame()
  check_string(pattern, allow_null = TRUE)
  check_string(level, allow_null = TRUE)
  if (missing(variable)) {
    abort("The `variable` argument cannot be missing.")
  }
  variable <- eval_select(substitute(variable), unique(stats::na.omit(x$table_body$variable)),
                          env = env, meta = table_meta(x), arg = "variable")
  if (length(variable) != 1L) {
    abort("The `variable` argument must select a single variable.")
  }
  column <- eval_select(substitute(column), names(x$table_body), env = env, arg = "column")
  if (length(column) > 1L) {
    abort("The `column` argument must select a single column.")
  }
  if (!length(column)) {
    column <- intersect("stat_0", names(x$table_body))
  }
  if (!length(column) && is.null(pattern)) {
    abort("Arguments `column` and `pattern` cannot both be empty.")
  }
  df <- select_inline_row(x, variable, level)
  if (!is.null(pattern)) {
    check_pattern_columns(pattern, as.list(df))
    return(glue_lite(pattern, data = as.list(df)))
  }
  df[[column]]
}

# The formatted row of `variable` (its label row, or the row of `level`), with
# merges, emphasis and hidden columns removed so every column is readable.
select_inline_row <- function(x, variable, level) {
  x$table_styling$cols_merge <- x$table_styling$cols_merge[0, , drop = FALSE]
  x$table_styling$text_format <- x$table_styling$text_format[0, , drop = FALSE]
  x$table_styling$header$hide <- FALSE
  df <- as.data.frame(x, col_labels = FALSE)
  df <- df[df$variable %in% variable, , drop = FALSE]
  if (sum(df$row_type == "label") > 1L) {
    inform(
      "Variable \"", variable, "\" is not unique in the table, so the cell you wish to ",
      "display may not be accessible."
    )
  }
  if (is.null(level)) {
    df <- df[1, , drop = FALSE]
  } else {
    df <- df[!(df$row_type == "label" & seq_len(nrow(df)) == 1L), , drop = FALSE]
    if (!level %in% df$label) {
      abort(
        "The `level` argument must be one of ",
        paste0("\"", df$label, "\"", collapse = ", "), "."
      )
    }
    df <- df[df$label == level, , drop = FALSE]
  }
  if (nrow(df) != 1L) {
    abort("Criteria must select exactly one row.")
  }
  df
}

#' @exportS3Method
#' @noRd
lts_inline_text.tbl_summary <- function(x,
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
  inline_text_summary_nse(x, substitute(variable), substitute(column), level, pattern,
                          pvalue_fun, env = parent.frame())
}

# Selector resolution shared with the tbl_continuous method: `variable_expr`
# and `column_expr` are unevaluated expressions from the caller's frame.
inline_text_summary_nse <- function(x, variable_expr, column_expr, level, pattern,
                                    pvalue_fun, env) {
  check_function(pvalue_fun)
  check_string(pattern, allow_null = TRUE)
  check_string(level, allow_null = TRUE)
  variable <- eval_select(variable_expr, unique(x$table_body$variable), env = env,
                          meta = table_meta(x), arg = "variable")
  if (length(variable) != 1L) {
    abort("The `variable` argument must select a single variable.")
  }

  # `column` may be a table column or a level of the `by` variable
  by_levels <- if (!is.null(x$df_by) && !is.null(x$inputs$by)) {
    stats::setNames(x$df_by$by_col, x$df_by$by_chr)
  }
  column <- eval_select(column_expr, c(names(x$table_body), names(by_levels)), env = env,
                        arg = "column")
  if (length(column) > 1L) {
    abort("The `column` argument must select a single column.")
  }
  if (length(column) && column %in% names(by_levels) && !column %in% names(x$table_body)) {
    column <- unname(by_levels[[column]])
  }
  if (!length(column)) {
    column <- intersect("stat_0", names(x$table_body))
  }
  if (!length(column) && is.null(pattern)) {
    abort("Arguments `column` and `pattern` cannot both be empty.")
  }
  inline_text_summary(x, variable, column, level, pattern, pvalue_fun)
}

# Standard-evaluation core shared with the tbl_cross method: `variable` and
# `column` are resolved names (`column` may be empty when `pattern` is given).
inline_text_summary <- function(x, variable, column, level, pattern, pvalue_fun) {
  for (col in intersect(c("p.value", "q.value"), names(x$table_body))) {
    x <- .modify_table_styling(x, col, fmt_fun = pvalue_fun)
  }

  if (!is.null(pattern) && length(column)) {
    return(inline_text_from_stats(x, variable, column, level, pattern, pvalue_fun))
  }

  df <- select_inline_row(x, variable, level)
  if (is.null(pattern)) {
    return(df[[column]])
  }
  check_pattern_columns(pattern, df)
  glue_lite(pattern, data = df)
}

# `pattern` with `column`: substitute the formatted statistics behind a cell.
inline_text_from_stats <- function(x, variable, column, level, pattern, pvalue_fun) {
  stats <- x$stats$tbl_summary
  if (!is.null(x$stats$add_overall)) stats <- rbind(stats, x$stats$add_overall)
  if (!is.null(x$stats$add_p)) {
    tests <- x$stats$add_p
    tests$column <- "p.value"
    is_p <- tests$stat_name == "p.value"
    tests$stat_fmt[is_p] <- vapply(tests$stat[is_p], function(p) pvalue_fun(p), character(1))
    stats <- rbind(stats, tests)
  }
  sel <- stats$variable == variable & (stats$column %in% column | stats$column %in% "p.value")
  if (!any(stats$variable == variable & stats$column %in% column)) {
    abort(
      "The structure of this table does not support the `pattern` and `column` arguments ",
      "both being specified for column \"", column, "\"."
    )
  }
  sub <- stats[sel, , drop = FALSE]
  levels <- unique(sub$variable_level[!is.na(sub$variable_level)])
  if (!is.null(level)) {
    if (!length(levels)) {
      abort("Column \"", column, "\" has no levels for variable \"", variable, "\"; drop the `level` argument.")
    }
    if (!level %in% levels) {
      abort("The `level` argument must be one of ", paste0("\"", levels, "\"", collapse = ", "), ".")
    }
    sub <- sub[is.na(sub$variable_level) | sub$variable_level == level, , drop = FALSE]
  } else if (length(levels) > 1L) {
    sub <- sub[is.na(sub$variable_level), , drop = FALSE]
  }
  values <- stats::setNames(as.list(sub$stat_fmt), sub$stat_name)
  requested <- extract_braces(pattern)[[1]]
  unknown <- setdiff(requested, names(values))
  if (length(unknown)) {
    abort(
      "Statistic", if (length(unknown) > 1L) "s" else "", " ",
      paste0("\"", unknown, "\"", collapse = ", "), " not available for this cell. ",
      "Available: ", paste0("\"", unique(names(values)), "\"", collapse = ", "), "."
    )
  }
  sub_braces(pattern, values)
}
