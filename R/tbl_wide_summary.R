#' Wide summary table
#'
#' `tbl_wide_summary()` is similar to [tbl_summary()], but places the summary
#' statistics wide, in separate columns. All included variables must be of the
#' same summary type: all continuous summaries, or all categorical summaries
#' (which include dichotomous variables).
#'
#' @param data (`data.frame`)\cr A data frame.
#' @param label ([formula-list][syntax])\cr Variable labels, e.g.
#'   `list(age = "Age, years")`. The default for each variable is its `label`
#'   attribute, or the column name when there is none.
#' @param statistic (`character`)\cr The statistics to present; each element
#'   of the vector becomes a column of the table. Default is
#'   `c("{median}", "{p25}, {p75}")` for continuous summaries and
#'   `c("{n}", "{p}%")` for categorical and dichotomous summaries.
#' @param digits ([formula-list][syntax])\cr How the statistics are rounded:
#'   integers or formatting functions. When not specified, the defaults come
#'   from [assign_summary_digits()].
#' @param type ([formula-list][syntax])\cr The summary type, `"continuous"`,
#'   `"categorical"` or `"dichotomous"`; the default comes from
#'   [assign_summary_type()].
#' @param value ([formula-list][syntax])\cr The level of a variable to show on
#'   a single row, e.g. `value = list(response = 1)`. Default is `NULL`.
#' @param sort ([formula-list][syntax])\cr `"alphanumeric"` (the default) or
#'   `"frequency"` ordering of categorical levels.
#' @param include ([selector][select_helpers])\cr Variables to include.
#'   Default is `everything()`.
#'
#' @return A table of class `c("tbl_wide_summary", "ltsummary")`.
#' @family table builders
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_wide_summary(include = c(response, grade))
#'
#' # Example 2 ----------------------------------
#' trial |>
#'   tbl_wide_summary(include = c(age, marker))
tbl_wide_summary <- function(data,
                             label = NULL,
                             statistic = switch(type[[1]],
                               continuous = c("{median}", "{p25}, {p75}"),
                               c("{n}", "{p}%")
                             ),
                             digits = NULL,
                             type = NULL,
                             value = NULL,
                             sort = all_categorical(FALSE) ~ "alphanumeric",
                             include = everything()) {
  check_data_frame(data)
  env <- parent.frame()
  include <- eval_select(substitute(include), names(data), env = env, data = data, arg = "include")
  data <- as.data.frame(data, stringsAsFactors = FALSE)
  if (!length(include)) {
    abort("The `include` argument must select at least one variable.")
  }
  check_variable_classes(data, include)

  value <- resolve_formula_list(value, include, env, "value", data = data)
  default_type <- assign_summary_type(data, include, value)
  meta <- data.frame(name = include, var_type = unlist(default_type), stringsAsFactors = FALSE)
  type <- resolve_formula_list(type, include, env, "type", meta = meta, data = data)
  check_formula_list_values(
    type, "type",
    function(v) is.character(v) && length(v) == 1L && v %in% summary_types,
    paste0("one of ", paste0("\"", summary_types, "\"", collapse = ", "))
  )
  type <- utils::modifyList(default_type, type)[include]
  check_continuous_classes(data, type)
  meta$var_type <- unlist(type)

  # checked before the lazy `statistic` default is forced, so a mixed table
  # (or continuous2) reports the type problem, not a statistic problem
  kinds <- unlist(type)
  if (!(all(kinds == "continuous") || all(kinds %in% c("categorical", "dichotomous")))) {
    abort(
      "The summary types must all be \"continuous\" or all be \"categorical\" and \"dichotomous\"."
    )
  }
  if (!is.character(statistic) || !length(statistic) || anyNA(statistic)) {
    abort("The `statistic` argument must be a character vector without missing values.")
  }
  statistic_vec <- statistic
  statistic <- rep_named(include, list(statistic_vec))
  for (v in include) {
    check_statistic_available(statistic[[v]], type[[v]], v, env)
  }
  value <- assign_default_values(data, include, value, type)

  label <- resolve_formula_list(label, include, env, "label", meta = meta, data = data)
  check_formula_list_values(label, "label", function(v) is.character(v) && length(v) == 1L && !is.na(v), "a string")
  label <- fill_formula_defaults(label, include, function(v) attr(data[[v]], "label") %||% v)

  sort <- resolve_formula_list(sort, include, env, "sort", meta = meta, data = data)
  check_formula_list_values(
    sort, "sort",
    function(v) is.character(v) && length(v) == 1L && v %in% c("alphanumeric", "frequency"),
    "one of \"alphanumeric\" or \"frequency\""
  )
  sort <- fill_formula_defaults(sort, include, "alphanumeric")

  digits <- resolve_formula_list(digits, include, env, "digits", meta = meta, data = data)
  digits <- assign_summary_digits(data, statistic, type, digits)
  for (v in include) {
    if (identical(sort[[v]], "frequency")) data[[v]] <- sort_data_infreq(data[[v]])
  }

  inputs <- list(
    data = data, label = label, statistic = statistic, digits = digits,
    type = type, value = value, sort = sort, include = include
  )

  res <- compute_summary_stats(data, NULL, include, type, value, statistic, digits, "column", env)
  stats <- res$stats
  report_stat_conditions(stats, "tbl_wide_summary()")

  stat_cols <- paste0("stat_", seq_along(statistic_vec))
  rows <- list()
  add_row <- function(variable, row_type, row_label, cells) {
    rows[[length(rows) + 1L]] <<- c(
      list(variable = variable, var_type = type[[variable]], var_label = label[[variable]],
           row_type = row_type, label = row_label),
      stats::setNames(as.list(cells), stat_cols)
    )
  }
  for (v in include) {
    if (type[[v]] == "continuous") {
      add_row(v, "label", label[[v]], vapply(statistic_vec, function(el) {
        sub_braces(el, stat_fmt_list(stats, v, "stat_0"))
      }, character(1), USE.NAMES = FALSE))
    } else if (type[[v]] == "dichotomous") {
      lvl <- as.character(value[[v]])
      add_row(v, "label", label[[v]], vapply(statistic_vec, function(el) {
        sub_braces(el, stat_fmt_list(stats, v, "stat_0", lvl))
      }, character(1), USE.NAMES = FALSE))
    } else {
      add_row(v, "label", label[[v]], rep(NA_character_, length(statistic_vec)))
      for (lvl in levels(as_factor_full(data[[v]]))) {
        add_row(v, "level", lvl, vapply(statistic_vec, function(el) {
          sub_braces(el, stat_fmt_list(stats, v, "stat_0", lvl))
        }, character(1), USE.NAMES = FALSE))
      }
    }
  }
  table_body <- do.call(rbind, lapply(rows, function(r) as.data.frame(r, stringsAsFactors = FALSE)))
  rownames(table_body) <- NULL

  x <- new_ltsummary(
    table_body,
    stats = list(tbl_wide_summary = stats),
    inputs = inputs,
    call_list = list(tbl_wide_summary = match.call()),
    class = "tbl_wide_summary"
  )
  x <- .modify_table_styling(
    x, "label", label = paste0("**", translate_string("Characteristic"), "**"), hide = FALSE
  )
  x <- .modify_table_styling(
    x, "label", rows = rows_predicate(quote(row_type %in% c("level", "missing"))), indent = 4L
  )
  # column headers: the statistic templates glued over the (translated) stat
  # labels, "{p}%" collapsing to "%" as in the footnote transform
  headers <- vapply(statistic_vec, function(el) {
    tmpl <- gsub("\\{(p|p_miss|p_nonmiss)\\}%", "{\\1}", el)
    labels <- lapply(template_stat_labels(tmpl), translate_string)
    paste0("**", sub_braces(tmpl, labels), "**")
  }, character(1), USE.NAMES = FALSE)
  x <- .modify_table_styling(x, stat_cols, label = headers, hide = FALSE)
  set_header_stats(x, res$df_by, NULL)
}
