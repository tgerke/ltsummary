#' Add model statistics
#'
#' @description
#' Adds the statistics of the model as a whole, such as R², the
#' log-likelihood and AIC, either as rows at the bottom of the table
#' (`add_glance_table()`) or as a source note (`add_glance_source_note()`).
#' The statistics come from `glance_fun`, by default [glance_fun_s3()], which
#' computes them in base R for `lm`, `glm` and `coxph` models and calls
#' `broom::glance()` for other classes.
#'
#' @param x (`tbl_regression`)\cr A table created with [tbl_regression()].
#' @param include ([selector][select_helpers])\cr Statistics to include,
#'   selected among the columns `glance_fun` returns. Default is
#'   `everything()`.
#' @param label ([formula-list][syntax])\cr Labels for the statistics, e.g.
#'   `list(r.squared ~ "R2")`. The defaults are gtsummary's:
#'   `r.squared` "R²", `adj.r.squared` "Adjusted R²", `sigma` "Sigma",
#'   `statistic` "Statistic", `p.value` "p-value", `logLik` "Log-likelihood",
#'   `deviance` "Deviance", `df.residual` "Residual df", `null.deviance`
#'   "Null deviance", `df.null` "Null df", `nevent` "N events", `concordance`
#'   "c-index", `std.error.concordance` "c-index SE", `nobs` "No. Obs."; any
#'   other statistic is labelled with its name.
#' @param fmt_fun ([formula-list][syntax])\cr Formatting functions for the
#'   statistics. Default formats p-values with `label_style_pvalue(digits = 1)`,
#'   integers and the `df*` statistics with [label_style_number()] and
#'   everything else with `label_style_sigfig(digits = 3)`.
#' @param glance_fun (`function`)\cr Function that returns a one-row data
#'   frame of model statistics. Default is `glance_fun_s3(x$inputs$x)`.
#' @param text_interpret (`string`)\cr How the source note is interpreted,
#'   `"md"` (the default) or `"html"`.
#' @param sep1 (`string`)\cr Separator between a label and its value in the
#'   source note. Default is `" = "`.
#' @param sep2 (`string`)\cr Separator between statistics in the source note.
#'   Default is `"; "`.
#'
#' @return The table with the statistics as rows (`row_type =
#'   "glance_statistic"`) or as a source note.
#' @family regression tables
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' lm(age ~ marker + grade, trial) |>
#'   tbl_regression() |>
#'   add_glance_table(include = c(r.squared, AIC, nobs))
#'
#' # Example 2 ----------------------------------
#' glm(response ~ age + grade, trial, family = binomial) |>
#'   tbl_regression(exponentiate = TRUE) |>
#'   add_glance_source_note(include = c(nobs, AIC), label = list(nobs ~ "N"))
add_glance_table <- function(x,
                             include = everything(),
                             label = NULL,
                             fmt_fun = list(
                               everything() ~ label_style_sigfig(digits = 3),
                               any_of("p.value") ~ label_style_pvalue(digits = 1),
                               c(where(is.integer), starts_with("df")) ~ label_style_number()
                             ),
                             glance_fun = glance_fun_s3(x$inputs$x)) {
  check_regression_table(x, "add_glance_table")
  updated_call_list <- c(x$call_list, list(add_glance_table = match.call()))
  env <- parent.frame()
  prep <- prep_glance_statistics(x, substitute(include), label, fmt_fun, glance_fun, env)
  glance_rows <- prep$rows
  first <- glance_rows$variable[1]
  x$table_styling$horizontal_line_above <- rows_predicate(bquote(
    row_type == "glance_statistic" & variable %in% .(first)
  ))
  x <- modify_table_body(x, function(body) {
    for (col in setdiff(names(body), names(glance_rows))) glance_rows[[col]] <- NA
    rbind(body, glance_rows[names(body)])
  })
  for (i in seq_along(prep$fmt_fun)) {
    fun <- prep$fmt_fun[[i]]
    same <- names(prep$fmt_fun)[vapply(prep$fmt_fun, identical, logical(1), fun)]
    if (names(prep$fmt_fun)[i] != same[1]) next
    x <- .modify_table_styling(
      x, "estimate", rows = rows_predicate(bquote(row_type == "glance_statistic" & variable %in% .(same))),
      fmt_fun = fun
    )
  }
  x$call_list <- updated_call_list
  x
}

#' @rdname add_glance_table
#' @export
add_glance_source_note <- function(x,
                                   include = everything(),
                                   label = NULL,
                                   fmt_fun = list(
                                     everything() ~ label_style_sigfig(digits = 3),
                                     any_of("p.value") ~ label_style_pvalue(digits = 1),
                                     c(where(is.integer), starts_with("df")) ~ label_style_number()
                                   ),
                                   glance_fun = glance_fun_s3(x$inputs$x),
                                   text_interpret = c("md", "html"),
                                   sep1 = " = ",
                                   sep2 = "; ") {
  check_regression_table(x, "add_glance_source_note")
  updated_call_list <- c(x$call_list, list(add_glance_source_note = match.call()))
  env <- parent.frame()
  text_interpret <- arg_match(text_interpret, c("md", "html"))
  check_string(sep1)
  check_string(sep2)
  prep <- prep_glance_statistics(x, substitute(include), label, fmt_fun, glance_fun, env)
  rows <- prep$rows
  formatted <- vapply(seq_len(nrow(rows)), function(i) {
    as.character(prep$fmt_fun[[rows$variable[i]]](rows$estimate[i]))
  }, character(1))
  x <- modify_source_note(
    x, paste(paste(rows$label, formatted, sep = sep1), collapse = sep2), text_interpret = text_interpret
  )
  x$call_list <- updated_call_list
  x
}

check_regression_table <- function(x, fun) {
  check_ltsummary(x)
  if (!inherits(x, "tbl_regression")) {
    abort("`", fun, "()` is available for `tbl_regression` tables, not ", class_label(x), ".")
  }
}

# Evaluate glance_fun, select and label the statistics, resolve the
# formatting functions: one row per statistic, shaped like a table_body.
prep_glance_statistics <- function(x, include, label, fmt_fun, glance_fun, env) {
  check_function(glance_fun)
  glance <- as.data.frame(glance_fun(x$inputs$x), stringsAsFactors = FALSE)
  if (nrow(glance) != 1L) {
    abort("The `glance_fun` function must return a data frame with one row.")
  }
  statistics <- eval_select(include, names(glance), env = env, data = glance, arg = "include")
  if (!length(statistics)) {
    abort("The `include` argument cannot be empty.")
  }
  glance <- glance[statistics]
  label <- resolve_formula_list(label, statistics, env = env, arg = "label", data = glance)
  check_formula_list_values(label, "label", function(v) is.character(v) && length(v) == 1L && !is.na(v), "a string")
  fmt_fun <- resolve_formula_list(fmt_fun, statistics, env = env, arg = "fmt_fun", data = glance)
  check_formula_list_values(fmt_fun, "fmt_fun", is.function, "a function")
  fmt_fun <- fill_formula_defaults(fmt_fun, statistics, function(nm) label_style_sigfig(digits = 3))
  labels <- vapply(statistics, function(s) label[[s]] %||% glance_labels[[s]] %||% s, character(1))
  rows <- data.frame(
    variable = statistics, var_label = unname(labels), row_type = "glance_statistic", label = unname(labels),
    estimate = vapply(glance, as.numeric, numeric(1)), stringsAsFactors = FALSE, row.names = NULL
  )
  list(rows = rows, fmt_fun = fmt_fun)
}

glance_labels <- list(
  r.squared = "R\u00b2", adj.r.squared = "Adjusted R\u00b2", p.value = "p-value", logLik = "Log-likelihood",
  statistic = "Statistic", df.residual = "Residual df", null.deviance = "Null deviance", df.null = "Null df",
  nevent = "N events", concordance = "c-index", std.error.concordance = "c-index SE", nobs = "No. Obs.",
  deviance = "Deviance", sigma = "Sigma"
)

#' Model statistics for add_glance_table()
#'
#' Returns the function that computes the statistics of a model for
#' [add_glance_table()] and [add_glance_source_note()]: a base-R function
#' with the columns of `broom::glance()` for `lm`, `glm` and `coxph` models,
#' and `broom::glance()` itself for other classes (broom must then be
#' installed). To report other statistics, pass a function to the
#' `glance_fun` argument of those functions instead.
#'
#' @param x (regression model)\cr A fitted model.
#' @param ... Not used.
#'
#' @return A function that takes a model and returns a one-row data frame.
#' @family regression tables
#' @export
#' @examples
#' glance_fun_s3(lm(age ~ marker, trial))(lm(age ~ marker, trial))
glance_fun_s3 <- function(x, ...) {
  if (inherits(x, c("coxph", "glm", "lm"))) {
    return(glance_model)
  }
  if (!requireNamespace("broom", quietly = TRUE)) {
    abort("The broom package is required to compute the statistics of a model of class ", class_label(x), ".")
  }
  broom::glance
}

# broom::glance() for lm, glm and coxph, in base R and in broom's column order.
glance_model <- function(x) {
  if (inherits(x, "coxph")) {
    s <- summary(x)
    stat <- function(v, i) if (is.null(v)) NA_real_ else unname(v[i])
    return(data.frame(
      n = s$n, nevent = s$nevent,
      statistic.log = stat(s$logtest, 1), p.value.log = stat(s$logtest, 3),
      statistic.sc = stat(s$sctest, 1), p.value.sc = stat(s$sctest, 3),
      statistic.wald = stat(s$waldtest, 1), p.value.wald = stat(s$waldtest, 3),
      statistic.robust = stat(s$robscore, 1), p.value.robust = stat(s$robscore, 3),
      r.squared = stat(s$rsq, 1), r.squared.max = stat(s$rsq, 2),
      concordance = stat(s$concordance, 1), std.error.concordance = stat(s$concordance, 2),
      logLik = as.numeric(stats::logLik(x)), AIC = stats::AIC(x), BIC = stats::BIC(x), nobs = stats::nobs(x)
    ))
  }
  if (inherits(x, "glm")) {
    return(data.frame(
      null.deviance = x$null.deviance, df.null = x$df.null, logLik = as.numeric(stats::logLik(x)),
      AIC = stats::AIC(x), BIC = stats::BIC(x), deviance = stats::deviance(x),
      df.residual = stats::df.residual(x), nobs = stats::nobs(x)
    ))
  }
  s <- summary(x)
  fstat <- s$fstatistic
  data.frame(
    r.squared = s$r.squared, adj.r.squared = s$adj.r.squared, sigma = s$sigma,
    statistic = if (is.null(fstat)) NA_real_ else unname(fstat["value"]),
    p.value = if (is.null(fstat)) NA_real_ else unname(stats::pf(fstat["value"], fstat["numdf"], fstat["dendf"], lower.tail = FALSE)),
    df = if (is.null(fstat)) NA_real_ else unname(fstat["numdf"]),
    logLik = as.numeric(stats::logLik(x)), AIC = stats::AIC(x), BIC = stats::BIC(x),
    deviance = stats::deviance(x), df.residual = stats::df.residual(x), nobs = stats::nobs(x)
  )
}
