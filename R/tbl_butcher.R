#' Butcher table
#'
#' A table object carries the data and statistics it was built from, so it can
#' become large. `tbl_butcher()` removes every element except those required to
#' print the table. Functions that add information or modify the table, such as
#' [add_global_p()], no longer run on the butchered object; most
#' [inline_text()] calls continue to work.
#'
#' @param x (`ltsummary`)\cr An ltsummary object.
#' @param include (`character`)\cr Names of additional elements to retain in
#'   the object. `c("table_body", "table_styling")` is always retained.
#'
#' @return An ltsummary object.
#' @family advanced modifiers
#' @export
#' @examples
#' tbl_large <- tbl_uvregression(trial, y = age, method = lm)
#' tbl_butchered <- tbl_butcher(tbl_large)
#'
#' # size comparison
#' object.size(tbl_large) |> format(units = "Kb")
#' object.size(tbl_butchered) |> format(units = "Kb")
tbl_butcher <- function(x, include = c("table_body", "table_styling")) {
  check_ltsummary(x)
  check_character(include)
  include <- unique(union(c("table_body", "table_styling"), include))
  extra <- setdiff(include, names(x))
  if (length(extra)) {
    abort(
      "The `include` argument must be one of ",
      paste0("\"", names(x), "\"", collapse = ", "),
      ", not ", paste0("\"", extra, "\"", collapse = ", "), "."
    )
  }
  for (element in setdiff(names(x), include)) {
    x[[element]] <- NULL
  }
  x
}
