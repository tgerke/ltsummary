#' Modify abbreviations
#'
#' Abbreviations are collected, de-duplicated, sorted, and shown as a single
#' note below the table, e.g. "Abbreviations: CI = Confidence Interval,
#' IQR = Interquartile Range".
#'
#' @inheritParams modify_table_body
#' @inheritParams modify_header
#' @param abbreviation (`character`)\cr One or more abbreviations, e.g.
#'   `"IQR = Interquartile Range"`. For `remove_abbreviation()`, `NULL`
#'   removes every abbreviation.
#' @param prefix (`string`)\cr Text before the list of abbreviations. Defaults
#'   to "Abbreviation" or "Abbreviations", depending on how many there are.
#' @param sep1 (`string`)\cr Separator between the prefix and the list.
#' @param sep2 (`string`)\cr Separator between abbreviations.
#'
#' @return An ltsummary object.
#' @family modify and format
#' @name modify_abbreviation
#' @examples
#' tbl_summary(trial, include = c(age, grade)) |>
#'   modify_abbreviation(c("IQR = Interquartile Range", "Q1 = First Quartile"))
NULL

#' @rdname modify_abbreviation
#' @export
modify_abbreviation <- function(x, abbreviation, text_interpret = c("md", "html", "none"),
                                prefix = NULL, sep1 = ": ", sep2 = ", ") {
  check_ltsummary(x)
  check_character(abbreviation)
  check_string(prefix, allow_null = TRUE)
  check_string(sep1)
  check_string(sep2)
  text_interpret <- arg_match(text_interpret, c("md", "html", "none"))
  x <- append_styling(x, "abbreviation", data.frame(
    column = NA_character_, abbreviation = abbreviation, text_interpret = text_interpret,
    stringsAsFactors = FALSE
  ))
  x$table_styling$abbreviation_format <- list(prefix = prefix, sep1 = sep1, sep2 = sep2)
  add_call(x, "modify_abbreviation", match.call())
}

#' @rdname modify_abbreviation
#' @export
remove_abbreviation <- function(x, abbreviation = NULL) {
  check_ltsummary(x)
  check_character(abbreviation, allow_null = TRUE)
  current <- x$table_styling$abbreviation
  if (is.null(abbreviation)) {
    x$table_styling$abbreviation <- current[0, , drop = FALSE]
    return(add_call(x, "remove_abbreviation", match.call()))
  }
  if (!nrow(current)) {
    abort("There are no abbreviations to remove.")
  }
  unknown <- setdiff(abbreviation, current$abbreviation)
  if (length(unknown)) {
    abort(
      "The `abbreviation` argument must be one of ",
      paste0("\"", unique(current$abbreviation), "\"", collapse = ", "), "."
    )
  }
  x$table_styling$abbreviation <- current[!current$abbreviation %in% abbreviation, , drop = FALSE]
  rownames(x$table_styling$abbreviation) <- NULL
  add_call(x, "remove_abbreviation", match.call())
}
