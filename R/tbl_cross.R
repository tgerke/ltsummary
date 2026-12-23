#' Cross table
#'
#' Creates a cross table of two categorical variables: the levels of `row`
#' down the rows, the levels of `col` across the columns, and margin totals.
#' The table is built with [tbl_summary()], so [add_p()], [inline_text()],
#' [bold_labels()] and the modifier functions work on it. The interface is
#' that of `gtsummary::tbl_cross()`.
#'
#' @param data (`data.frame`)\cr A data frame.
#' @param row ([selector][select_helpers])\cr The column of `data` shown in
#'   the rows. Default is the first column of `data`.
#' @param col ([selector][select_helpers])\cr The column of `data` shown
#'   across the columns. Default is the second column of `data`. Specify both
#'   `row` and `col`, or neither.
#' @param label ([formula-list][syntax])\cr Labels for the `row` and `col`
#'   variables, e.g. `list(trt = "Treatment")`. The default for each is its
#'   `label` attribute, or the column name when there is none.
#' @param statistic (`string`)\cr The statistic shown in each cell, with
#'   statistic names in curly braces. Default is `"{n}"`, or `"{n} ({p}%)"`
#'   when `percent` is `"column"`, `"row"` or `"cell"`.
#' @param digits (`integer`, `function` or `list`)\cr How the statistics are
#'   rounded, passed on as `tbl_summary(digits = everything() ~ digits)`. By
#'   default counts are shown without decimals and percentages are formatted
#'   with [style_percent()]. For the statistic `"{n} ({p}%)"` with the
#'   percentage rounded to two decimal places use `digits = c(0, 2)`; a
#'   formatting function such as `style_sigfig` is also accepted.
#' @param percent (`string`)\cr The percentages shown alongside the counts:
#'   `"none"` (the default), `"column"`, `"row"` or `"cell"`.
#' @param margin (`character`)\cr The margins added to the table: `"column"`
#'   for a total column, `"row"` for a total row, or both, the default. Use
#'   `margin = NULL` for neither.
#' @param missing (`string`)\cr How missing values are shown: `"ifany"` (the
#'   default) adds a level named `missing_text` to a variable that has
#'   missing values, `"always"` adds the level whether or not there are
#'   missing values, and `"no"` drops the observations with a missing `row`
#'   or `col` value.
#' @param missing_text (`string`)\cr The label of the missing-value level.
#'   Default is `"Unknown"`.
#' @param margin_text (`string`)\cr The label of the margin totals. Default
#'   is `"Total"`.
#'
#' @return A table of class `c("tbl_cross", "tbl_summary", "ltsummary")`.
#' @family cross tables
#' @family table builders
#' @seealso [add_p_cross] for the p-value comparing the two variables,
#'   [inline_text()] for reporting cells in text.
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_cross(row = trt, col = response) |>
#'   bold_labels()
#'
#' # Example 2 ----------------------------------
#' trial |>
#'   tbl_cross(row = stage, col = trt, percent = "cell") |>
#'   add_p() |>
#'   bold_labels()
#'
#' # Example 3 ----------------------------------
#' # no margins, missing observations dropped, row percentages
#' trial |>
#'   tbl_cross(
#'     row = stage,
#'     col = response,
#'     margin = NULL,
#'     missing = "no",
#'     percent = "row"
#'   )
tbl_cross <- function(data,
                      row = 1L,
                      col = 2L,
                      label = NULL,
                      statistic = ifelse(percent == "none", "{n}", "{n} ({p}%)"),
                      digits = NULL,
                      percent = c("none", "column", "row", "cell"),
                      margin = c("column", "row"),
                      missing = c("ifany", "always", "no"),
                      missing_text = "Unknown",
                      margin_text = "Total") {
  check_data_frame(data)
  env <- parent.frame()
  if (sum(!missing(row), !missing(col)) == 1L) {
    abort("Specify both `row` and `col` arguments or neither.")
  }
  percent <- arg_match(percent, c("none", "column", "row", "cell"))
  if (!is.null(margin)) {
    check_character(margin)
    if (!all(margin %in% c("column", "row"))) {
      abort("The `margin` argument must be one of \"column\", \"row\", or `NULL`.")
    }
  }
  missing <- arg_match(missing, c("ifany", "always", "no"))
  check_string(missing_text)
  check_string(margin_text)
  check_string(statistic)

  data <- as.data.frame(data, stringsAsFactors = FALSE)
  row <- eval_select(substitute(row), names(data), env = env, data = data, arg = "row")
  col <- eval_select(substitute(col), names(data), env = env, data = data, arg = "col")
  if (length(col) != 1L) {
    abort("The `col` argument must be length 1. Use `tbl_strata()` for more than one `col` variable.")
  }
  if (length(row) != 1L) {
    abort("The `row` argument must be length 1.")
  }
  if ("..total.." %in% c(row, col)) {
    abort("Columns selected with the `row` and `col` arguments cannot be named \"..total..\".")
  }
  label <- resolve_formula_list(label, c(row, col), env = env, arg = "label", data = data)
  check_formula_list_values(label, "label", function(v) is.character(v) && length(v) == 1L && !is.na(v), "a string")

  # the total row is a dichotomous variable that is TRUE for every observation
  if ("row" %in% margin) {
    data$..total.. <- TRUE
  }
  include <- intersect(c(row, "..total.."), names(data))
  label <- c(
    lapply(stats::setNames(nm = c(row, col)), function(v) label[[v]] %||% attr(data[[v]], "label") %||% v),
    list(..total.. = margin_text)
  )[c(include, col)]

  for (v in c(row, col)) {
    data[[v]] <- missing_to_level(as.factor(data[[v]]), missing, missing_text)
  }
  if (missing == "no") {
    complete <- stats::complete.cases(data[c(row, col)])
    if (!all(complete)) {
      inform(sum(!complete), " observations with missing data have been removed.")
      data <- subset_rows(data, complete)
    }
  }

  x <- tbl_summary_impl(
    data = data, by = col, include = include, label = label[include],
    statistic = rep_named(include, list(statistic)),
    digits = if (!is.null(digits)) rep_named(include, list(digits)),
    type = c(rep_named(row, list("categorical")), rep_named(intersect("..total..", include), list("dichotomous"))),
    value = NULL, missing = "ifany", missing_text = missing_text, missing_stat = "{N_miss}",
    sort = NULL, percent = if (percent == "none") "cell" else percent, env = env, call = NULL
  )
  x <- modify_header(x, all_stat_cols(FALSE) ~ "{level}", label = "")
  x <- remove_footnote_header(x, everything())
  x <- modify_spanning_header(x, all_stat_cols(FALSE) ~ label[[col]])

  if ("column" %in% margin) {
    x <- add_overall(x, last = TRUE)
    x <- modify_header(x, stat_0 = margin_text)
    x <- remove_footnote_header(x, "stat_0")
  }

  x$inputs <- c(
    x$inputs,
    list(row = row, col = col, margin = margin, margin_text = margin_text)
  )
  x$call_list <- list(tbl_cross = match.call())
  class(x) <- c("tbl_cross", "tbl_summary", "ltsummary")
  x
}

# Missing values become a level of the factor, at the end, as
# forcats::fct_na_value_to_level() does.
missing_to_level <- function(f, missing, level) {
  if (missing == "no" || (missing == "ifany" && !anyNA(f))) {
    return(f)
  }
  if (!level %in% levels(f)) {
    levels(f) <- c(levels(f), level)
  }
  f[is.na(f)] <- level
  f
}

#' Add p-value to a cross table
#'
#' Calculates and adds a p-value comparing the two variables of a table
#' created with [tbl_cross()]. When the missing-value level is shown in the
#' table, it is included in the calculation. Called as `add_p()` on a
#' `tbl_cross` object.
#'
#' @section Arguments:
#' * `x` (`tbl_cross`)\cr A table created with [tbl_cross()].
#' * `test` (`string`)\cr The test to perform. Default is
#'   `"chisq.test.no.correct"` when every expected cell count is 5 or more
#'   and `"fisher.test"` otherwise; see [tests] for the available tests.
#' * `pvalue_fun` (`function`)\cr Function that rounds and formats the
#'   p-value. Default is `label_style_pvalue(digits = 1)`, or
#'   `label_style_pvalue(digits = 1, prepend_p = TRUE)` when
#'   `source_note = TRUE`.
#' * `source_note` (`scalar logical`)\cr Whether to show the p-value as a
#'   source note below the table rather than in a column. Default is
#'   `FALSE`.
#' * `test.args` (named `list`)\cr Additional arguments passed to the
#'   test, e.g. `test.args = list(correct = TRUE)` for a chi-squared test
#'   with a continuity correction.
#' * `...` Not used.
#'
#' @return A `tbl_cross` table with a `p.value` column, or with a source note
#'   when `source_note = TRUE`.
#' @family cross tables
#' @name add_p_cross
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_cross(row = stage, col = trt) |>
#'   add_p()
#'
#' # Example 2 ----------------------------------
#' trial |>
#'   tbl_cross(row = stage, col = trt) |>
#'   add_p(source_note = TRUE)
NULL

#' @exportS3Method
#' @noRd
lts_add_p.tbl_cross <- function(x,
                                test = NULL,
                                pvalue_fun = ifelse(
                                  source_note,
                                  label_style_pvalue(digits = 1, prepend_p = TRUE),
                                  label_style_pvalue(digits = 1)
                                ),
                                source_note = FALSE,
                                test.args = NULL,
                                ...) {
  updated_call_list <- c(x$call_list, list(add_p = match.call()))
  # source_note resolves first: the default of pvalue_fun depends on it
  if (missing(source_note)) source_note <- theme_element("add_p.tbl_cross-arg:source_note", source_note)
  if (missing(test)) test <- theme_element("add_p.tbl_cross-arg:test", test)
  if (missing(pvalue_fun)) pvalue_fun <- theme_element("pkgwide-fn:pvalue_fun", pvalue_fun)
  check_scalar_logical(source_note)
  check_function(pvalue_fun)
  check_string(test, allow_null = TRUE)
  if (!is.null(test.args) && !(is.list(test.args) && !is.null(names(test.args)) && all(nzchar(names(test.args))))) {
    abort("The `test.args` argument must be a named list.")
  }
  row <- x$inputs$row
  x <- add_p_impl(
    x, include = row, test = if (!is.null(test)) rep_named(row, list(test)),
    test.args = if (!is.null(test.args)) rep_named(row, list(test.args)), group = NULL,
    pvalue_fun = pvalue_fun, env = parent.frame()
  )

  if (source_note) {
    fh <- x$table_styling$footnote_header
    test_name <- fh$footnote[fh$column == "p.value" & !fh$remove]
    p <- x$table_body$p.value[!is.na(x$table_body$p.value)]
    x <- .modify_table_styling(x, "p.value", footnote = NA_character_, hide = TRUE)
    x <- modify_source_note(x, paste(test_name[length(test_name)], pvalue_fun(p), sep = ", "))
  }

  # the p-value header is not bold in a cross table
  header <- x$table_styling$header
  is_p <- header$column == "p.value"
  header$label[is_p] <- gsub("\\*\\*(.*?)\\*\\*", "\\1", header$label[is_p], perl = TRUE)
  x$table_styling$header <- header

  x$call_list <- updated_call_list
  x
}

#' @exportS3Method
#' @noRd
lts_inline_text.tbl_cross <- function(x,
                                      col_level,
                                      row_level = NULL,
                                      pvalue_fun = label_style_pvalue(prepend_p = TRUE),
                                      ...) {
  env <- parent.frame()
  if (missing(pvalue_fun)) pvalue_fun <- theme_element("pkgwide-fn:prependpvalue_fun", pvalue_fun)
  check_function(pvalue_fun)
  if (missing(col_level)) {
    abort("The `col_level` argument cannot be missing.")
  }
  col_level <- level_arg(substitute(col_level), env, "col_level")
  row_level <- level_arg(substitute(row_level), env, "row_level")
  body <- x$table_body

  if (is.null(row_level)) {
    variable <- x$inputs$row
    level <- NULL
  } else {
    if (!row_level %in% body$label) {
      abort(
        "The `row_level` argument must be one of ",
        paste0("\"", unique(body$label), "\"", collapse = ", "), "."
      )
    }
    variable <- body$variable[match(row_level, body$label)]
    level <- if (identical(variable, "..total..")) NULL else row_level
  }

  col_levels <- x$df_by$by_chr
  possible <- c(col_levels, intersect(c("stat_0", "p.value"), names(body)))
  if (!col_level %in% possible) {
    abort(
      "The `col_level` argument must be one of ",
      paste0("\"", possible, "\"", collapse = ", "), "."
    )
  }
  column <- if (col_level %in% col_levels) x$df_by$by_col[match(col_level, col_levels)] else col_level
  inline_text_summary(x, variable = variable, column = column, level = level, pattern = NULL,
                      pvalue_fun = pvalue_fun)
}

# A level passed as a string or as a bare name: `col_level = "Drug A"` or
# `col_level = p.value`.
level_arg <- function(expr, env, arg) {
  if (is.null(expr)) {
    return(NULL)
  }
  value <- if (is.symbol(expr)) {
    tryCatch(eval(expr, envir = env), error = function(e) as.character(expr))
  } else {
    eval(expr, envir = env)
  }
  if (is.null(value)) {
    return(NULL)
  }
  if (is.function(value)) {
    value <- as.character(expr)
  }
  if (!is.character(value) || length(value) != 1L || is.na(value)) {
    abort("The `", arg, "` argument must be a string.")
  }
  value
}
