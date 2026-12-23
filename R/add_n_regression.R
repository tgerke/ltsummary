#' Add N to regression tables
#'
#' Adds a column with the number of observations in each model, on the
#' label rows, and the number of observations in each level, on the level
#' rows. The observation counts come from the model matrix: a level's N is
#' the number of observations at that level.
#'
#' @section Arguments:
#' * `x` (`tbl_regression`, `tbl_uvregression`)\cr A regression table.
#' * `location` (`character`)\cr `"label"`, `"level"` or both. `"label"`
#'   puts the model's N on the label rows, `"level"` puts each level's N on
#'   the level rows. Default is `"label"`.
#' * `...` Not used.
#'
#' @return The table with a `stat_n` column.
#' @family regression tables
#' @name add_n_regression
#' @examples
#' # Example 1 ----------------------------------
#' glm(response ~ age + grade, trial, family = binomial) |>
#'   tbl_regression(exponentiate = TRUE) |>
#'   add_n(location = "level")
#'
#' # Example 2 ----------------------------------
#' trial |>
#'   tbl_uvregression(
#'     y = age,
#'     include = c(marker, grade),
#'     method = lm,
#'     hide_n = TRUE
#'   ) |>
#'   add_n(location = c("label", "level"))
NULL

#' @exportS3Method
#' @noRd
lts_add_n.tbl_regression <- function(x, location = "label", ...) {
  updated_call_list <- c(x$call_list, list(add_n = match.call()))
  x <- add_regression_count(x, location, from = c(label = "N_obs", level = "n_obs"), column = "stat_n",
                            header = "**N**", what = "N", after = "label")
  x$call_list <- updated_call_list
  x
}

#' @exportS3Method
#' @noRd
lts_add_n.tbl_uvregression <- lts_add_n.tbl_regression

# Shared by add_n() and add_nevent(): a count column placed next to the
# label (N) or before the estimate (events), filled from the label-row and
# level-row counts the tidier recorded.
add_regression_count <- function(x, location, from, column, header, what, after = NULL, before = NULL) {
  check_character(location, arg = "location")
  if (!all(location %in% c("label", "level")) || !length(location)) {
    abort("The `location` argument must be one or both of \"label\" and \"level\".")
  }
  body <- x$table_body
  if ("level" %in% location && !from[["level"]] %in% names(body)) {
    abort("Reporting ", what, " on level rows is not available for this model type.")
  }
  if ("label" %in% location && !from[["label"]] %in% names(body)) {
    abort("Reporting ", what, " on label rows is not available for this model type.")
  }
  count <- rep(NA_real_, nrow(body))
  if (from[["label"]] %in% names(body)) {
    count <- ifelse(body$row_type == "label", body[[from[["label"]]]], count)
  }
  if (from[["level"]] %in% names(body)) {
    count <- ifelse(body$row_type == "level", body[[from[["level"]]]], count)
  }
  if (!"level" %in% location) count[body$row_type == "level"] <- NA_real_
  if (!"label" %in% location) {
    count[body$row_type == "label" & body$var_type %in% c("categorical", "dichotomous")] <- NA_real_
  }
  body[[column]] <- count
  body <- relocate_column(body, column, after = after, before = before)
  x$table_body <- body
  x <- update_table_styling(x)
  x <- .modify_table_styling(x, column, label = header, hide = FALSE, fmt_fun = label_style_number())
  fill_header_stats(x)
}
