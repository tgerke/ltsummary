#' Bold and italicize text
#'
#' `bold_labels()` and `italicize_labels()` format the variable labels,
#' `bold_levels()` and `italicize_levels()` format the level and missing-value
#' rows, and `bold_p()` formats p-values below a threshold. `modify_bold()`
#' and `modify_italic()` format any cells; `remove_bold()` and
#' `remove_italic()` undo the formatting.
#'
#' @inheritParams modify_table_body
#' @inheritParams modify_column
#' @param t (`scalar numeric`)\cr P-values at or below this threshold are
#'   bolded.
#' @param q (`scalar logical`)\cr Whether to bold the `q.value` column instead
#'   of `p.value`.
#'
#' @return An ltsummary object.
#' @family modify and format
#' @name bold_italicize
#' @examples
#' tbl_summary(trial, by = trt, include = c(age, grade)) |>
#'   add_p() |>
#'   bold_labels() |>
#'   italicize_levels() |>
#'   bold_p(t = 0.5)
NULL

#' @rdname bold_italicize
#' @export
bold_labels <- function(x) {
  check_ltsummary(x)
  UseMethod("bold_labels")
}

#' @rdname bold_italicize
#' @export
bold_levels <- function(x) {
  check_ltsummary(x)
  UseMethod("bold_levels")
}

#' @rdname bold_italicize
#' @export
italicize_labels <- function(x) {
  check_ltsummary(x)
  UseMethod("italicize_labels")
}

#' @rdname bold_italicize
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

#' @rdname bold_italicize
#' @export
bold_labels.ltsummary <- function(x) {
  format_row_type(x, quote(row_type == "label"), "bold", "bold_labels", match.call())
}

#' @rdname bold_italicize
#' @export
bold_levels.ltsummary <- function(x) {
  format_row_type(x, quote(row_type != "label"), "bold", "bold_levels", match.call())
}

#' @rdname bold_italicize
#' @export
italicize_labels.ltsummary <- function(x) {
  format_row_type(x, quote(row_type == "label"), "italic", "italicize_labels", match.call())
}

#' @rdname bold_italicize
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

#' @rdname bold_italicize
#' @export
modify_bold <- function(x, columns, rows) {
  if (missing(rows)) abort("The `rows` argument is required; use `rows = TRUE` for every row.")
  modify_text_format(x, substitute(columns), substitute(rows), parent.frame(), "bold", FALSE,
                     "modify_bold", match.call())
}

#' @rdname bold_italicize
#' @export
modify_italic <- function(x, columns, rows) {
  if (missing(rows)) abort("The `rows` argument is required; use `rows = TRUE` for every row.")
  modify_text_format(x, substitute(columns), substitute(rows), parent.frame(), "italic", FALSE,
                     "modify_italic", match.call())
}

#' @rdname bold_italicize
#' @export
remove_bold <- function(x, columns = everything(), rows = TRUE) {
  modify_text_format(x, substitute(columns), substitute(rows), parent.frame(), "bold", TRUE,
                     "remove_bold", match.call())
}

#' @rdname bold_italicize
#' @export
remove_italic <- function(x, columns = everything(), rows = TRUE) {
  modify_text_format(x, substitute(columns), substitute(rows), parent.frame(), "italic", TRUE,
                     "remove_italic", match.call())
}

#' @rdname bold_italicize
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
