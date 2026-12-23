#' Add significance stars
#'
#' Adds stars next to the estimates, or the p-values, whose p-value falls
#' below the `thresholds`, one star per threshold passed, with a footnote
#' giving the thresholds, and hides the columns the stars stand in for. On a
#' regression table the default pattern is `"{estimate}{stars}"` and the
#' p-value column is hidden; on other tables it is `"{p.value}{stars}"` and
#' the p-values stay.
#'
#' @param x (`ltsummary`)\cr A table with a `p.value` column.
#' @param pattern (`string`)\cr A glue pattern over the table's columns and
#'   `{stars}`, shown in the first column it names, which also gets the
#'   footnote. Default is `"{estimate}{stars}"` for regression tables and
#'   `"{p.value}{stars}"` otherwise. Other common patterns are
#'   `"{estimate}{stars} ({conf.low}, {conf.high})"` and
#'   `"{estimate} ({conf.low} to {conf.high}){stars}"`.
#' @param thresholds (`numeric`)\cr The p-value thresholds, between 0 and 1.
#'   Default is `c(0.001, 0.01, 0.05)`.
#' @param hide_ci (`scalar logical`)\cr Whether to hide the confidence
#'   interval. Default is `TRUE`.
#' @param hide_p (`scalar logical`)\cr Whether to hide the p-value. Default
#'   is `TRUE` for regression tables and `FALSE` otherwise.
#' @param hide_se (`scalar logical`)\cr Whether to hide the standard error.
#'   Default is `FALSE`, which shows it on a regression table.
#'
#' @return The table with a hidden `stars` column and `pattern` merged into
#'   the first column it names.
#' @family regression tables
#' @seealso [modify_column_merge()], which the pattern goes through, and
#'   [theme_ltsummary_journal()], whose `"qjecon"` theme is built on this
#'   function.
#' @export
#' @examples
#' tbl <- glm(death ~ age + stage, trial, family = binomial) |>
#'   tbl_regression(exponentiate = TRUE)
#'
#' # Example 1 ----------------------------------
#' # stars on the estimates, with the interval and the p-value kept
#' tbl |>
#'   add_significance_stars(hide_ci = FALSE, hide_p = FALSE)
#'
#' # Example 2 ----------------------------------
#' # the estimate, its interval and the stars in one column
#' tbl |>
#'   add_significance_stars(
#'     pattern = "{estimate} ({conf.low}, {conf.high}){stars}",
#'     hide_ci = TRUE, hide_se = TRUE
#'   ) |>
#'   modify_header(estimate = "**OR (95% CI)**") |>
#'   modify_abbreviation("CI = Confidence Interval")
#'
#' # Example 3 ----------------------------------
#' # stars on the p-values of a summary table
#' trial |>
#'   tbl_summary(by = stage, include = c(age, death), missing = "no") |>
#'   add_p() |>
#'   add_significance_stars()
add_significance_stars <- function(x,
                                   pattern = ifelse(
                                     inherits(x, c("tbl_regression", "tbl_uvregression")),
                                     "{estimate}{stars}",
                                     "{p.value}{stars}"
                                   ),
                                   thresholds = c(0.001, 0.01, 0.05),
                                   hide_ci = TRUE,
                                   hide_p = inherits(x, c("tbl_regression", "tbl_uvregression")),
                                   hide_se = FALSE) {
  check_ltsummary(x)
  updated_call_list <- c(x$call_list, list(add_significance_stars = match.call()))
  check_string(pattern)
  if (!is.numeric(thresholds) || !length(thresholds) || anyNA(thresholds) ||
      any(thresholds < 0 | thresholds > 1)) {
    abort("The `thresholds` argument must be a numeric vector of values between 0 and 1.")
  }
  check_scalar_logical(hide_ci)
  check_scalar_logical(hide_p)
  check_scalar_logical(hide_se)
  if (!"p.value" %in% names(x$table_body)) {
    abort("There is no p-value column in the table and significance stars cannot be placed.")
  }
  pattern_cols <- extract_braces(pattern)[[1]]
  if (!length(pattern_cols)) {
    abort("The `pattern` argument must be a string using glue syntax to select columns.")
  }
  if (!"stars" %in% pattern_cols) {
    inform("The `pattern` argument does not contain \"{stars}\" column, and no stars will be added.")
  }
  thresholds <- sort(unique(thresholds), decreasing = TRUE)

  # one star per threshold the p-value falls below, none for a missing one
  x <- modify_table_body(x, function(body) {
    body$stars <- vapply(body$p.value, function(p) {
      if (is.na(p)) "" else strrep("*", sum(p < thresholds))
    }, character(1))
    body
  })
  # the thresholds, verbatim so the asterisks are not read as emphasis
  if (pattern_cols[1] %in% x$table_styling$header$column) {
    x <- append_styling(x, "footnote_header", styling_rows(
      pattern_cols[1],
      footnote = paste(paste0(strrep("*", seq_along(thresholds)), "p<", thresholds), collapse = "; "),
      text_interpret = "none", replace = FALSE, remove = FALSE
    ))
  }
  hide <- c(conf.low = hide_ci, p.value = hide_p, std.error = hide_se)
  for (col in intersect(names(hide), names(x$table_body))) {
    x <- .modify_table_styling(x, col, hide = hide[[col]])
  }
  unknown <- setdiff(pattern_cols, names(x$table_body))
  if (length(unknown)) {
    abort_missing_columns(unknown, names(x$table_body), "pattern")
  }
  x <- .remove_column_merge(x, pattern_cols)
  x <- .modify_table_styling(
    x, pattern_cols[1], rows = rows_predicate(quote(!is.na(p.value))), cols_merge_pattern = pattern
  )
  x <- fill_header_stats(x)
  x$call_list <- updated_call_list
  x
}
