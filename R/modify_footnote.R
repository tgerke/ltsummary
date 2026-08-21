#' Modify footnotes
#'
#' Add or remove footnotes on column headers, body cells, or spanning headers.
#' Footnotes are numbered in the order they appear in the table. By default a
#' new footnote replaces any footnote already attached to the same location;
#' use `replace = FALSE` to add a second one.
#'
#' @inheritParams modify_table_body
#' @inheritParams modify_header
#' @param footnote (`string`)\cr Footnote text. The header statistics `{N}`,
#'   `{n}`, `{p}` and `{level}` of the column can be inserted in braces.
#' @param columns ([selector][selectors])\cr Columns to attach the footnote
#'   to.
#' @param rows (predicate)\cr Expression selecting rows of `x$table_body`,
#'   e.g. `variable == "age"`. For `remove_footnote_body()` the default
#'   `TRUE` selects every row.
#' @param replace (`scalar logical`)\cr Whether the footnote replaces existing
#'   footnotes at the same location.
#' @param level (`integer`)\cr Level of the spanning header.
#'
#' @return An ltsummary object.
#' @family modify and format
#' @name modify_footnote
#' @examples
#' tbl <- tbl_summary(trial, by = trt, include = c(age, grade))
#'
#' tbl |>
#'   modify_footnote_header("Statistics shown as median (IQR) or n (%)", columns = all_stat_cols()) |>
#'   modify_footnote_body("Age is rounded to whole years", columns = label, rows = variable == "age")
#'
#' tbl |> remove_footnote_header(columns = all_stat_cols())
NULL

#' @rdname modify_footnote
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

#' @rdname modify_footnote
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

#' @rdname modify_footnote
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
  footnotes <- evaluate_header_glue(x, rep_named(columns, list(footnote)))
  x <- append_styling(x, "footnote_spanning_header", styling_rows(
    columns, footnote = unlist(footnotes), level = as.integer(level),
    text_interpret = text_interpret, replace = replace, remove = FALSE
  ))
  add_call(x, "modify_footnote_spanning_header", match.call())
}

#' @rdname modify_footnote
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

#' @rdname modify_footnote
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

#' @rdname modify_footnote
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
