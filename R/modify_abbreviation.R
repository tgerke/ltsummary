#' Modify abbreviations
#'
#' All abbreviations are collected, de-duplicated and sorted when the table is
#' printed, and shown as one note below the table, e.g.
#' "Abbreviations: CI = Confidence Interval, IQR = Interquartile Range". The
#' note is `paste0(prefix, sep1, paste(abbreviations, collapse = sep2))`, and
#' the prefix and separators persist across calls: a later call changes only
#' the values it passes.
#'
#' @inheritParams modify_header
#' @param abbreviation (`character`)\cr One or more abbreviations, each a
#'   string such as `"IQR = Interquartile Range"`. In `remove_abbreviation()`,
#'   the default `NULL` removes every abbreviation.
#' @param prefix (`character`)\cr Two strings, the leading text for one
#'   abbreviation and for several, e.g. `c("Key", "Keys")`; `c("", "")` drops
#'   the leading text together with `sep1`. Default is `NULL`, which uses the
#'   theme element `"modify_abbreviation-arg:prefix"`, or else
#'   `"Abbreviation"` and `"Abbreviations"` in the theme's language. A prefix
#'   passed here or set in the theme is used as is, not translated.
#' @param sep1 (`string`)\cr Separator between the prefix and the list.
#'   Default is `NULL`, which uses the theme element
#'   `"modify_abbreviation-arg:sep1"`, or else `": "`.
#' @param sep2 (`string`)\cr Separator between abbreviations. Default is
#'   `NULL`, which uses the theme element `"modify_abbreviation-arg:sep2"`, or
#'   else `", "`.
#'
#' @return An ltsummary object.
#' @family modify and format
#' @name modify_abbreviation
#' @seealso [modify_footnote_header()] and [modify_source_note()]; the
#'   [modifier functions article](https://tgerke.github.io/ltsummary/articles/modify-functions.html)
#'   compares footnotes, source notes and abbreviations.
#' @examples
#' # Example 1 ----------------------------------
#' tbl <- trial |>
#'   tbl_summary(by = trt, include = age, type = age ~ "continuous2") |>
#'   modify_table_body(function(body) {
#'     body$label <- sub("Q1, Q3", "IQR", body$label, fixed = TRUE)
#'     body
#'   }) |>
#'   modify_abbreviation("IQR = Interquartile Range")
#' tbl
#'
#' # Example 2 ----------------------------------
#' # remove it again
#' remove_abbreviation(tbl, "IQR = Interquartile Range")
#'
#' # Example 3 ----------------------------------
#' # several abbreviations, with a custom prefix and separator
#' trial |>
#'   tbl_summary(by = trt, include = age, type = age ~ "continuous2") |>
#'   modify_abbreviation(
#'     c("Q1 = First Quartile", "Q3 = Third Quartile"),
#'     prefix = c("Key", "Keys"), sep2 = "; "
#'   )
NULL

#' @rdname modify_abbreviation
#' @export
modify_abbreviation <- function(x, abbreviation, text_interpret = c("md", "html", "none"),
                                prefix = NULL, sep1 = NULL, sep2 = NULL) {
  check_ltsummary(x)
  check_character(abbreviation)
  if (!is.null(prefix) && (!is.character(prefix) || length(prefix) != 2L || anyNA(prefix))) {
    abort("The `prefix` argument must be a character vector of length 2.")
  }
  check_string(sep1, allow_null = TRUE)
  check_string(sep2, allow_null = TRUE)
  text_interpret <- arg_match(text_interpret, c("md", "html", "none"))
  x <- append_styling(x, "abbreviation", data.frame(
    column = NA_character_, abbreviation = abbreviation, text_interpret = text_interpret,
    stringsAsFactors = FALSE
  ))
  fmt <- x$table_styling$abbreviation_format %||% list()
  if (!is.null(prefix)) fmt$prefix <- prefix
  if (!is.null(sep1)) fmt$sep1 <- sep1
  if (!is.null(sep2)) fmt$sep2 <- sep2
  x$table_styling$abbreviation_format <- fmt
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

# The note's text: the prefix and separators come from modify_abbreviation(),
# then the theme, then the defaults, and only the default prefix is
# translated. An empty prefix drops sep1 as well (the rules of gtsummary
# 2.6.1's .assemble_abbreviation_source_note()).
abbreviation_note <- function(ab, fmt = NULL) {
  fmt <- fmt %||% list()
  sep1 <- fmt$sep1 %||% theme_element("modify_abbreviation-arg:sep1", ": ")
  sep2 <- fmt$sep2 %||% theme_element("modify_abbreviation-arg:sep2", ", ")
  prefix <- fmt$prefix %||% theme_element("modify_abbreviation-arg:prefix")
  several <- nrow(ab) > 1L
  label <- if (is.null(prefix)) {
    translate_string(if (several) "Abbreviations" else "Abbreviation")
  } else {
    prefix[[if (several) 2L else 1L]]
  }
  joined <- paste(ab$abbreviation, collapse = sep2)
  if (nzchar(label)) paste0(label, sep1, joined) else joined
}
