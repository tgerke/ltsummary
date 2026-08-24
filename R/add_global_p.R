#' Add a global p-value for each variable
#'
#' @description
#' Replaces the p-values of a regression table with one p-value per
#' variable: a type III test of the hypothesis that all the coefficients of
#' the variable are zero, which is what `car::Anova(type = "III")` computes
#' and what gtsummary reports. The default `anova_fun`, [global_pvalue_fun()],
#' computes the tests in base R:
#' - `lm`: Wald F test on the variable's coefficients, equal to the F test
#'   from refitting without the variable's columns;
#' - `glm`: likelihood-ratio test from refitting without the variable
#'   (`drop1()` with the deviance scaled by the dispersion);
#' - `coxph`: likelihood-ratio test from refitting without the variable
#'   (`survival::coxph()` on the model matrix).
#'
#' @param x (`tbl_regression`, `tbl_uvregression`)\cr A regression table.
#'   For `tbl_uvregression`, the table must have been built with `y`.
#' @param include ([selector][select_helpers])\cr Variables to compute a
#'   global p-value for. Default is `everything()`.
#' @param keep (`scalar logical`)\cr Whether to keep the p-values of the
#'   individual levels. Default is `FALSE`, which blanks them.
#' @param anova_fun (`function`)\cr Function that takes a model and `type` and
#'   returns a data frame with a `term` column naming the variables and a
#'   `p.value` column. Default is [global_pvalue_fun()].
#' @param type (`string`)\cr Passed to `anova_fun`. Default is `"III"`; the
#'   built-in function accepts `"III"` and `"II"` (`"II"` drops each term
#'   from the model formula with [stats::drop1()], which respects
#'   marginality).
#' @param ... Passed to `anova_fun`.
#'
#' @return The table with the global p-values in the `p.value` column.
#' @family regression tables
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' glm(response ~ age + grade + trt, trial, family = binomial) |>
#'   tbl_regression(exponentiate = TRUE) |>
#'   add_global_p()
#'
#' # Example 2 ----------------------------------
#' # keep the level p-values as well
#' lm(marker ~ age + grade, trial) |>
#'   tbl_regression() |>
#'   add_global_p(keep = TRUE)
add_global_p <- function(x, include = everything(), keep = FALSE, anova_fun = global_pvalue_fun,
                         type = "III", ...) {
  check_ltsummary(x)
  UseMethod("lts_add_global_p")
}

#' @exportS3Method
#' @noRd
lts_add_global_p.tbl_regression <- function(x, include = everything(), keep = FALSE,
                                            anova_fun = global_pvalue_fun, type = "III", ...) {
  updated_call_list <- c(x$call_list, list(add_global_p = match.call()))
  env <- parent.frame()
  if (missing(type)) type <- theme_element("add_global_p-str:type", type)
  check_scalar_logical(keep)
  check_function(anova_fun)
  if (inherits(x, "tbl_uvregression") && !is.null(x$inputs$x)) {
    abort("`add_global_p()` does not support `tbl_uvregression(x=)` objects.")
  }
  meta <- table_meta(x)
  include <- eval_select(substitute(include), meta$name, env = env, meta = meta, arg = "include")
  include <- setdiff(include, meta$name[meta$var_type %in% "intercept"])
  if (!length(include)) {
    return(x)
  }

  results <- if (inherits(x, "tbl_uvregression")) {
    do.call(rbind, lapply(include, function(variable) {
      res <- run_anova_fun(anova_fun, x$tbls[[variable]]$inputs$x, type, variable, ...)
      res[res$term == variable, , drop = FALSE]
    }))
  } else {
    res <- run_anova_fun(anova_fun, x$inputs$x, type, NULL, ...)
    res[res$term %in% include, , drop = FALSE]
  }
  x$stats$add_global_p <- results

  if (!"p.value" %in% names(x$table_body)) {
    x <- modify_table_body(x, function(body) {
      body$p.value <- NA_real_
      body
    })
    x <- .modify_table_styling(
      x, "p.value", label = paste0("**", translate_string("p-value"), "**"), hide = FALSE,
      fmt_fun = x$inputs$pvalue_fun
    )
  }
  x <- modify_table_body(x, function(body) {
    idx <- match(body$variable, results$term)
    global <- ifelse(body$row_type == "label", results$p.value[idx], NA_real_)
    body$p.value <- ifelse(is.na(global), body$p.value, global)
    if (!keep) body$p.value[body$row_type == "level"] <- NA_real_
    body
  })
  x$call_list <- updated_call_list
  x
}

#' @exportS3Method
#' @noRd
lts_add_global_p.tbl_uvregression <- lts_add_global_p.tbl_regression

run_anova_fun <- function(anova_fun, model, type, variable, ...) {
  res <- tryCatch(
    if (identical(anova_fun, global_pvalue_fun)) anova_fun(model, type = type, ...) else anova_fun(model, ...),
    error = function(e) {
      abort(
        "There was an error running `anova_fun`", if (!is.null(variable)) paste0(" for variable \"", variable, "\""),
        ". ", conditionMessage(e)
      )
    }
  )
  if (!is.data.frame(res) || !all(c("term", "p.value") %in% names(res))) {
    abort("The result of `anova_fun` must be a data frame with `term` and `p.value` columns.")
  }
  res$term <- as.character(res$term)
  res
}

#' Global p-values in base R
#'
#' The default `anova_fun` of [add_global_p()]. For every term of the model
#' formula it tests that all the term's coefficients are zero, with the
#' statistic `car::Anova()` uses for the model class: an F test for `lm`, a
#' likelihood-ratio test for `glm` and `coxph`. Other model classes use a
#' Wald chi-square test from `vcov()`.
#'
#' @param x (regression model)\cr A fitted model.
#' @param type (`string`)\cr `"III"` (the default) tests each term with
#'   every other term kept in the model; `"II"` tests each term that can be
#'   dropped while respecting marginality, with [stats::drop1()].
#' @param ... Not used.
#'
#' @return A data frame with the columns `term`, `df`, `statistic` and
#'   `p.value`, one row per term.
#' @family regression tables
#' @export
#' @examples
#' global_pvalue_fun(glm(response ~ age + grade, trial, family = binomial))
global_pvalue_fun <- function(x, type = "III", ...) {
  type <- as.character(type)
  type <- arg_match(type, c("III", "II", "3", "2"))
  if (type %in% c("II", "2")) {
    return(global_pvalue_type2(x))
  }
  terms <- attr(stats::terms(x), "term.labels")
  if (inherits(x, "coxph")) {
    return(global_pvalue_coxph(x, terms))
  }
  if (inherits(x, "glm")) {
    return(global_pvalue_glm(x, terms))
  }
  design <- model_design(x)
  coefs <- stats::coef(x)
  V <- stats::vcov(x)
  rows <- lapply(seq_along(terms), function(i) {
    cols <- design$columns[design$assign == i]
    cols <- cols[!is.na(coefs[cols])]
    if (!length(cols)) {
      return(data.frame(term = terms[i], df = 0, statistic = NA_real_, p.value = NA_real_, stringsAsFactors = FALSE))
    }
    b <- coefs[cols]
    chisq <- as.numeric(t(b) %*% solve(V[cols, cols, drop = FALSE]) %*% b)
    if (inherits(x, "lm")) {
      f <- chisq / length(cols)
      data.frame(
        term = terms[i], df = length(cols), statistic = f,
        p.value = stats::pf(f, length(cols), stats::df.residual(x), lower.tail = FALSE), stringsAsFactors = FALSE
      )
    } else {
      data.frame(
        term = terms[i], df = length(cols), statistic = chisq,
        p.value = stats::pchisq(chisq, length(cols), lower.tail = FALSE), stringsAsFactors = FALSE
      )
    }
  })
  out <- do.call(rbind, rows)
  rownames(out) <- NULL
  out
}

# car's Anova_III_LR_glm(): drop1() on each term, deviances scaled by the
# dispersion
global_pvalue_glm <- function(x, terms) {
  dispersion <- summary(x)$dispersion
  deviance <- stats::deviance(x) / dispersion
  rows <- lapply(terms, function(term) {
    d1 <- stats::drop1(x, scope = stats::as.formula(paste("~", term)))
    df <- d1$Df[2]
    lr <- if (df == 0) NA_real_ else d1$Deviance[2] / dispersion - deviance
    data.frame(term = term, df = df, statistic = lr, p.value = stats::pchisq(lr, df, lower.tail = FALSE),
               stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)
  rownames(out) <- NULL
  out
}

# car's Anova_III_LR_coxph(): refit on the model matrix without the term's
# columns
global_pvalue_coxph <- function(x, terms) {
  if (!requireNamespace("survival", quietly = TRUE)) {
    abort("The survival package is required for global p-values of a `coxph` model.")
  }
  design <- model_design(x)
  y <- x$y %||% stats::model.response(design$frame)
  loglik1 <- x$loglik[2]
  rows <- lapply(seq_along(terms), function(i) {
    cols <- which(design$assign == i)
    df <- length(cols)
    if (!df) {
      return(data.frame(term = terms[i], df = 0, statistic = NA_real_, p.value = NA_real_, stringsAsFactors = FALSE))
    }
    X <- design$matrix[, -cols, drop = FALSE]
    fit <- if (ncol(X)) {
      survival::coxph(y ~ X, method = x$method, weights = design$weights)
    } else {
      survival::coxph(y ~ 1, method = x$method, weights = design$weights)
    }
    loglik0 <- fit$loglik[length(fit$loglik)]
    lr <- -2 * (loglik0 - loglik1)
    data.frame(term = terms[i], df = df, statistic = lr, p.value = stats::pchisq(lr, df, lower.tail = FALSE),
               stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)
  rownames(out) <- NULL
  out
}

global_pvalue_type2 <- function(x) {
  test <- if (inherits(x, "glm") || inherits(x, "coxph")) "Chisq" else "F"
  d1 <- stats::drop1(x, test = test)
  d1 <- d1[rownames(d1) != "<none>", , drop = FALSE]
  stat <- intersect(c("LRT", "F value", "Chisq"), names(d1))[1]
  p <- intersect(c("Pr(>Chi)", "Pr(>F)", "Pr(>Chisq)"), names(d1))[1]
  data.frame(
    term = rownames(d1), df = d1$Df, statistic = d1[[stat]], p.value = d1[[p]],
    stringsAsFactors = FALSE, row.names = NULL
  )
}

#' @exportS3Method
#' @noRd
lts_add_global_p.default <- function(x, ...) {
  abort("`add_global_p()` is available for `tbl_regression` and `tbl_uvregression` tables, not ", class_label(x), ".")
}
