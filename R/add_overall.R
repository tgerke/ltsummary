#' Add an overall column
#'
#' Adds a column summarising every observation regardless of the `by` level
#' to a table built with `tbl_summary(by =)`. The column uses the same
#' statistics and digits as the rest of the table unless `statistic` or
#' `digits` are supplied.
#'
#' @param x (`tbl_summary`)\cr A table created with [tbl_summary()] with a
#'   `by` variable.
#' @param last (`scalar logical`)\cr Whether to place the overall column last
#'   (`TRUE`) or first among the statistic columns (`FALSE`, the default).
#' @param col_label (`string`)\cr Header of the new column; `{N}` is the
#'   total number of observations.
#' @param statistic,digits ([formula-list][syntax])\cr Overrides for the
#'   overall column only; see [tbl_summary()].
#' @param ... Not used.
#'
#' @return An ltsummary object with a `stat_0` column.
#' @family add statistics
#' @export
#' @examples
#' tbl_summary(trial, by = trt, include = c(age, grade)) |>
#'   add_overall()
#'
#' tbl_summary(trial, by = trt, include = c(age, grade)) |>
#'   add_overall(last = TRUE, col_label = "**All patients**  \nN = {N}")
add_overall <- function(x, last = FALSE, col_label = "**Overall**  \nN = {style_number(N)}",
                        statistic = NULL, digits = NULL, ...) {
  check_ltsummary(x)
  UseMethod("lts_add_overall")
}

#' @exportS3Method
#' @noRd
lts_add_overall.tbl_summary <- function(x, last = FALSE, col_label = "**Overall**  \nN = {style_number(N)}",
                                        statistic = NULL, digits = NULL, ...) {
  updated_call_list <- c(x$call_list, list(add_overall = match.call()))
  check_scalar_logical(last)
  check_string(col_label)
  if (missing(col_label)) {
    col_label <- paste0("**", translate_string("Overall"), "**  \nN = {style_number(N)}")
  }
  if (is.null(x$inputs$by)) {
    inform(
      "Cannot add an overall column with `add_overall()` when the original table is not ",
      "stratified with `tbl_summary(by)`. Returning table unaltered."
    )
    return(x)
  }
  args <- x$inputs
  args$by <- NULL
  if (!is.null(statistic)) args$statistic <- statistic
  if (!is.null(digits)) args$digits <- digits
  tbl_overall <- tbl_summary_impl(
    data = args$data, by = NULL, include = args$include, label = args$label,
    statistic = args$statistic, digits = args$digits, type = args$type, value = args$value,
    missing = args$missing, missing_text = args$missing_text, missing_stat = args$missing_stat,
    sort = args$sort, percent = args$percent, env = args$env %||% parent.frame(), call = NULL
  )
  x <- add_overall_merge(x, tbl_overall, last, col_label)
  x$call_list <- updated_call_list
  x
}

add_overall_merge <- function(x, tbl_overall, last, col_label) {
  keys <- c("row_type", "variable", "label")
  if (!identical(x$table_body[keys], tbl_overall$table_body[keys])) {
    abort(
      "An error occurred in `add_overall()`, and the overall statistic cannot be added. ",
      "Have variable labels changed since the original call to `tbl_summary()`?"
    )
  }
  x$stats$add_overall <- tbl_overall$stats$tbl_summary
  x$table_body$stat_0 <- tbl_overall$table_body$stat_0
  x <- update_table_styling(x)
  for (element in names(x$table_styling)) {
    el <- tbl_overall$table_styling[[element]]
    if (!is.data.frame(el) || !"column" %in% names(el)) next
    overall_rows <- el[el$column == "stat_0", , drop = FALSE]
    if (element == "header") {
      x$table_styling$header[x$table_styling$header$column == "stat_0", ] <- overall_rows
    } else {
      x <- append_styling(x, element, overall_rows)
    }
  }
  if (!last) {
    x <- modify_table_body(x, relocate_column, "stat_0", before = "stat_1")
  }
  modify_header(x, stat_0 = col_label)
}
