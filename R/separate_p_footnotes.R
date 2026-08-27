#' Create footnotes for individual p-values
#'
#' A table with p-values usually carries a single footnote listing every
#' statistical test that was used. `separate_p_footnotes()` replaces it with
#' individual footnotes that name the specific test behind each p-value.
#'
#' @param x (`tbl_summary`)\cr A summary table on which [add_p()] or
#'   [add_difference()] (one of the two, not both) has been run.
#'
#' @return An ltsummary object.
#' @family modify and format
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_summary(by = trt, include = c(age, grade)) |>
#'   add_p() |>
#'   separate_p_footnotes()
separate_p_footnotes <- function(x) {
  check_ltsummary(x)
  check_class(x, "tbl_summary", arg = "x")
  calling_fun <- intersect(names(x$call_list), c("add_p", "add_difference"))
  if (length(calling_fun) != 1L) {
    abort(
      "One (and only one) of `add_p()` and `add_difference()` needs to be run ",
      "before `separate_p_footnotes()`."
    )
  }
  x <- remove_footnote_header(x, columns = any_of(c("p.value", "estimate", "conf.low", "conf.high")))
  stats <- x$stats[[calling_fun]]
  methods <- stats[stats$stat_name == "method" & !is.na(stats$stat_fmt), , drop = FALSE]
  footnotes <- translate_string(methods$stat_fmt)
  names(footnotes) <- methods$variable
  header <- x$table_styling$header
  columns <- intersect(header$column[!header$hide], c("p.value", "estimate", "conf.low", "conf.high"))
  body <- x$table_body
  for (variable in intersect(stats::na.omit(unique(body$variable)), names(footnotes))) {
    for (column in columns) {
      cell <- body[[column]][body$variable %in% variable & body$row_type %in% "label"]
      if (length(cell) && !is.na(cell[1])) {
        x <- .modify_table_styling(
          x, column,
          rows = rows_predicate(bquote(variable %in% .(variable) & row_type %in% "label")),
          footnote = footnotes[[variable]]
        )
      }
    }
  }
  add_call(x, "separate_p_footnotes", match.call())
}
