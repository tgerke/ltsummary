#' Modify table caption
#'
#' The caption is shown as the title above the table. `{N}` in the text is
#' replaced by the number of observations.
#'
#' @param x (`ltsummary`)\cr An ltsummary object.
#' @param caption (`string`)\cr The caption text. `{N}` is replaced by the
#'   number of observations in the table.
#' @inheritParams modify_header
#'
#' @return An ltsummary object.
#' @family modify and format
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_summary(by = trt, include = c(marker, stage)) |>
#'   modify_caption(caption = "**Baseline Characteristics** N = {N}")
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

#' Modify source note
#'
#' @description
#' Add and remove source notes. Source notes are like footnotes, except that
#' they are not linked to a cell in the table and carry no marker. They are
#' printed below the footnotes, after the abbreviations note.
#'
#' @param x (`ltsummary`)\cr An ltsummary object.
#' @param source_note (`string`)\cr A string to add as a source note.
#' @param source_note_id (`integer`)\cr The ids of the source notes to
#'   remove. Source notes are numbered in the order they were added. Default
#'   is `NULL`, which removes all source notes.
#' @inheritParams modify_header
#'
#' @return An ltsummary object.
#' @name modify_source_note
#' @family modify and format
#' @seealso [modify_footnote_header()] for numbered footnotes and
#'   [modify_abbreviation()] for the abbreviations note; the
#'   [modifier functions article](https://tgerke.github.io/ltsummary/articles/modify-functions.html)
#'   compares the three.
#' @examples
#' # Example 1 ----------------------------------
#' tbl <- tbl_summary(trial, include = c(marker, grade), missing = "no") |>
#'   modify_source_note("Results as of June 26, 2015")
#' tbl
#'
#' # Example 2 ----------------------------------
#' remove_source_note(tbl, source_note_id = 1)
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

#' @rdname modify_source_note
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
