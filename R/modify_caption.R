#' Modify the caption and source notes
#'
#' The caption is shown as the table title. Source notes are unnumbered notes
#' below the table.
#'
#' @inheritParams modify_table_body
#' @inheritParams modify_header
#' @param caption (`string`)\cr Caption text; `{N}` is replaced by the number
#'   of observations.
#' @param source_note (`string`)\cr Source note text.
#' @param source_note_id (`integer`)\cr Ids of the source notes to remove, in
#'   the order they were added. `NULL` removes all of them.
#'
#' @return An ltsummary object.
#' @family modify and format
#' @name modify_caption
#' @examples
#' tbl_summary(trial, by = trt, include = c(age, grade)) |>
#'   modify_caption("**Table 1. Patient characteristics (N = {N})**") |>
#'   modify_source_note("Data are simulated.")
NULL

#' @rdname modify_caption
#' @export
modify_caption <- function(x, caption, text_interpret = c("md", "html", "none")) {
  check_ltsummary(x)
  check_string(caption)
  text_interpret <- arg_match(text_interpret, c("md", "html", "none"))
  x <- update_table_styling(x)
  if ("label" %in% x$table_styling$header$column) {
    caption <- evaluate_header_glue(x, list(label = caption))$label
  }
  x$table_styling$caption <- structure(caption, text_interpret = text_interpret)
  add_call(x, "modify_caption", match.call())
}

#' @rdname modify_caption
#' @export
modify_source_note <- function(x, source_note, text_interpret = c("md", "html", "none")) {
  check_ltsummary(x)
  check_string(source_note)
  text_interpret <- arg_match(text_interpret, c("md", "html", "none"))
  x <- append_styling(x, "source_note", data.frame(
    id = nrow(x$table_styling$source_note) + 1L, source_note = source_note,
    text_interpret = text_interpret, remove = FALSE, stringsAsFactors = FALSE
  ))
  add_call(x, "modify_source_note", match.call())
}

#' @rdname modify_caption
#' @export
remove_source_note <- function(x, source_note_id = NULL) {
  check_ltsummary(x)
  notes <- x$table_styling$source_note
  if (is.null(source_note_id)) {
    notes$remove <- TRUE
  } else {
    if (!is.numeric(source_note_id) || !all(source_note_id %in% notes$id)) {
      abort(
        "The `source_note_id` argument must be one or more of ",
        paste(notes$id, collapse = ", "), ", or `NULL` to remove all source notes."
      )
    }
    notes$remove[notes$id %in% source_note_id] <- TRUE
  }
  x$table_styling$source_note <- notes
  add_call(x, "remove_source_note", match.call())
}
