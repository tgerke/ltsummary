#' Likert summary
#'
#' `tbl_likert()` creates a table of ordered categorical variables in a wide
#' format: one row per variable and one column per level, which suits Likert
#' scales. All variables must be factors with identical levels, and the
#' denominator of the percentages is each variable's number of non-missing
#' observations. [add_n()] works on the table with its [tbl_summary()]
#' interface.
#'
#' @param data (`data.frame`)\cr A data frame.
#' @param statistic ([formula-list][syntax])\cr The summary statistic of every
#'   cell, a single string in which `{n}`, `{N}` and `{p}` are available.
#'   Default is `everything() ~ "{n} ({p}%)"`.
#' @param label ([formula-list][syntax])\cr Variable labels, e.g.
#'   `list(age = "Age, years")`. The default for each variable is its `label`
#'   attribute, or the column name when there is none.
#' @param digits ([formula-list][syntax])\cr How the statistics are rounded:
#'   integers or formatting functions. When not specified, the defaults come
#'   from [assign_summary_digits()].
#' @param include ([selector][select_helpers])\cr Variables to include.
#'   Default is `everything()`.
#' @param sort (`string`)\cr Present the factor levels in `"ascending"` order
#'   (the default) or `"descending"`, which reverses the columns.
#'
#' @return A table of class `c("tbl_likert", "ltsummary")`.
#' @family table builders
#' @export
#' @examples
#' set.seed(11235)
#' levels <- c("Strongly Disagree", "Disagree", "Agree", "Strongly Agree")
#' df_likert <- data.frame(
#'   recommend_friend = factor(sample(levels, 20, replace = TRUE), levels),
#'   regret_purchase = factor(sample(levels, 20, replace = TRUE), levels)
#' )
#'
#' # Example 1 ----------------------------------
#' df_likert |>
#'   tbl_likert(
#'     include = c(recommend_friend, regret_purchase),
#'     label = list(
#'       recommend_friend = "I would recommend it to a friend",
#'       regret_purchase = "I regret the purchase"
#'     )
#'   ) |>
#'   add_n()
tbl_likert <- function(data, statistic = ~"{n} ({p}%)", label = NULL, digits = NULL,
                       include = everything(), sort = c("ascending", "descending")) {
  check_data_frame(data)
  sort <- arg_match(sort, c("ascending", "descending"))
  env <- parent.frame()
  include <- eval_select(substitute(include), names(data), env = env, data = data, arg = "include")
  data <- as.data.frame(data, stringsAsFactors = FALSE)
  if (!length(include)) {
    abort("The `include` argument must select at least one variable.")
  }

  not_fct <- include[!vapply(include, function(v) is.factor(data[[v]]), logical(1))]
  if (length(not_fct)) {
    abort(
      "All variables in the `include` argument must be factors. Variable",
      if (length(not_fct) > 1L) "s" else "", " ",
      paste0("\"", not_fct, "\"", collapse = ", "),
      if (length(not_fct) > 1L) " are" else " is", " not."
    )
  }
  ref_levels <- levels(data[[include[1]]])
  for (v in include[-1]) {
    if (!identical(levels(data[[v]]), ref_levels)) {
      abort(
        "All variables in the `include` argument must have the same factor levels. ",
        "Variable \"", include[1], "\" has levels ",
        paste0("\"", ref_levels, "\"", collapse = ", "),
        " and variable \"", v, "\" has levels ",
        paste0("\"", levels(data[[v]]), "\"", collapse = ", "),
        ". Give the variables identical levels with `factor(x, levels = )`."
      )
    }
  }

  meta <- data.frame(name = include, var_type = "categorical", stringsAsFactors = FALSE)
  statistic <- resolve_formula_list(statistic, include, env, "statistic", meta = meta, data = data)
  statistic <- fill_formula_defaults(statistic, include, "{n} ({p}%)")
  for (v in include) {
    if (!(is.character(statistic[[v]]) && length(statistic[[v]]) == 1L && !is.na(statistic[[v]]))) {
      abort("The value passed in the `statistic` argument for variable \"", v, "\" must be a string.")
    }
    stat_names <- unique(unlist(extract_braces(statistic[[v]])))
    if (!length(stat_names)) {
      abort(
        "The `statistic` argument string for variable \"", v,
        "\" does not contain any glue element, e.g. \"{n} ({p}%)\"."
      )
    }
    bad <- setdiff(stat_names, c("n", "N", "p"))
    if (length(bad)) {
      abort(
        "Statistic", if (length(bad) > 1L) "s" else "", " ",
        paste0("\"", bad, "\"", collapse = ", "),
        if (length(bad) > 1L) " are" else " is", " not valid for variable \"", v,
        "\". Select one or more of \"n\", \"N\", and \"p\"."
      )
    }
  }
  label <- resolve_formula_list(label, include, env, "label", meta = meta, data = data)
  check_formula_list_values(label, "label", function(v) is.character(v) && length(v) == 1L && !is.na(v), "a string")
  label <- fill_formula_defaults(label, include, function(v) attr(data[[v]], "label") %||% v)
  digits <- resolve_formula_list(digits, include, env, "digits", meta = meta, data = data)
  type <- rep_named(include, list("categorical"))
  digits <- assign_summary_digits(data, statistic, type, digits)

  # inputs hold the data before a descending sort reverses the levels
  inputs <- list(data = data, statistic = statistic, label = label, digits = digits,
                 include = include, sort = sort)
  if (sort == "descending") {
    for (v in include) {
      var_label <- attr(data[[v]], "label")
      data[[v]] <- factor(data[[v]], levels = rev(levels(data[[v]])))
      if (!is.null(var_label)) attr(data[[v]], "label") <- var_label
    }
  }
  lvls <- levels(data[[include[1]]])

  res <- compute_summary_stats(
    data, NULL, include, type, rep_named(include, list(NULL)), statistic, digits, "column", env
  )
  stats <- res$stats
  # one column per level: the level's statistics move from stat_0 to stat_j
  stats$column <- ifelse(
    is.na(stats$variable_level),
    stats$column,
    paste0("stat_", match(stats$variable_level, lvls))
  )
  report_stat_conditions(stats, "tbl_likert()")

  stat_cols <- paste0("stat_", seq_along(lvls))
  table_body <- do.call(rbind, lapply(include, function(v) {
    cells <- vapply(seq_along(lvls), function(j) {
      sub_braces(statistic[[v]], stat_fmt_list(stats, v, stat_cols[j], lvls[j]))
    }, character(1))
    row <- c(
      list(variable = v, row_type = "label", var_label = label[[v]], label = label[[v]]),
      as.list(cells)
    )
    names(row) <- c("variable", "row_type", "var_label", "label", stat_cols)
    as.data.frame(row, stringsAsFactors = FALSE)
  }))
  rownames(table_body) <- NULL

  x <- new_ltsummary(
    table_body,
    stats = list(tbl_likert = stats),
    inputs = inputs,
    call_list = list(tbl_likert = match.call()),
    class = "tbl_likert"
  )
  x <- .modify_table_styling(
    x, "label", label = paste0("**", translate_string("Characteristic"), "**"), hide = FALSE
  )
  x <- .modify_table_styling(x, stat_cols, label = paste0("**", lvls, "**"), hide = FALSE)
  header <- x$table_styling$header
  header$modify_stat_level[match(stat_cols, header$column)] <- lvls
  x$table_styling$header <- header
  x
}

#' @exportS3Method
#' @noRd
lts_add_n.tbl_likert <- lts_add_n.tbl_summary
