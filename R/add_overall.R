#' Add overall column
#'
#' Adds a column with overall summary statistics to a table created by
#' `tbl_summary(by =)`, `tbl_continuous(by =)`, `tbl_custom_summary(by =)`,
#' `tbl_hierarchical(by =)` or `tbl_hierarchical_count(by =)`, summarizing
#' every observation regardless of its `by` level. The column uses the
#' statistics and digits of the rest of the table unless `statistic` or
#' `digits` say otherwise. On a `tbl_hierarchical_count()` table without a
#' denominator the default header is plain `"**Overall**"`.
#'
#' On a [tbl_rift()] table the column shows the descriptive rows of the
#' design over every level of the exposure, and the comparative rows stay
#' empty. The default header is `"**Overall**"`, and `statistic` and `digits`
#' do not apply.
#'
#' @param x (`tbl_summary`, `tbl_continuous`, `tbl_custom_summary`,
#'   `tbl_hierarchical`, `tbl_hierarchical_count`, `tbl_rift`)\cr A table with
#'   a `by` variable, or a results table with an `exposure`.
#' @param last (`scalar logical`)\cr Whether to display the overall column
#'   last in the table. Default is `FALSE`, which displays it first.
#' @param col_label (`string`)\cr The column header. Default is
#'   `"**Overall**  \nN = {style_number(N)}"`, where `{N}` is the total
#'   number of observations.
#' @param statistic ([formula-list][syntax])\cr Overrides the `statistic`
#'   argument of the original `tbl_summary()` call for the overall column
#'   only. Default is `NULL`.
#' @param digits ([formula-list][syntax])\cr Overrides the `digits` argument
#'   of the original `tbl_summary()` call for the overall column only. Default
#'   is `NULL`.
#' @param ... Not used.
#'
#' @return A table of class `c("tbl_summary", "ltsummary")` with a `stat_0`
#'   column.
#' @family add statistics
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_summary(include = c(age, grade), by = trt) |>
#'   add_overall()
#'
#' # Example 2 ----------------------------------
#' # different statistics in the overall column, placed last
#' trial |>
#'   tbl_summary(
#'     include = grade,
#'     by = trt,
#'     percent = "row",
#'     statistic = ~"{p}%",
#'     digits = ~1
#'   ) |>
#'   add_overall(
#'     last = TRUE,
#'     statistic = ~"{p}% (n={n})",
#'     digits = ~c(1, 0)
#'   )
#'
#' # Example 3 ----------------------------------
#' # a custom header for the overall column
#' trial |>
#'   tbl_summary(include = c(age, response), by = trt) |>
#'   add_overall(col_label = "**All patients**  \nN = {N}")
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
    col_label <- theme_element(
      "add_overall.tbl_summary-arg:col_label",
      paste0("**", translate_string("Overall"), "**  \nN = {style_number(N)}")
    )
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
  x$stats$add_overall <- tbl_overall$stats$tbl_summary %||% tbl_overall$stats$tbl_continuous %||%
    tbl_overall$stats$tbl_custom_summary %||% tbl_overall$stats$tbl_hierarchical %||%
    tbl_overall$stats$tbl_hierarchical_count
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

#' @exportS3Method
#' @noRd
lts_add_overall.tbl_hierarchical <- function(x, last = FALSE,
                                             col_label = "**Overall**  \nN = {style_number(N)}",
                                             statistic = NULL, digits = NULL, ...) {
  updated_call_list <- c(x$call_list, list(add_overall = match.call()))
  check_scalar_logical(last)
  if (missing(col_label)) {
    col_label <- theme_element(
      "add_overall.tbl_summary-arg:col_label",
      paste0("**", translate_string("Overall"), "**  \nN = {style_number(N)}")
    )
  }
  check_string(col_label)
  if (is.null(x$inputs$by)) {
    inform(
      "Cannot add an overall column with `add_overall()` when the original table is not ",
      "stratified with `tbl_hierarchical(by)`. Returning table unaltered."
    )
    return(x)
  }
  x <- add_overall_hierarchical(x, last, col_label, statistic, digits, "tbl_hierarchical")
  x$call_list <- updated_call_list
  x
}

# the count method's default depends on the denominator and bypasses the
# theme element, as upstream's does
#' @exportS3Method
#' @noRd
lts_add_overall.tbl_hierarchical_count <- function(x, last = FALSE,
                                                   col_label = if (is.null(x$inputs$denominator)) {
                                                     "**Overall**"
                                                   } else {
                                                     "**Overall**  \nN = {style_number(N)}"
                                                   },
                                                   statistic = NULL, digits = NULL, ...) {
  updated_call_list <- c(x$call_list, list(add_overall = match.call()))
  check_scalar_logical(last)
  check_string(col_label)
  if (is.null(x$inputs$by)) {
    inform(
      "Cannot add an overall column with `add_overall()` when the original table is not ",
      "stratified with `tbl_hierarchical_count(by)`. Returning table unaltered."
    )
    return(x)
  }
  x <- add_overall_hierarchical(x, last, col_label, statistic, digits, "tbl_hierarchical_count")
  x$call_list <- updated_call_list
  x
}

add_overall_hierarchical <- function(x, last, col_label, statistic, digits, calling_fun) {
  args <- x$inputs
  if (!is.null(statistic)) args$statistic <- statistic
  if (!is.null(digits)) args$digits <- digits
  tbl_overall <- tbl_hierarchical_impl(
    data = args$data, variables = args$variables, by = character(0),
    id = args$id %||% character(0), denominator = args$denominator,
    include = args$include, statistic = args$statistic, overall_row = args$overall_row,
    label = args$label, digits = args$digits, env = parent.frame(), call = NULL,
    calling_fun = calling_fun
  )
  add_overall_merge(x, tbl_overall, last, col_label)
}
