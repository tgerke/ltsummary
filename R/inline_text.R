#' Report statistics from a table in text
#'
#' Extracts a single formatted cell, or a custom combination of statistics,
#' from a table for use in the prose of a report, e.g. with inline R code in
#' Quarto: `` `r inline_text(tbl, variable = "age", column = "Drug A")` ``.
#'
#' @param x (`ltsummary`)\cr An ltsummary object.
#' @param variable ([selector][selectors])\cr A single variable of the table.
#' @param column ([selector][selectors])\cr The column to report: a column of
#'   `x$table_body` such as `stat_1` or `p.value`, or for tables with a `by`
#'   variable one of its levels, e.g. `"Drug A"`. Defaults to the overall
#'   column `stat_0` when it exists.
#' @param level (`string`)\cr For categorical variables, the level to report.
#' @param pattern (`string`)\cr Template with statistic names in braces. With
#'   `column`, the statistics computed for that cell can be used, e.g.
#'   `"{median} ({p25}, {p75})"` or `"{n} / {N} ({p}%)"`; without `column`,
#'   the columns of the table row can be used, e.g. `"{stat_1} vs. {stat_2}"`.
#' @param pvalue_fun (`function`)\cr Function that formats p-values; by
#'   default `"p=0.12"` style.
#' @param ... Not used.
#'
#' @return A string.
#' @family output
#' @export
#' @examples
#' tbl <- tbl_summary(trial, by = trt, include = c(age, grade)) |> add_p()
#'
#' inline_text(tbl, variable = age, column = "Drug A")
#' inline_text(tbl, variable = grade, level = "II", column = "Drug B")
#' inline_text(tbl, variable = age, column = p.value)
#' inline_text(tbl, variable = age, column = "Drug A", pattern = "{median} ({p25}-{p75})")
#' inline_text(tbl, variable = grade, level = "I", pattern = "{stat_1} vs. {stat_2}, {p.value}")
inline_text <- function(x,
                        variable,
                        column = NULL,
                        level = NULL,
                        pattern = NULL,
                        pvalue_fun = label_style_pvalue(prepend_p = TRUE),
                        ...) {
  check_ltsummary(x)
  UseMethod("lts_inline_text")
}

#' @exportS3Method
#' @noRd
lts_inline_text.tbl_summary <- function(x,
                                        variable,
                                        column = NULL,
                                        level = NULL,
                                        pattern = NULL,
                                        pvalue_fun = label_style_pvalue(prepend_p = TRUE),
                                        ...) {
  env <- parent.frame()
  check_function(pvalue_fun)
  check_string(pattern, allow_null = TRUE)
  check_string(level, allow_null = TRUE)
  if (missing(variable)) {
    abort("The `variable` argument cannot be missing.")
  }
  variable <- eval_select(substitute(variable), unique(x$table_body$variable), env = env,
                          meta = table_meta(x), arg = "variable")
  if (length(variable) != 1L) {
    abort("The `variable` argument must select a single variable.")
  }

  # `column` may be a table column or a level of the `by` variable
  by_levels <- if (!is.null(x$df_by) && !is.null(x$inputs$by)) {
    stats::setNames(x$df_by$by_col, x$df_by$by_chr)
  }
  column <- eval_select(substitute(column), c(names(x$table_body), names(by_levels)), env = env,
                        arg = "column")
  if (length(column) > 1L) {
    abort("The `column` argument must select a single column.")
  }
  if (length(column) && column %in% names(by_levels) && !column %in% names(x$table_body)) {
    column <- unname(by_levels[[column]])
  }
  if (!length(column)) {
    column <- intersect("stat_0", names(x$table_body))
  }
  if (!length(column) && is.null(pattern)) {
    abort("Arguments `column` and `pattern` cannot both be empty.")
  }

  for (col in intersect(c("p.value", "q.value"), names(x$table_body))) {
    x <- .modify_table_styling(x, col, fmt_fun = pvalue_fun)
  }

  if (!is.null(pattern) && length(column)) {
    return(inline_text_from_stats(x, variable, column, level, pattern, pvalue_fun))
  }

  x$table_styling$cols_merge <- x$table_styling$cols_merge[0, , drop = FALSE]
  x$table_styling$text_format <- x$table_styling$text_format[0, , drop = FALSE]
  x$table_styling$header$hide <- FALSE
  df <- as.data.frame(x, col_labels = FALSE)
  df <- df[df$variable == variable, , drop = FALSE]
  if (sum(df$row_type == "label") > 1L) {
    inform(
      "Variable \"", variable, "\" is not unique in the table, so the cell you wish to ",
      "display may not be accessible."
    )
  }
  if (is.null(level)) {
    df <- df[1, , drop = FALSE]
  } else {
    df <- df[!(df$row_type == "label" & seq_len(nrow(df)) == 1L), , drop = FALSE]
    if (!level %in% df$label) {
      abort(
        "The `level` argument must be one of ",
        paste0("\"", df$label, "\"", collapse = ", "), "."
      )
    }
    df <- df[df$label == level, , drop = FALSE]
  }
  if (nrow(df) != 1L) {
    abort("Criteria must select exactly one row.")
  }
  if (is.null(pattern)) {
    return(df[[column]])
  }
  glue_lite(pattern, data = df)
}

# `pattern` with `column`: substitute the formatted statistics behind a cell.
inline_text_from_stats <- function(x, variable, column, level, pattern, pvalue_fun) {
  stats <- x$stats$tbl_summary
  if (!is.null(x$stats$add_overall)) stats <- rbind(stats, x$stats$add_overall)
  if (!is.null(x$stats$add_p)) {
    tests <- x$stats$add_p
    tests$column <- "p.value"
    is_p <- tests$stat_name == "p.value"
    tests$stat_fmt[is_p] <- vapply(tests$stat[is_p], function(p) pvalue_fun(p), character(1))
    stats <- rbind(stats, tests)
  }
  sel <- stats$variable == variable & (stats$column %in% column | stats$column %in% "p.value")
  if (!any(stats$variable == variable & stats$column %in% column)) {
    abort(
      "The structure of this table does not support the `pattern` and `column` arguments ",
      "both being specified for column \"", column, "\"."
    )
  }
  sub <- stats[sel, , drop = FALSE]
  levels <- unique(sub$variable_level[!is.na(sub$variable_level)])
  if (!is.null(level)) {
    if (!length(levels)) {
      abort("Column \"", column, "\" has no levels for variable \"", variable, "\"; drop the `level` argument.")
    }
    if (!level %in% levels) {
      abort("The `level` argument must be one of ", paste0("\"", levels, "\"", collapse = ", "), ".")
    }
    sub <- sub[is.na(sub$variable_level) | sub$variable_level == level, , drop = FALSE]
  } else if (length(levels) > 1L) {
    sub <- sub[is.na(sub$variable_level), , drop = FALSE]
  }
  values <- stats::setNames(as.list(sub$stat_fmt), sub$stat_name)
  requested <- extract_braces(pattern)[[1]]
  unknown <- setdiff(requested, names(values))
  if (length(unknown)) {
    abort(
      "Statistic", if (length(unknown) > 1L) "s" else "", " ",
      paste0("\"", unknown, "\"", collapse = ", "), " not available for this cell. ",
      "Available: ", paste0("\"", unique(names(values)), "\"", collapse = ", "), "."
    )
  }
  sub_braces(pattern, values)
}
