#' Combine terms
#'
#' Combine terms from a regression model into a single row of the table. The
#' p-value comes from [stats::anova()] comparing the full model against the
#' reduced model without the combined terms; the combined row shows no
#' estimate or confidence interval.
#'
#' @param x (`tbl_regression`)\cr A `tbl_regression` object.
#' @param formula_update (`formula`)\cr Formula update passed to
#'   [stats::update()]. The updated formula constructs the reduced model,
#'   which is then passed to [stats::anova()] to calculate the p-value of the
#'   removed terms. See the `formula.` argument of [stats::update()] for the
#'   syntax.
#' @param label (`string`)\cr Optional label of the combined row.
#' @param ... Additional arguments passed to [stats::anova()], e.g.
#'   `test = "LRT"`.
#'
#' @return An ltsummary object.
#' @family regression tables
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # logistic regression with a likelihood ratio test of the two marker terms;
#' # the models must be fit to the same rows, so keep complete cases only
#' trial_complete <- na.omit(trial[c("response", "marker", "grade")])
#' glm(response ~ marker + I(marker^2) + grade, trial_complete,
#'     family = binomial) |>
#'   tbl_regression(label = grade ~ "Grade", exponentiate = TRUE) |>
#'   combine_terms(
#'     formula_update = . ~ . - marker - I(marker^2),
#'     label = "Marker (non-linear terms)",
#'     test = "LRT"
#'   )
combine_terms <- function(x, formula_update, label = NULL, ...) {
  check_class(x, "tbl_regression", arg = "x")
  if (missing(formula_update)) {
    abort("The `formula_update` argument cannot be missing.")
  }
  check_class(formula_update, "formula")
  check_string(label, allow_null = TRUE)
  updated_call_list <- c(x$call_list, list(combine_terms = match.call()))

  anova_error <- function(e) {
    abort(
      "There was an error calculating the combined terms p-value. There are ",
      "two common causes: the model type is not supported by `stats::anova()`, ",
      "or the full and reduced models were estimated on different numbers of ",
      "observations. The error was: ", conditionMessage(e)
    )
  }
  # the refit call is evaluated in the model formula's environment, where the
  # model's data lives; update()'s own evaluation in the calling frame loses
  # it when the model was fit inside a function (gtsummary errors there)
  reduced_model <- tryCatch(
    eval(
      stats::update(x$inputs$x, formula. = formula_update, evaluate = FALSE),
      environment(stats::formula(x$inputs$x)) %||% parent.frame()
    ),
    error = anova_error
  )
  anova_tbl <- tryCatch(
    as.data.frame(stats::anova(x$inputs$x, reduced_model, ...)),
    error = anova_error
  )
  # anova.lm reports "Pr(>F)", anova.glm "Pr(>Chi)", anova.coxph "Pr(>|Chi|)"
  # or "P(>|Chi|)" depending on the survival version
  pcol <- grep("^P(r)?\\(>", names(anova_tbl))
  anova_p <- if (length(pcol)) stats::na.omit(anova_tbl[[pcol[length(pcol)]]]) else numeric(0)
  if (!length(anova_p)) {
    abort(
      "The output from `stats::anova()` did not contain a p-value. This may ",
      "happen when there is no default method; use the `test` argument to ",
      "specify one, e.g. `test = \"LRT\"`."
    )
  }
  anova_p <- anova_p[length(anova_p)]

  new_model_tbl <- tbl_regression(
    x = reduced_model,
    label = x$inputs$label,
    exponentiate = x$inputs$exponentiate,
    include = any_of(x$inputs$include),
    show_single_row = any_of(x$inputs$show_single_row),
    conf.level = x$inputs$conf.level,
    intercept = x$inputs$intercept,
    estimate_fun = x$inputs$estimate_fun,
    pvalue_fun = x$inputs$pvalue_fun,
    tidy_fun = x$inputs$tidy_fun
  )

  if (!"p.value" %in% names(x$table_body)) {
    x <- modify_table_body(x, function(body) {
      body$p.value <- NA_real_
      body
    })
    x <- .modify_table_styling(
      x, "p.value", label = paste0("**", translate_string("p-value"), "**"),
      fmt_fun = x$inputs$pvalue_fun, hide = FALSE
    )
  }

  # rows of the full table absent from the reduced table are collapsed into
  # the first of them; NA keys match each other, as paste() writes them "NA"
  keys <- c("variable", "var_type", "row_type", "reference_row", "label")
  body <- x$table_body
  body_keys <- do.call(paste, c(body[keys], list(sep = "\r")))
  refit_keys <- do.call(paste, c(new_model_tbl$table_body[keys], list(sep = "\r")))
  collapse <- !(body_keys %in% refit_keys)
  if (any(collapse)) {
    first <- which(collapse)[1]
    for (col in intersect(c("estimate", "conf.low", "conf.high"), names(body))) {
      body[[col]][first] <- NA
    }
    body$p.value[first] <- anova_p
    body$row_type[first] <- "label"
    if (!is.null(label)) {
      body$label[first] <- label
    }
    keep <- !collapse
    keep[first] <- TRUE
    body <- body[keep, , drop = FALSE]
    rownames(body) <- NULL
    x <- modify_table_body(x, function(b) body)
  }
  x$call_list <- updated_call_list
  x
}
