#' Add variance inflation factors
#'
#' Adds the variance inflation factor (VIF) of each term of the model, or,
#' when a term has more than one coefficient, the generalized VIF (GVIF),
#' its degrees of freedom and the adjusted GVIF, `GVIF^(1/(2 df))`, on the
#' label rows of a [tbl_regression()] table. The factors are the ones
#' `car::vif()` reports, computed here in base R from the model's coefficient
#' covariance: for each term, the determinant of the correlation matrix of
#' its coefficients times that of the other coefficients, over the
#' determinant of the whole, after an intercept is set aside. A model with a
#' single term or aliased coefficients is an error.
#'
#' @param x (`tbl_regression`)\cr A regression table.
#' @param statistic (`character`)\cr The columns to add: `"VIF"` when every
#'   term has one coefficient, or any of `"GVIF"`, `"aGVIF"` and `"df"`
#'   otherwise, in the order given. Default is `NULL`, the factors the model
#'   has: `"VIF"`, or `"GVIF"` and `"aGVIF"`.
#' @param estimate_fun (`function`)\cr Formats the factors. Default is
#'   `label_style_sigfig(digits = 2)`.
#'
#' @return The table with one column per statistic.
#' @family regression tables
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' lm(age ~ grade + marker, trial) |>
#'   tbl_regression() |>
#'   add_vif()
#'
#' # Example 2 ----------------------------------
#' lm(age ~ grade + marker, trial) |>
#'   tbl_regression() |>
#'   add_vif(c("aGVIF", "df"))
add_vif <- function(x, statistic = NULL, estimate_fun = label_style_sigfig(digits = 2)) {
  if (!inherits(x, "tbl_regression") || inherits(x, "tbl_uvregression")) {
    abort("The `x` argument must be a `tbl_regression` table, not ", class_label(x), ".")
  }
  updated_call_list <- c(x$call_list, list(add_vif = match.call()))
  check_character(statistic, allow_null = TRUE)
  check_function(estimate_fun)

  results <- vif_terms(x$inputs$x)
  available <- if (all(results$df == 1)) "VIF" else c("GVIF", "df", "aGVIF")
  if (is.null(statistic)) {
    statistic <- intersect(available, c("VIF", "GVIF", "aGVIF"))
  }
  unknown <- setdiff(statistic, available)
  if (length(unknown)) {
    abort(
      "The `statistic` argument must be one of ", paste0("\"", available, "\"", collapse = ", "),
      ", not \"", unknown[1], "\"."
    )
  }
  if ("VIF" %in% available) {
    results <- data.frame(term = results$term, VIF = results$GVIF, stringsAsFactors = FALSE)
  }
  x$stats$add_vif <- results

  x <- modify_table_body(x, function(body) {
    idx <- match(body$variable, results$term)
    for (s in statistic) {
      body[[s]] <- ifelse(body$row_type == "label", results[[s]][idx], NA_real_)
    }
    body
  })
  for (s in statistic) {
    x <- .modify_table_styling(
      x, s, hide = FALSE,
      label = switch(s, VIF = "**VIF**", GVIF = "**GVIF**", aGVIF = "**Adjusted GVIF**", df = "**df**"),
      footnote = switch(s, aGVIF = "GVIF^[1/(2*df)]"),
      footnote_abbrev = switch(
        s,
        VIF = "VIF = Variance Inflation Factor",
        GVIF = "GVIF = Generalized Variance Inflation Factor",
        aGVIF = "GVIF = Generalized Variance Inflation Factor",
        df = "df = degrees of freedom"
      ),
      fmt_fun = if (s == "df") style_number else estimate_fun
    )
  }
  x <- fill_header_stats(x)
  x$call_list <- updated_call_list
  x
}

# The generalized variance inflation factors of a model's terms, as
# car::vif() computes them (Fox & Monette 1992): with R the correlation
# matrix of the coefficient covariance without the intercept, a term's GVIF
# is det(R[s, s]) det(R[-s, -s]) / det(R) over its coefficient positions s.
# A model without an intercept, such as coxph, uses every coefficient; car
# warns about it and gtsummary swallows the warning.
vif_terms <- function(model) {
  coefs <- stats::coef(model)
  if (anyNA(coefs)) {
    abort("`add_vif()` cannot compute variance inflation factors: the model has aliased coefficients.")
  }
  v <- stats::vcov(model)
  assign <- attr(stats::model.matrix(model), "assign")
  if (is.list(assign)) {
    assign <- rep(seq_along(assign), lengths(assign))
  }
  if (identical(names(coefs)[1], "(Intercept)")) {
    v <- v[-1, -1, drop = FALSE]
    assign <- assign[-1]
  }
  terms <- labels(stats::terms(model))
  if (length(terms) < 2L) {
    abort("`add_vif()` needs a model with at least two terms.")
  }
  R <- stats::cov2cor(v)
  det_R <- det(R)
  gvif <- vapply(seq_along(terms), function(i) {
    s <- which(assign == i)
    det(as.matrix(R[s, s])) * det(as.matrix(R[-s, -s])) / det_R
  }, numeric(1))
  df <- vapply(seq_along(terms), function(i) sum(assign == i), numeric(1))
  data.frame(term = terms, GVIF = gvif, df = df, aGVIF = gvif^(1 / (2 * df)), stringsAsFactors = FALSE)
}
