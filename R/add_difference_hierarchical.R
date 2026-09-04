#' Add rate differences to a hierarchical table
#'
#' @description
#' `add_difference()` on a [tbl_hierarchical()] table adds a column with the
#' difference between the event rates of two `by` levels on every row of the
#' hierarchy: `levels[1]` minus `levels[2]`, formatted by `estimate_fun` and
#' placed in the `statistic` pattern. The column is headed "Rate Difference",
#' a footnote names the pair, and the overall row of `overall_row = TRUE`
#' stays blank. gtsummary computes the differences on its cards ARD;
#' ltsummary subtracts the rates stored when the table was built, so a table
#' sorted with [sort_hierarchical()] or filtered with [filter_hierarchical()]
#' works too.
#'
#' The table must be stratified by a `by` variable, and there is no method for
#' [tbl_hierarchical_count()] tables, as in gtsummary.
#'
#' @section Arguments:
#' * `x` (`tbl_hierarchical`)\cr A table created with [tbl_hierarchical()] and a
#'   `by` variable.
#' * `levels` (`vector`)\cr The two `by` levels to compare, the difference being
#'   `levels[1]` minus `levels[2]`. Required when `by` has more than two
#'   levels; with two levels it can flip the direction. Default is `NULL`, the
#'   two levels in their order.
#' * `statistic` (`string`)\cr The pattern of the new column, where `{estimate}`
#'   is the only element. Default is `"{estimate}%"`.
#' * `estimate_fun` (`function`)\cr Formats the difference. Default is
#'   `label_style_number(digits = 1, scale = 100)`.
#' * `...` Not used.
#'
#' @return The table with an `estimate` column.
#' @name add_difference_hierarchical
#' @family hierarchical tables
#' @seealso [add_difference()] for the differences of a summary table.
#' @examples
#' ae <- data.frame(
#'   id = c(1L, 1L, 1L, 2L, 2L, 3L, 5L, 5L, 6L),
#'   trt = c("A", "A", "A", "A", "A", "A", "B", "B", "B"),
#'   soc = c("Nervous", "Nervous", "Gastro", "Nervous", "Gastro",
#'           "Gastro", "Nervous", "Gastro", "Gastro"),
#'   term = c("Headache", "Headache", "Nausea", "Dizziness", "Nausea",
#'            "Vomiting", "Headache", "Nausea", "Nausea")
#' )
#' enrolled <- data.frame(id = 1:8, trt = rep(c("A", "B"), each = 4))
#' tbl <- tbl_hierarchical(ae, variables = c(soc, term), by = trt,
#'                         denominator = enrolled, id = id)
#'
#' # Example 1 ----------------------------------
#' add_difference(tbl)
#'
#' # Example 2 ----------------------------------
#' # the pair in the other order, shown as a proportion
#' add_difference(tbl, levels = c("B", "A"), statistic = "{estimate}",
#'                estimate_fun = label_style_sigfig(digits = 2))
NULL

#' @exportS3Method
#' @noRd
lts_add_difference.tbl_hierarchical <- function(x, levels = NULL, statistic = "{estimate}%",
                                                estimate_fun = label_style_number(digits = 1, scale = 100),
                                                ...) {
  updated_call_list <- c(x$call_list, list(add_difference = match.call()))
  check_string(statistic)
  check_function(estimate_fun)
  if ("add_difference" %in% names(x$call_list)) {
    abort("The `add_difference()` function has already been called and cannot be called again.")
  }
  by <- x$inputs$by
  if (is.null(by)) {
    abort(
      "Cannot run `add_difference()` when the table is not stratified by a `by` variable. ",
      "Rebuild the table with `tbl_hierarchical(by)`."
    )
  }
  by_levels <- x$df_by$by_chr
  if (is.null(levels)) {
    if (length(by_levels) != 2L) {
      abort(
        "The `by` variable \"", by, "\" must have exactly two levels to calculate a rate ",
        "difference without specifying `levels`. \"", by, "\" has ", length(by_levels),
        " levels: ", paste0("\"", by_levels, "\"", collapse = ", "),
        ". Specify `levels` to choose two."
      )
    }
    levels <- by_levels
  }
  if (length(levels) != 2L) {
    abort("The `levels` argument must be a length-two vector; it has length ", length(levels), ".")
  }
  if (anyNA(levels) || identical(as.character(levels[1]), as.character(levels[2]))) {
    abort("The `levels` argument must contain two distinct, non-missing values.")
  }
  levels <- as.character(levels)
  idx <- match(levels, by_levels)
  if (anyNA(idx)) {
    abort(
      "The `levels` value ", paste0("\"", levels[is.na(idx)], "\"", collapse = ", "), " for \"",
      by, "\" is not a valid level. Valid levels: ", paste0("\"", by_levels, "\"", collapse = ", "), "."
    )
  }
  cols <- x$df_by$by_col[idx]

  # the two columns' rates, matched to the body rows by their hierarchy key
  # (the overall row has no rate and stays blank)
  stats <- x$stats[[class(x)[1]]]
  body <- x$table_body
  gcols <- grep("^group[0-9]+(_level)?$", names(body), value = TRUE)
  body_key <- do.call(paste, c(body[c(gcols, "variable", "label")], list(sep = "\r")))
  stats_key <- do.call(paste, c(stats[c(gcols, "variable", "variable_level")], list(sep = "\r")))
  rate <- function(col) {
    sel <- stats$stat_name == "p" & stats$column == col
    stats$stat[sel][match(body_key, stats_key[sel])]
  }
  estimate <- rate(cols[1]) - rate(cols[2])
  estimate[body$variable == "..ard_hierarchical_overall.."] <- NA_real_
  formatted <- as.character(estimate_fun(estimate))
  cells <- vapply(formatted, function(f) glue_lite(statistic, list(estimate = f)), character(1),
                  USE.NAMES = FALSE)
  cells[is.na(estimate)] <- NA_character_

  x <- modify_table_body(x, function(body) {
    body$estimate <- cells
    body
  })
  x <- .modify_table_styling(
    x, "estimate", label = paste0("**", translate_string("Rate Difference"), "**"), hide = FALSE,
    footnote = paste0(translate_string("Difference"), ": ", levels[1], " - ", levels[2])
  )
  keep <- !is.na(estimate)
  results <- body[keep, c(gcols, "variable"), drop = FALSE]
  results$variable_level <- body$label[keep]
  results$column <- "estimate"
  results$stat_name <- "estimate"
  results$stat <- estimate[keep]
  results$stat_fmt <- cells[keep]
  rownames(results) <- NULL
  x$stats$add_difference <- results
  x$call_list <- updated_call_list
  x
}

#' @exportS3Method
#' @noRd
lts_add_difference.default <- function(x, ...) {
  abort(
    "`add_difference()` is available for `tbl_summary` and `tbl_hierarchical` tables, not ",
    class_label(x), "."
  )
}
