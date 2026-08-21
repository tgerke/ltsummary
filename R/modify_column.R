#' Modify columns
#'
#' Hide or show columns, change their alignment, indent cells, merge columns
#' into one, and change how cells and missing values are formatted.
#'
#' @inheritParams modify_table_body
#' @param columns ([selector][selectors])\cr Columns of `x$table_body`.
#' @param rows (predicate)\cr Expression selecting rows of `x$table_body`,
#'   e.g. `row_type == "level"`. `NULL` (or `TRUE`) selects every row.
#' @param align (`string`)\cr `"left"`, `"right"` or `"center"`.
#' @param indent (`integer`)\cr Number of spaces of indentation; `0` removes
#'   indentation.
#' @param pattern (`string`)\cr Merge pattern with column names in braces,
#'   e.g. `"{estimate} ({conf.low}, {conf.high})"`. The merged result is shown
#'   in the first column of the pattern and the others are hidden.
#' @param ... ([formula-list][syntax])\cr For `modify_fmt_fun()`, formatting
#'   functions by column, e.g. `p.value = label_style_pvalue(digits = 2)`.
#' @param fmt_fun (`function`)\cr Function applied to the already formatted
#'   cell text, e.g. `toupper`.
#' @param symbol (`string`)\cr Text shown in place of missing values.
#'
#' @return An ltsummary object.
#' @family modify and format
#' @name modify_column
#' @examples
#' tbl <- tbl_summary(trial, by = trt, include = c(age, grade)) |> add_p()
#'
#' tbl |>
#'   modify_column_hide(stat_2) |>
#'   modify_column_alignment(all_stat_cols(), "right") |>
#'   modify_fmt_fun(p.value = label_style_pvalue(digits = 3)) |>
#'   modify_missing_symbol("---", columns = all_stat_cols(), rows = row_type == "label")
#'
#' tbl |>
#'   modify_column_unhide(statistic) |>
#'   modify_column_merge("{statistic} (p = {p.value})", rows = !is.na(statistic))
NULL

select_header_columns <- function(x, expr, env, arg = "columns") {
  eval_select(expr, x$table_styling$header$column, env = env, meta = table_meta(x), arg = arg)
}

#' @rdname modify_column
#' @export
modify_column_hide <- function(x, columns) {
  check_ltsummary(x)
  x <- update_table_styling(x)
  columns <- select_header_columns(x, substitute(columns), parent.frame())
  x <- .modify_table_styling(x, columns, hide = TRUE)
  add_call(x, "modify_column_hide", match.call())
}

#' @rdname modify_column
#' @export
modify_column_unhide <- function(x, columns) {
  check_ltsummary(x)
  x <- update_table_styling(x)
  columns <- select_header_columns(x, substitute(columns), parent.frame())
  x <- .modify_table_styling(x, columns, hide = FALSE)
  add_call(x, "modify_column_unhide", match.call())
}

#' @rdname modify_column
#' @export
modify_column_alignment <- function(x, columns, align = c("left", "right", "center")) {
  check_ltsummary(x)
  align <- arg_match(align, c("left", "right", "center"))
  x <- update_table_styling(x)
  columns <- select_header_columns(x, substitute(columns), parent.frame())
  x <- .modify_table_styling(x, columns, align = align)
  add_call(x, "modify_column_alignment", match.call())
}

#' @rdname modify_column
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

#' @rdname modify_column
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

#' @rdname modify_column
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

#' @rdname modify_column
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

#' @rdname modify_column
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

#' @rdname modify_column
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
