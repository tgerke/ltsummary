#' Add a column of q-values to account for multiple comparisons
#'
#' Adjusts the p-values of a table for multiple comparisons with
#' [stats::p.adjust()] and adds them as a `q.value` column, with a footnote
#' naming the method.
#'
#' @param x (`ltsummary`)\cr A table with a `p.value` column, e.g. from
#'   [add_p()] or [tbl_regression()].
#' @param method (`string`)\cr A method of [stats::p.adjust()]: `"fdr"` (the
#'   default), `"holm"`, `"hochberg"`, `"hommel"`, `"bonferroni"`, `"BH"`,
#'   `"BY"` or `"none"`.
#' @param pvalue_fun (`function`)\cr Function that formats the q-values.
#'   Default is the function that formats the p-value column.
#'
#' @return The table with a `q.value` column.
#' @family add statistics
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_summary(by = trt, include = c(age, grade, response)) |>
#'   add_p() |>
#'   add_q()
#'
#' # Example 2 ----------------------------------
#' glm(response ~ age + grade + trt, trial, family = binomial) |>
#'   tbl_regression(exponentiate = TRUE) |>
#'   add_global_p() |>
#'   add_q(method = "bonferroni")
add_q <- function(x, method = "fdr", pvalue_fun = NULL) {
  check_ltsummary(x)
  updated_call_list <- c(x$call_list, list(add_q = match.call()))
  method <- arg_match(method, stats::p.adjust.methods)
  check_function(pvalue_fun, allow_null = TRUE)
  if (!"p.value" %in% names(x$table_body)) {
    abort("There is no p-value column. `x$table_body` must have a column called \"p.value\".")
  }
  pvalue_fun <- pvalue_fun %||% theme_element("add_q-arg:pvalue_fun") %||%
    theme_element("pkgwide-fn:pvalue_fun")
  if (is.null(pvalue_fun)) {
    fmt <- x$table_styling$fmt_fun
    fmt <- fmt[fmt$column == "p.value", , drop = FALSE]
    pvalue_fun <- if (nrow(fmt)) fmt$fmt_fun[[nrow(fmt)]] else label_style_pvalue()
  }
  q.value <- stats::p.adjust(x$table_body$p.value, method = method)
  x <- modify_table_body(x, function(body) {
    body$q.value <- q.value
    body
  })
  x <- .modify_table_styling(
    x, "q.value", label = paste0("**", translate_string("q-value"), "**"), hide = FALSE,
    footnote = translate_string(add_q_method_label(method)), fmt_fun = pvalue_fun
  )
  x <- fill_header_stats(x)
  x$call_list <- updated_call_list
  x
}

add_q_method_label <- function(method) {
  switch(method,
    holm = "Holm correction for multiple testing",
    hochberg = "Hochberg correction for multiple testing",
    hommel = "Hommel correction for multiple testing",
    bonferroni = "Bonferroni correction for multiple testing",
    BH = "Benjamini & Hochberg correction for multiple testing",
    BY = "Benjamini & Yekutieli correction for multiple testing",
    fdr = "False discovery rate correction for multiple testing",
    none = "No correction for multiple testing"
  )
}
