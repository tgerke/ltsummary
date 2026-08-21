#' Formula-list syntax
#'
#' Several arguments take a *formula list*: a way to give a different value to
#' each variable. The left-hand side of each formula selects variables and the
#' right-hand side is the value. Variables can be selected by name, with a
#' character vector, or with a [selector][selectors] such as
#' `all_continuous()`.
#'
#' @section Forms:
#' - A single formula: `label = age ~ "Age, years"`.
#' - A list of formulas: `label = list(age ~ "Age", grade ~ "Tumor Grade")`.
#' - A named list: `label = list(age = "Age", grade = "Tumor Grade")`.
#' - Mixed: `statistic = list(all_continuous() ~ "{mean} ({sd})", grade ~ "{n}")`.
#'
#' When a variable is selected more than once the last value wins, so
#' `list(all_continuous() ~ 1, age ~ 2)` gives `age` two decimal places and
#' every other continuous variable one.
#'
#' @section Selecting variables and columns:
#' The selection language is a base-R implementation of the common tidyselect
#' forms: bare names (`age`), strings (`"age"`), `c(age, grade)`, exclusion
#' with `-` (`-c(trt, death)`), ranges (`age:grade`), character vectors held in
#' a variable, and the helpers `everything()`, `all_of()`, `any_of()`,
#' `starts_with()`, `ends_with()`, `contains()`, `matches()`, `where()` and
#' `last_col()`. Boolean operators (`!`, `&`, `|`) are not supported.
#'
#' @name syntax
#' @family selectors
#' @examples
#' tbl_summary(
#'   trial,
#'   include = c(age, marker, grade),
#'   statistic = list(all_continuous() ~ "{mean} ({sd})", grade ~ "{n} / {N}"),
#'   digits = list(all_continuous() ~ 1, marker ~ 2),
#'   label = list(age = "Age, years")
#' )
NULL
