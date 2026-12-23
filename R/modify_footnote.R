#' Modify footnotes
#'
#' @description
#' Add or remove the numbered footnotes of a table.
#' - `modify_footnote_header()` and `remove_footnote_header()` work on column
#'   headers
#' - `modify_footnote_body()` and `remove_footnote_body()` work on cells of the
#'   table body, including the variable labels
#' - `modify_footnote_spanning_header()` and
#'   `remove_footnote_spanning_header()` work on spanning headers
#'
#' Footnotes are numbered from top left to bottom right: the spanning headers
#' first, then the column headers, then the table body. A footnote that appears
#' in several places is listed once. By default a new footnote replaces any
#' footnote already attached to the same location; pass `replace = FALSE` to
#' keep the existing ones.
#'
#' @inheritParams modify_header
#' @param footnote (`string`)\cr The footnote text. The dynamic values of the
#'   column, `{N}`, `{n}`, `{p}` and `{level}`, can be used as in
#'   [modify_header()].
#' @param columns ([selector][select_helpers])\cr Columns to attach the
#'   footnote to. `modify_footnote_spanning_header()` attaches it to one
#'   spanning header, the first above the selected columns.
#' @param rows (predicate `expression`)\cr Expression selecting rows of
#'   `x$table_body`, e.g. `variable == "grade" & row_type == "label"`. The
#'   `remove_footnote_body()` default `TRUE` selects every row.
#' @param replace (`scalar logical`)\cr Whether the footnote replaces existing
#'   footnotes at the same location (`TRUE`, the default) or is added to them.
#' @param level (`integer`)\cr The level of the spanning header.
#' @inheritSection modify_table_styling rows argument
#'
#' @return An ltsummary object.
#' @family modify and format
#' @name modify_footnote_header
#' @seealso [modify_source_note()] and [modify_abbreviation()] for notes
#'   without a marker; the
#'   [modifier functions article](https://tgerke.github.io/ltsummary/articles/modify-functions.html)
#'   compares footnotes, source notes and abbreviations.
#' @examples
#' # Example 1 ----------------------------------
#' tbl <- trial |>
#'   tbl_summary(by = trt, include = c(age, grade), missing = "no") |>
#'   modify_footnote_header(
#'     footnote = "All but four subjects received both treatments",
#'     columns = all_stat_cols(),
#'     replace = FALSE
#'   ) |>
#'   modify_footnote_body(
#'     footnote = "Tumor grade was assessed _before_ treatment began",
#'     columns = "label",
#'     rows = variable == "grade" & row_type == "label"
#'   )
#' tbl
#'
#' # Example 2 ----------------------------------
#' # remove the two footnotes again
#' tbl |>
#'   remove_footnote_header(columns = all_stat_cols()) |>
#'   remove_footnote_body(
#'     columns = label,
#'     rows = variable == "grade" & row_type == "label"
#'   )
#'
#' # Example 3 ----------------------------------
#' # the counts and the level of each column filled in
#' trial |>
#'   tbl_summary(by = trt, include = c(age, grade), missing = "no") |>
#'   modify_footnote_header(
#'     "{n} of {N} patients received {level}",
#'     columns = all_stat_cols(),
#'     replace = FALSE
#'   )
#'
#' # Example 4 ----------------------------------
#' # a footnote on a spanning header, with the total N filled in
#' trial |>
#'   tbl_summary(by = trt, include = c(age, grade), missing = "no") |>
#'   modify_spanning_header(all_stat_cols() ~ "**Treatment Received**") |>
#'   modify_footnote_spanning_header(
#'     "Randomized 1:1, N = {N}",
#'     columns = all_stat_cols()
#'   )
NULL

#' @rdname modify_footnote_header
#' @export
modify_footnote_header <- function(x, footnote, columns, replace = TRUE,
                                   text_interpret = c("md", "html", "none")) {
  check_ltsummary(x)
  check_string(footnote)
  check_scalar_logical(replace)
  text_interpret <- arg_match(text_interpret, c("md", "html", "none"))
  x <- update_table_styling(x)
  columns <- eval_select(substitute(columns), x$table_styling$header$column, env = parent.frame(),
                         meta = table_meta(x), arg = "columns")
  footnotes <- evaluate_header_glue(x, rep_named(columns, list(footnote)))
  x <- append_styling(x, "footnote_header", styling_rows(
    columns, footnote = unlist(footnotes), text_interpret = text_interpret,
    replace = replace, remove = FALSE
  ))
  add_call(x, "modify_footnote_header", match.call())
}

#' @rdname modify_footnote_header
#' @export
modify_footnote_body <- function(x, footnote, columns, rows, replace = TRUE,
                                 text_interpret = c("md", "html", "none")) {
  check_ltsummary(x)
  check_string(footnote)
  check_scalar_logical(replace)
  if (missing(rows)) abort("The `rows` argument is required; use `rows = TRUE` for every row.")
  text_interpret <- arg_match(text_interpret, c("md", "html", "none"))
  x <- update_table_styling(x)
  env <- parent.frame()
  columns <- eval_select(substitute(columns), x$table_styling$header$column, env = env,
                         meta = table_meta(x), arg = "columns")
  rows <- capture_rows(substitute(rows), env, x$table_body)
  footnotes <- evaluate_header_glue(x, rep_named(columns, list(footnote)))
  x <- append_styling(x, "footnote_body", styling_rows(
    columns, rows = rows, footnote = unlist(footnotes), text_interpret = text_interpret,
    replace = replace, remove = FALSE
  ))
  add_call(x, "modify_footnote_body", match.call())
}

#' @rdname modify_footnote_header
#' @export
modify_footnote_spanning_header <- function(x, footnote, columns, level = 1L, replace = TRUE,
                                            text_interpret = c("md", "html", "none")) {
  check_ltsummary(x)
  check_string(footnote)
  check_scalar_integerish(level, min = 1)
  check_scalar_logical(replace)
  text_interpret <- arg_match(text_interpret, c("md", "html", "none"))
  x <- update_table_styling(x)
  columns <- eval_select(substitute(columns), x$table_styling$header$column, env = parent.frame(),
                         meta = table_meta(x), arg = "columns")
  # gtsummary takes the first column and stops when no spanning header starts
  # there; the first one that has a header also covers all_stat_cols() next to
  # an overall column without one
  columns <- head(c(intersect(columns, spanned_columns(x, level)), columns), 1L)
  footnotes <- evaluate_header_glue(x, rep_named(columns, list(footnote)))
  x <- append_styling(x, "footnote_spanning_header", styling_rows(
    columns, footnote = unlist(footnotes), level = as.integer(level),
    text_interpret = text_interpret, replace = replace, remove = FALSE
  ))
  add_call(x, "modify_footnote_spanning_header", match.call())
}

# The visible columns under a spanning header of this level
spanned_columns <- function(x, level) {
  sh <- x$table_styling$spanning_header
  sh <- sh[!duplicated(sh[c("column", "level")], fromLast = TRUE), , drop = FALSE]
  sh <- sh[sh$level == level & !sh$remove & !is.na(sh$spanning_header), , drop = FALSE]
  intersect(sh$column, cols_to_show(x))
}

#' @rdname modify_footnote_header
#' @export
remove_footnote_header <- function(x, columns = everything()) {
  check_ltsummary(x)
  x <- update_table_styling(x)
  columns <- eval_select(substitute(columns), x$table_styling$header$column, env = parent.frame(),
                         meta = table_meta(x), arg = "columns")
  x <- append_styling(x, "footnote_header", styling_rows(
    columns, footnote = NA_character_, text_interpret = "md", replace = TRUE, remove = TRUE
  ))
  add_call(x, "remove_footnote_header", match.call())
}

#' @rdname modify_footnote_header
#' @export
remove_footnote_body <- function(x, columns = everything(), rows = TRUE) {
  check_ltsummary(x)
  x <- update_table_styling(x)
  env <- parent.frame()
  columns <- eval_select(substitute(columns), x$table_styling$header$column, env = env,
                         meta = table_meta(x), arg = "columns")
  rows <- capture_rows(substitute(rows), env, x$table_body)
  x <- append_styling(x, "footnote_body", styling_rows(
    columns, rows = rows, footnote = NA_character_, text_interpret = "md",
    replace = TRUE, remove = TRUE
  ))
  add_call(x, "remove_footnote_body", match.call())
}

#' @rdname modify_footnote_header
#' @export
remove_footnote_spanning_header <- function(x, columns = everything(), level = 1L) {
  check_ltsummary(x)
  check_scalar_integerish(level, min = 1)
  x <- update_table_styling(x)
  columns <- eval_select(substitute(columns), x$table_styling$header$column, env = parent.frame(),
                         meta = table_meta(x), arg = "columns")
  x <- append_styling(x, "footnote_spanning_header", styling_rows(
    columns, footnote = NA_character_, level = as.integer(level), text_interpret = "md",
    replace = TRUE, remove = TRUE
  ))
  add_call(x, "remove_footnote_spanning_header", match.call())
}
