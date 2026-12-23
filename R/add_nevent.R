#' Add number of events to regression tables
#'
#' Adds a column with the number of events: on the label rows the events in
#' the model, on the level rows the events at each level. Available for
#' logistic and Poisson `glm` models and for `coxph` models, the models with
#' an event count.
#'
#' @param x (`tbl_regression`, `tbl_uvregression`)\cr A regression table.
#' @param location (`character`)\cr `"label"`, `"level"` or both. `"label"`
#'   puts the number of events in the model on the label rows, `"level"` puts
#'   each level's number of events on the level rows. Default is `"label"`.
#' @param ... Not used.
#'
#' @return The table with a `stat_nevent` column.
#' @family regression tables
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' glm(response ~ age + grade, trial, family = binomial) |>
#'   tbl_regression(exponentiate = TRUE) |>
#'   add_nevent()
#'
#' # Example 2 ----------------------------------
#' glm(response ~ age + grade, trial, family = binomial) |>
#'   tbl_regression(exponentiate = TRUE) |>
#'   add_n(location = "level") |>
#'   add_nevent(location = "level")
add_nevent <- function(x, location = "label", ...) {
  check_ltsummary(x)
  UseMethod("lts_add_nevent")
}

#' @exportS3Method
#' @noRd
lts_add_nevent.tbl_regression <- function(x, location = "label", ...) {
  updated_call_list <- c(x$call_list, list(add_nevent = match.call()))
  x <- add_regression_count(x, location, from = c(label = "N_event", level = "n_event"), column = "stat_nevent",
                            header = "**Event N**", what = "event N", before = "estimate")
  x$call_list <- updated_call_list
  x
}

#' @exportS3Method
#' @noRd
lts_add_nevent.tbl_uvregression <- lts_add_nevent.tbl_regression

#' @exportS3Method
#' @noRd
lts_add_nevent.default <- function(x, ...) {
  abort("`add_nevent()` is available for `tbl_regression` and `tbl_uvregression` tables, not ", class_label(x), ".")
}
