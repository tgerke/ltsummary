#' Sort and filter by p-value
#'
#' `sort_p()` orders the variables of a table by their p-value, smallest
#' first; `filter_p()` keeps the variables whose p-value is at or below a
#' threshold. A variable's p-value is the smallest p-value among its rows, so
#' the rows of a variable stay together.
#'
#' @param x (`ltsummary`)\cr A table with a `p.value` column (or a `q.value`
#'   column when `q = TRUE`).
#' @param q (`scalar logical`)\cr Whether to use the q-value column added by
#'   [add_q()] rather than the p-value column. Default is `FALSE`.
#' @param t (`scalar numeric`)\cr Threshold for `filter_p()`. Default is
#'   `0.05`.
#'
#' @return The table, with its rows reordered or reduced.
#' @family modify and format
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_summary(by = trt, include = c(age, marker, grade, response)) |>
#'   add_p() |>
#'   sort_p()
#'
#' # Example 2 ----------------------------------
#' glm(response ~ age + grade + trt + marker, trial, family = binomial) |>
#'   tbl_regression(exponentiate = TRUE) |>
#'   add_global_p() |>
#'   filter_p(t = 0.5)
sort_p <- function(x, q = FALSE) {
  check_ltsummary(x)
  updated_call_list <- c(x$call_list, list(sort_p = match.call()))
  column <- p_or_q_column(x, q)
  x <- modify_table_body(x, function(body) {
    body[order(variable_min_p(body, column)), , drop = FALSE]
  })
  x$call_list <- updated_call_list
  x
}

#' @rdname sort_p
#' @export
filter_p <- function(x, q = FALSE, t = 0.05) {
  check_ltsummary(x)
  updated_call_list <- c(x$call_list, list(filter_p = match.call()))
  column <- p_or_q_column(x, q)
  if (!is.numeric(t) || length(t) != 1L || is.na(t)) {
    abort("The `t` argument must be a single number.")
  }
  x <- modify_table_body(x, function(body) {
    p <- variable_min_p(body, column)
    body[!is.na(p) & p <= t, , drop = FALSE]
  })
  x$call_list <- updated_call_list
  x
}

p_or_q_column <- function(x, q) {
  check_scalar_logical(q)
  column <- if (q) "q.value" else "p.value"
  if (!column %in% names(x$table_body)) {
    abort("There is no column named \"", column, "\" in `x$table_body`.")
  }
  column
}

# The smallest p-value of each row's variable (NA when a variable has none),
# keeping the rows of a variable together when sorting.
variable_min_p <- function(body, column) {
  p <- body[[column]]
  min_p <- tapply(p, body$variable, function(v) if (all(is.na(v))) NA_real_ else min(v, na.rm = TRUE))
  unname(min_p[body$variable])
}
