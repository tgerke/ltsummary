#' Add differences between groups
#'
#' Adds the difference between the two groups of a table created with
#' `tbl_summary(by =)`, with its confidence interval and a p-value when the
#' method provides one: the difference in means for continuous variables,
#' the difference in proportions for dichotomous variables, and the
#' standardized mean difference for categorical variables.
#'
#' On a [tbl_hierarchical()] table, `add_difference()` adds the difference
#' between the event rates of two `by` levels instead; see
#' [add_difference_hierarchical].
#'
#' @param x (`tbl_summary`)\cr A table created with [tbl_summary()] with a
#'   `by` variable: two levels, or more when `levels` names the two compared.
#' @param test ([formula-list][syntax])\cr The method for each variable,
#'   e.g. `list(all_continuous() ~ "t.test", all_dichotomous() ~ "prop.test", all_categorical(FALSE) ~ "smd")`.
#'   See the section below for the defaults and [?tests][tests] for the
#'   available methods and how to write your own.
#' @param adj.vars ([selector][select_helpers])\cr Variables to adjust for
#'   in an ANCOVA. With `adj.vars`, the default method for continuous
#'   variables is `"ancova"` and the estimate is headed "Adjusted
#'   Difference". Default is `NULL`.
#' @param conf.level (`scalar numeric`)\cr Confidence level of the interval.
#'   Default is `0.95`.
#' @param levels (`vector`)\cr The two `by` levels to compare, the difference
#'   being `levels[1]` minus `levels[2]`. Required when `by` has more than two
#'   levels; with two levels it can flip the direction. Default is `NULL`,
#'   the two levels in their order.
#' @param estimate_fun ([formula-list][syntax])\cr Functions that format the
#'   difference and its confidence limits, per variable. The default formats
#'   differences in proportions as percentages and everything else with
#'   [label_style_sigfig()]. A single function is not accepted; use a
#'   formula, e.g. `estimate_fun = everything() ~ label_style_number(digits = 2)`.
#' @param include ([selector][select_helpers])\cr Variables to compute a
#'   difference for. Default is `everything()`.
#' @inheritParams add_p
#'
#' @section test argument:
#' The default method depends on the summary type of the variable:
#' - `"t.test"` for continuous variables, or `"ancova"` when `adj.vars` is
#'   given;
#' - `"prop.test"` for dichotomous variables;
#' - `"smd"` for categorical variables.
#'
#' There is no default for paired data. When `group` is specified, name the
#' method for every variable, e.g. `test = everything() ~ "paired.t.test"`.
#' See [?tests][tests] for the methods available in `add_difference()` and
#' what each computes.
#'
#' @return A table of class `c("tbl_summary", "ltsummary")` with `estimate`,
#'   `conf.low` and `p.value` columns; `conf.low` shows the merged interval.
#'   The other statistics the method returns (`std.error`, `statistic`,
#'   `parameter`, `conf.high`) are stored as hidden columns.
#' @family add statistics
#' @seealso [add_p()] for p-values alone, [add_ci()] for an interval around
#'   each statistic, [tests] for the methods.
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_summary(
#'     by = trt,
#'     include = c(age, marker, response, death),
#'     statistic = list(
#'       all_continuous() ~ "{mean} ({sd})",
#'       all_dichotomous() ~ "{p}%"
#'     ),
#'     missing = "no"
#'   ) |>
#'   add_n() |>
#'   add_difference()
#'
#' # Example 2 ----------------------------------
#' # ANCOVA adjusted for grade and stage
#' trial |>
#'   tbl_summary(
#'     by = trt,
#'     include = c(age, marker),
#'     statistic = list(all_continuous() ~ "{mean} ({sd})"),
#'     missing = "no"
#'   ) |>
#'   add_n() |>
#'   add_difference(adj.vars = c(grade, stage))
#'
#' # Example 3 ----------------------------------
#' # the Hodges-Lehmann difference in location, and a standardized mean
#' # difference for a dichotomous variable
#' trial |>
#'   tbl_summary(by = trt, include = c(age, marker, response), missing = "no") |>
#'   add_difference(
#'     test = list(all_continuous() ~ "wilcox.test", response ~ "smd"),
#'     estimate_fun = all_continuous() ~ label_style_number(digits = 2),
#'     conf.level = 0.9
#'   )
#'
#' # Example 4 ----------------------------------
#' # two of three groups, in the order given
#' trial |>
#'   tbl_summary(
#'     by = grade,
#'     include = c(age, marker),
#'     statistic = all_continuous() ~ "{mean} ({sd})",
#'     missing = "no"
#'   ) |>
#'   add_difference(levels = c("I", "III"))
#'
#' # Example 5 ----------------------------------
#' # Cohen's d as an effect size, which comes with an interval and no p-value
#' trial |>
#'   tbl_summary(
#'     by = trt,
#'     include = c(age, marker),
#'     statistic = all_continuous() ~ "{mean} ({sd})",
#'     missing = "no"
#'   ) |>
#'   add_difference(test = all_continuous() ~ "cohens_d") |>
#'   modify_header(estimate = "**Cohen's d**")
add_difference <- function(x,
                           test = NULL,
                           group = NULL,
                           adj.vars = NULL,
                           test.args = NULL,
                           conf.level = 0.95,
                           levels = NULL,
                           include = everything(),
                           pvalue_fun = label_style_pvalue(digits = 1),
                           estimate_fun = list(
                             c(all_continuous(), all_categorical(FALSE)) ~ label_style_sigfig(),
                             all_dichotomous() ~ label_style_sigfig(scale = 100, suffix = "%"),
                             all_tests("smd") ~ label_style_sigfig()
                           ),
                           ...) {
  check_ltsummary(x)
  UseMethod("lts_add_difference")
}

#' @exportS3Method
#' @noRd
lts_add_difference.tbl_summary <- function(x,
                                           test = NULL,
                                           group = NULL,
                                           adj.vars = NULL,
                                           test.args = NULL,
                                           conf.level = 0.95,
                                           levels = NULL,
                                           include = everything(),
                                           pvalue_fun = label_style_pvalue(digits = 1),
                                           estimate_fun = list(
                                             c(all_continuous(), all_categorical(FALSE)) ~ label_style_sigfig(),
                                             all_dichotomous() ~ label_style_sigfig(scale = 100, suffix = "%"),
                                             all_tests("smd") ~ label_style_sigfig()
                                           ),
                                           ...) {
  updated_call_list <- c(x$call_list, list(add_difference = match.call()))
  env <- parent.frame()
  if (is.function(estimate_fun)) {
    abort(
      "The `estimate_fun` argument must be a list of formulas, e.g. ",
      "`estimate_fun = everything() ~ label_style_sigfig()`."
    )
  }
  by <- x$inputs$by
  if (is.null(by)) {
    abort("Cannot run `add_difference()` when `tbl_summary(by)` is not specified.")
  }
  original_data <- x$inputs$data
  x$inputs$data <- difference_levels_data(original_data, by, levels)
  data <- x$inputs$data
  if (missing(pvalue_fun)) pvalue_fun <- theme_element("pkgwide-fn:pvalue_fun", pvalue_fun)
  check_function(pvalue_fun)
  check_conf_level(conf.level)
  include <- eval_select(substitute(include), x$inputs$include, env = env, meta = table_meta(x), arg = "include")
  if (x$inputs$percent != "column" &&
      any(unlist(x$inputs$type[include]) %in% c("categorical", "dichotomous"))) {
    warning(
      "The `add_difference()` results for categorical variables may not be compatible with ",
      "`tbl_summary(percent = c('cell', 'row'))`. Use column percentages instead, ",
      "`tbl_summary(percent = 'column')`.",
      call. = FALSE
    )
  }
  group <- select_group(substitute(group), data, env)
  adj.vars <- select_adj_vars(substitute(adj.vars), data, env)

  # variables the user's estimate_fun leaves out get the default for their type
  defaults <- eval(formals(lts_add_difference.tbl_summary)$estimate_fun)
  estimate_fun <- c(defaults, as_formula_list(estimate_fun))

  x <- add_p_impl(
    x, include = include, test = test, test.args = test.args, group = group, adj.vars = adj.vars,
    pvalue_fun = pvalue_fun, env = env, conf.level = conf.level, estimate_fun = estimate_fun,
    calling_fun = "add_difference"
  )
  if (!is.null(levels)) {
    # the compared pair and its direction, after the method footnote
    columns <- intersect(c("estimate", "conf.low", "conf.high", "p.value"), names(x$table_body))
    x <- append_styling(x, "footnote_header", styling_rows(
      columns, footnote = paste0(translate_string("Difference"), ": ", levels[1], " - ", levels[2]),
      text_interpret = "md", replace = FALSE, remove = FALSE
    ))
  }
  x$inputs$data <- original_data
  x$call_list <- updated_call_list
  do.call(theme_element("add_difference-fn:addnl-fn-to-run", identity), list(x))
}

# A formula-list argument as a list, so it can be appended to the defaults;
# later entries of a formula list win.
as_formula_list <- function(x) {
  if (is.null(x)) list() else if (inherits(x, "formula")) list(x) else as.list(x)
}

# The data the tests run on. Without `levels`, `by` must have exactly two
# levels; with `levels`, the data is cut to those two and `by` re-levelled in
# their order, so every method computes levels[1] minus levels[2] (gtsummary
# 2.6.1's .process_difference_levels()). The table keeps its columns and the
# caller restores the full data afterwards.
difference_levels_data <- function(data, by, levels) {
  column <- data[[by]]
  by_levels <- if (is.factor(column)) levels(droplevels(column)) else sort(unique(column[!is.na(column)]))
  if (is.null(levels)) {
    if (length(by_levels) != 2L) {
      hint <- if (length(by_levels) >= 2L) {
        paste0(
          " Use the `levels` argument to select the two groups to compare, e.g. `levels = c(",
          paste0("\"", by_levels[1:2], "\"", collapse = ", "), ")`."
        )
      }
      abort(
        "Cannot run `add_difference()` when the `tbl_summary(by)` column does not have exactly ",
        "two levels. The `by` variable has ", length(by_levels), " level",
        if (length(by_levels) != 1L) "s", " (",
        paste0("\"", by_levels, "\"", collapse = ", "), ").", hint
      )
    }
    return(data)
  }
  if (length(levels) != 2L) {
    abort("The `levels` argument must be a length-two vector; it has length ", length(levels), ".")
  }
  if (anyNA(levels) || identical(as.character(levels[1]), as.character(levels[2]))) {
    abort("The `levels` argument must contain two distinct, non-missing values.")
  }
  absent <- setdiff(as.character(levels), as.character(by_levels))
  if (length(absent)) {
    abort(
      "Each value in the `levels` argument must be one of the `tbl_summary(by)` levels: ",
      paste0("\"", absent, "\"", collapse = ", "), if (length(absent) > 1L) " are" else " is",
      " not present. Valid levels are ", paste0("\"", by_levels, "\"", collapse = ", "), "."
    )
  }
  data <- data[as.character(column) %in% as.character(levels), , drop = FALSE]
  data[[by]] <- factor(as.character(data[[by]]), levels = as.character(levels))
  data
}
