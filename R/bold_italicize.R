#' Bold or italicize labels and levels
#'
#' Bold or italicize the variable labels or the variable levels of a table.
#' `bold_labels()` and `italicize_labels()` format the rows with
#' `row_type == "label"`; `bold_levels()` and `italicize_levels()` format
#' every other row of the first visible column, which includes the level and
#' missing-value rows of a `tbl_summary` table.
#'
#' @param x (`ltsummary`)\cr An ltsummary object.
#'
#' @return An ltsummary object of the same class as `x`.
#' @name bold_italicize_labels_levels
#' @family modify and format
#' @seealso [bold_p()] for p-values, [modify_bold()] and [modify_italic()]
#'   for arbitrary cells.
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_summary(include = c(trt, age, response)) |>
#'   bold_labels() |>
#'   italicize_levels()
#'
#' # Example 2 ----------------------------------
#' # formatting combines
#' trial |>
#'   tbl_summary(by = trt, include = grade) |>
#'   bold_labels() |>
#'   italicize_labels() |>
#'   bold_levels()
NULL

#' @rdname bold_italicize_labels_levels
#' @export
bold_labels <- function(x) {
  check_ltsummary(x)
  UseMethod("bold_labels")
}

#' @rdname bold_italicize_labels_levels
#' @export
bold_levels <- function(x) {
  check_ltsummary(x)
  UseMethod("bold_levels")
}

#' @rdname bold_italicize_labels_levels
#' @export
italicize_labels <- function(x) {
  check_ltsummary(x)
  UseMethod("italicize_labels")
}

#' @rdname bold_italicize_labels_levels
#' @export
italicize_levels <- function(x) {
  check_ltsummary(x)
  UseMethod("italicize_levels")
}

format_row_type <- function(x, rows_expr, text_format, fun_name, call) {
  if (!"row_type" %in% names(x$table_body)) {
    inform("`", fun_name, "()` cannot be used in this context.")
    return(x)
  }
  x <- update_table_styling(x)
  x <- .modify_table_styling(
    x, first_unhidden_column(x), rows = rows_predicate(rows_expr), text_format = text_format
  )
  add_call(x, fun_name, call)
}

#' @rdname bold_italicize_labels_levels
#' @export
bold_labels.ltsummary <- function(x) {
  format_row_type(x, quote(row_type == "label"), "bold", "bold_labels", match.call())
}

#' @rdname bold_italicize_labels_levels
#' @export
bold_levels.ltsummary <- function(x) {
  format_row_type(x, quote(row_type != "label"), "bold", "bold_levels", match.call())
}

#' @rdname bold_italicize_labels_levels
#' @export
italicize_labels.ltsummary <- function(x) {
  format_row_type(x, quote(row_type == "label"), "italic", "italicize_labels", match.call())
}

#' @rdname bold_italicize_labels_levels
#' @export
italicize_levels.ltsummary <- function(x) {
  format_row_type(x, quote(row_type != "label"), "italic", "italicize_levels", match.call())
}

modify_text_format <- function(x, columns_expr, rows_expr, env, text_format, undo, fun_name, call) {
  check_ltsummary(x)
  x <- update_table_styling(x)
  columns <- select_header_columns(x, columns_expr, env)
  rows <- capture_rows(rows_expr, env, x$table_body)
  x <- .modify_table_styling(
    x, columns, rows = rows, text_format = text_format, undo_text_format = undo
  )
  add_call(x, fun_name, call)
}

#' Modify bold and italic
#'
#' Add or remove bold and italic styling in the cells of a table. The
#' `remove_*()` functions remove all bold or italic styling by default;
#' pass `columns` and `rows` to limit them.
#'
#' @inheritParams modify_table_styling
#' @param rows (predicate `expression`)\cr Expression selecting rows of
#'   `x$table_body`, e.g. `row_type == "label"`. Required in `modify_bold()`
#'   and `modify_italic()`; use `rows = TRUE` for every row, which is the
#'   default of `remove_bold()` and `remove_italic()`. See the section below.
#' @inheritSection modify_table_styling rows argument
#'
#' @return An ltsummary object.
#' @name modify_bold_italic
#' @family advanced modifiers
#' @examples
#' # Example 1 ----------------------------------
#' tbl <- trial |>
#'   tbl_summary(include = grade) |>
#'   modify_bold(columns = label, rows = row_type == "label") |>
#'   modify_italic(columns = label, rows = row_type == "level")
#' tbl
#'
#' # Example 2 ----------------------------------
#' tbl |>
#'   remove_bold(columns = label, rows = row_type == "label") |>
#'   remove_italic(columns = label, rows = row_type == "level")
#'
#' # Example 3 ----------------------------------
#' # bold the cells of one arm in the rows of one variable
#' trial |>
#'   tbl_summary(by = trt, include = c(age, grade)) |>
#'   modify_bold(columns = stat_2, rows = variable == "grade")
#' @export
modify_bold <- function(x, columns, rows) {
  if (missing(rows)) abort("The `rows` argument is required; use `rows = TRUE` for every row.")
  modify_text_format(x, substitute(columns), substitute(rows), parent.frame(), "bold", FALSE,
                     "modify_bold", match.call())
}

#' @rdname modify_bold_italic
#' @export
modify_italic <- function(x, columns, rows) {
  if (missing(rows)) abort("The `rows` argument is required; use `rows = TRUE` for every row.")
  modify_text_format(x, substitute(columns), substitute(rows), parent.frame(), "italic", FALSE,
                     "modify_italic", match.call())
}

#' @rdname modify_bold_italic
#' @export
remove_bold <- function(x, columns = everything(), rows = TRUE) {
  modify_text_format(x, substitute(columns), substitute(rows), parent.frame(), "bold", TRUE,
                     "remove_bold", match.call())
}

#' @rdname modify_bold_italic
#' @export
remove_italic <- function(x, columns = everything(), rows = TRUE) {
  modify_text_format(x, substitute(columns), substitute(rows), parent.frame(), "italic", TRUE,
                     "remove_italic", match.call())
}

#' Bold significant p-values
#'
#' Bold the p-values at or below a threshold, e.g. `<0.05`, in a table with
#' a `p.value` column.
#'
#' @param x (`ltsummary`)\cr An ltsummary object with a `p.value` column,
#'   e.g. after [add_p()].
#' @param t (`scalar numeric`)\cr Threshold; p-values at or below it are
#'   shown in bold. Default is `0.05`.
#' @param q (`scalar logical`)\cr When `TRUE`, bold the `q.value` column
#'   instead of `p.value`. Default is `FALSE`.
#'
#' @return An ltsummary object.
#' @family modify and format
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_summary(by = trt, include = c(response, marker, age), missing = "no") |>
#'   add_p() |>
#'   bold_p(t = 0.1)
#' @export
bold_p <- function(x, t = 0.05, q = FALSE) {
  check_ltsummary(x)
  if (!is.numeric(t) || length(t) != 1L || is.na(t) || t < 0 || t > 1) {
    abort("The `t` argument must be a number between 0 and 1.")
  }
  check_scalar_logical(q)
  column <- if (q) "q.value" else "p.value"
  if (!column %in% names(x$table_body)) {
    abort("There is no column named \"", column, "\" in `x$table_body`.")
  }
  x <- update_table_styling(x)
  x <- .modify_table_styling(
    x, column, rows = rows_predicate(bquote(.(as.name(column)) <= .(t))), text_format = "bold"
  )
  add_call(x, "bold_p", match.call())
}
