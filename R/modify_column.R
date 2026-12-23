select_header_columns <- function(x, expr, env, arg = "columns") {
  eval_select(expr, x$table_styling$header$column, env = env, meta = table_meta(x), arg = arg)
}

#' Modify hidden columns
#'
#' Hide or unhide columns of a table. Run `show_header_names(x, show_hidden = TRUE)`
#' to list the columns, including the hidden ones, that can be shown.
#'
#' @inheritParams modify_table_styling
#'
#' @return An ltsummary object.
#' @name modify_column_hide
#' @family advanced modifiers
#' @examples
#' tbl <- trial |>
#'   tbl_summary(by = trt, include = c(age, grade), missing = "no") |>
#'   add_p()
#'
#' # Example 1 ----------------------------------
#' # show the test statistic that add_p() stored, and hide the second arm
#' tbl |>
#'   modify_column_unhide(columns = statistic) |>
#'   modify_fmt_fun(statistic = label_style_sigfig(digits = 3)) |>
#'   modify_header(statistic = "**Statistic**") |>
#'   modify_column_hide(columns = stat_2)
#' @export
modify_column_hide <- function(x, columns) {
  check_ltsummary(x)
  x <- update_table_styling(x)
  columns <- select_header_columns(x, substitute(columns), parent.frame())
  x <- .modify_table_styling(x, columns, hide = TRUE)
  add_call(x, "modify_column_hide", match.call())
}

#' @rdname modify_column_hide
#' @export
modify_column_unhide <- function(x, columns) {
  check_ltsummary(x)
  x <- update_table_styling(x)
  columns <- select_header_columns(x, substitute(columns), parent.frame())
  x <- .modify_table_styling(x, columns, hide = FALSE)
  add_call(x, "modify_column_unhide", match.call())
}

#' Modify column alignment
#'
#' Update the alignment of columns in a table. The label column is
#' left-aligned by default and every other column is centered.
#'
#' @inheritParams modify_table_styling
#'
#' @return An ltsummary object.
#' @family advanced modifiers
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_summary(by = trt, include = c(age, grade)) |>
#'   modify_column_alignment(columns = all_stat_cols(), align = "right")
#' @export
modify_column_alignment <- function(x, columns, align = c("left", "right", "center")) {
  check_ltsummary(x)
  align <- arg_match(align, c("left", "right", "center"))
  x <- update_table_styling(x)
  columns <- select_header_columns(x, substitute(columns), parent.frame())
  x <- .modify_table_styling(x, columns, align = align)
  add_call(x, "modify_column_alignment", match.call())
}

#' Modify column indentation
#'
#' Add, increase or reduce the indentation of cells. By default the level and
#' missing-value rows of the label column are indented by 4 spaces.
#'
#' @inheritParams modify_table_styling
#' @param rows (predicate `expression`)\cr Expression selecting rows of
#'   `x$table_body`, e.g. `row_type == "label"`. Default is `NULL`, which
#'   selects every row. See the section below.
#' @param indent (`integer`)\cr Number of spaces of indentation. Default is
#'   `4L`; `0L` removes indentation.
#' @inheritSection modify_table_styling rows argument
#'
#' @return An ltsummary object.
#' @family advanced modifiers
#' @examples
#' # Example 1 ----------------------------------
#' # remove the indentation of the levels
#' trial |>
#'   tbl_summary(include = grade) |>
#'   modify_indent(columns = label, indent = 0L)
#'
#' # Example 2 ----------------------------------
#' # indent the levels further
#' trial |>
#'   tbl_summary(include = grade) |>
#'   modify_indent(columns = label, rows = row_type != "label", indent = 8L)
#' @export
modify_indent <- function(x, columns, rows = NULL, indent = 4L) {
  check_ltsummary(x)
  check_scalar_integerish(indent, min = 0)
  x <- update_table_styling(x)
  env <- parent.frame()
  columns <- select_header_columns(x, substitute(columns), env)
  rows <- capture_rows(substitute(rows), env, x$table_body)
  x <- .modify_table_styling(x, columns, rows = rows, indent = indent)
  add_call(x, "modify_indent", match.call())
}

#' Modify column merging
#'
#' Merge two or more columns of a table into one. Run `show_header_names()`
#' to see the column names.
#'
#' @inheritParams modify_table_styling
#' @param pattern (`string`)\cr A pattern with column names of `x$table_body`
#'   in curly braces, e.g. `"{conf.low}, {conf.high}"` to build a confidence
#'   interval. The merged text is shown in the first column named in the
#'   pattern; the other columns are hidden, in every row.
#' @param rows (predicate `expression`)\cr Expression selecting the rows to
#'   merge, e.g. `row_type == "level"`. The other rows keep the first column's
#'   own text. Default is `NULL`, which merges every row. See the section
#'   below.
#' @inheritSection modify_table_styling rows argument
#'
#' @section Details:
#' 1. Calling this function only records the instruction to merge. The
#'    merging happens when the table is printed or converted with [as_lt()]
#'    or [as.data.frame.ltsummary()], after the formatting functions have been applied
#'    to each column, so [modify_fmt_fun()] still works on the individual
#'    columns.
#' 2. `remove_column_merge()` undoes merges recorded with
#'    `modify_column_merge()`. It also undoes merges made by the package, for
#'    example the `"{label}, {stat_label}"` merge of
#'    [add_stat_label()].
#'
#' @return An ltsummary object.
#' @name modify_column_merge
#' @family advanced modifiers
#' @examples
#' # Example 1 ----------------------------------
#' # show the test statistic next to the p-value
#' trial |>
#'   tbl_summary(by = trt, missing = "no", include = c(age, marker)) |>
#'   add_p(
#'     test = all_continuous() ~ "t.test",
#'     pvalue_fun = label_style_pvalue(prepend_p = TRUE)
#'   ) |>
#'   modify_fmt_fun(statistic ~ label_style_sigfig()) |>
#'   modify_column_merge(pattern = "t = {statistic}; {p.value}") |>
#'   modify_header(statistic = "**t-test**")
#'
#' # Example 2 ----------------------------------
#' # merge only the rows that have statistics, so the label row of `grade`
#' # stays empty
#' trial |>
#'   tbl_summary(by = trt, include = c(age, grade), missing = "no") |>
#'   add_p() |>
#'   modify_column_merge(
#'     pattern = "{stat_1} / {stat_2}",
#'     rows = !is.na(stat_1)
#'   ) |>
#'   modify_header(stat_1 = "**Drug A / Drug B**")
#' @export
modify_column_merge <- function(x, pattern, rows = NULL) {
  check_ltsummary(x)
  check_string(pattern)
  x <- update_table_styling(x)
  columns <- extract_braces(pattern)[[1]]
  if (!length(columns)) {
    abort(
      "No column names found in the `pattern` argument. Wrap column names in curly ",
      "braces, e.g. `modify_column_merge(pattern = \"{conf.low}, {conf.high}\")`."
    )
  }
  unknown <- setdiff(columns, names(x$table_body))
  if (length(unknown)) {
    abort_missing_columns(unknown, names(x$table_body), "pattern")
  }
  rows <- capture_rows(substitute(rows), parent.frame(), x$table_body)
  x <- .remove_column_merge(x, columns)
  x <- .modify_table_styling(x, columns[1], rows = rows, cols_merge_pattern = pattern)
  add_call(x, "modify_column_merge", match.call())
}

#' @rdname modify_column_merge
#' @export
remove_column_merge <- function(x, columns = everything()) {
  check_ltsummary(x)
  x <- update_table_styling(x)
  columns <- select_header_columns(x, substitute(columns), parent.frame())
  x <- .remove_column_merge(x, columns)
  add_call(x, "remove_column_merge", match.call())
}

.remove_column_merge <- function(x, columns) {
  cm <- x$table_styling$cols_merge
  x$table_styling$cols_merge <- cm[!cm$column %in% columns, , drop = FALSE]
  rownames(x$table_styling$cols_merge) <- NULL
  x
}

#' Modify formatting functions
#'
#' Update the functions that format the numeric columns of `x$table_body`,
#' such as `p.value` after [add_p()] or a column added with
#' [modify_table_body()]. The statistic columns of a `tbl_summary` table
#' (`stat_0`, `stat_1`, ...) are already character, so their formatting is set
#' in `tbl_summary(digits =)` instead.
#'
#' @inheritParams modify_table_styling
#' @param ... ([formula-list][syntax])\cr Formatting functions by column.
#'   `modify_fmt_fun(colname = <function>)` updates a single column, and a
#'   formula selects columns, e.g.
#'   `modify_fmt_fun(c(estimate, conf.low, conf.high) ~ label_style_sigfig())`.
#'   Run `show_header_names()` to see the column names.
#' @param rows (predicate `expression`)\cr Expression selecting rows of
#'   `x$table_body`, e.g. `row_type == "label"`. Default is `NULL`, which
#'   selects every row. See the section below.
#' @inheritSection modify_table_styling rows argument
#'
#' @return An ltsummary object.
#' @family advanced modifiers
#' @examples
#' # Example 1 ----------------------------------
#' # show p-values to 3 decimal places
#' trial |>
#'   tbl_summary(by = trt, include = c(age, grade), missing = "no") |>
#'   add_p() |>
#'   modify_fmt_fun(p.value = label_style_pvalue(digits = 3))
#'
#' # Example 2 ----------------------------------
#' # different formatting in different rows: the function can be called repeatedly
#' trial |>
#'   tbl_summary(by = trt, include = c(age, marker, grade), missing = "no") |>
#'   add_p() |>
#'   modify_fmt_fun(
#'     p.value = label_style_pvalue(digits = 2),
#'     rows = variable == "grade"
#'   ) |>
#'   modify_fmt_fun(
#'     p.value = label_style_pvalue(digits = 3),
#'     rows = variable != "grade"
#'   )
#' @export
modify_fmt_fun <- function(x, ..., rows = NULL) {
  check_ltsummary(x)
  x <- update_table_styling(x)
  env <- parent.frame()
  dots <- resolve_formula_list(list(...), x$table_styling$header$column, env = env, arg = "...",
                               meta = table_meta(x))
  check_formula_list_values(dots, "...", is.function, "a function")
  rows <- capture_rows(substitute(rows), env, x$table_body)
  for (column in names(dots)) {
    x <- .modify_table_styling(x, column, rows = rows, fmt_fun = dots[[column]])
  }
  add_call(x, "modify_fmt_fun", match.call())
}

#' Modify post formatting
#'
#' Apply a function to the cell text after the formatting functions have run.
#' The function receives the formatted character values of the selected cells
#' and returns replacements, which makes it the place for text substitutions.
#'
#' @inheritParams modify_table_styling
#' @param fmt_fun (`function`)\cr A function applied to the formatted text of
#'   the selected columns and rows.
#' @param rows (predicate `expression`)\cr Expression selecting rows of
#'   `x$table_body`, e.g. `row_type == "label"`. Default is `TRUE`, which
#'   selects every row. See the section below.
#' @inheritSection modify_table_styling rows argument
#'
#' @return An ltsummary object.
#' @family advanced modifiers
#' @examples
#' # Example 1 ----------------------------------
#' # show empty categories as "0" instead of "0 (0%)"
#' data.frame(x = FALSE) |>
#'   tbl_summary(type = x ~ "categorical") |>
#'   modify_post_fmt_fun(
#'     fmt_fun = function(x) ifelse(x == "0 (0%)", "0", x),
#'     columns = all_stat_cols()
#'   )
#'
#' # Example 2 ----------------------------------
#' # a different separator between the quartiles
#' trial |>
#'   tbl_summary(by = trt, include = c(age, marker)) |>
#'   modify_post_fmt_fun(
#'     fmt_fun = function(x) sub(", ", " to ", x, fixed = TRUE),
#'     columns = all_stat_cols(),
#'     rows = var_type == "continuous"
#'   )
#' @export
modify_post_fmt_fun <- function(x, fmt_fun, columns, rows = TRUE) {
  check_ltsummary(x)
  check_function(fmt_fun)
  x <- update_table_styling(x)
  env <- parent.frame()
  columns <- select_header_columns(x, substitute(columns), env)
  rows <- capture_rows(substitute(rows), env, x$table_body)
  if (length(columns)) {
    x <- append_styling(x, "post_fmt_fun", styling_rows(columns, rows = rows, fmt_fun = fmt_fun))
  }
  add_call(x, "modify_post_fmt_fun", match.call())
}

#' Modify missing substitution
#'
#' Specify how missing values are shown in the printed table. By default, a
#' blank cell is printed for every `NA`.
#'
#' @inheritParams modify_table_styling
#' @param symbol (`string`)\cr Text shown in place of missing values.
#' @param rows (predicate `expression`)\cr Expression selecting rows of
#'   `x$table_body`, e.g. `row_type == "label"`. Required; use `rows = TRUE`
#'   for every row. See the section below.
#' @inheritSection modify_table_styling rows argument
#'
#' @return An ltsummary object.
#' @family advanced modifiers
#' @examples
#' # Example 1 ----------------------------------
#' # show a dash in the empty cells of the variable label rows
#' trial |>
#'   tbl_summary(by = trt, include = c(grade, stage), missing = "no") |>
#'   modify_missing_symbol(
#'     symbol = "\u2014",
#'     columns = all_stat_cols(),
#'     rows = row_type == "label"
#'   )
#' @export
modify_missing_symbol <- function(x, symbol, columns, rows) {
  check_ltsummary(x)
  check_string(symbol)
  if (missing(rows)) abort("The `rows` argument is required; use `rows = TRUE` for every row.")
  x <- update_table_styling(x)
  env <- parent.frame()
  columns <- select_header_columns(x, substitute(columns), env)
  rows <- capture_rows(substitute(rows), env, x$table_body)
  x <- .modify_table_styling(x, columns, rows = rows, missing_symbol = symbol)
  add_call(x, "modify_missing_symbol", match.call())
}
