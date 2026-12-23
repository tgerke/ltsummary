#' Regression model summary table
#'
#' @description
#' Creates a table of regression model results. The table shows the
#' estimate (a coefficient, or an odds, hazard or rate ratio when
#' `exponentiate = TRUE`), its confidence interval and p-value for every term,
#' with categorical variables shown one level per row and a reference row
#' for the reference level. `lm`, `glm` and `coxph` models are tidied in base
#' R; other model classes go through `tidy_fun`, or through `broom::tidy()`
#' when broom is installed.
#'
#' @param x (regression model)\cr A fitted model, e.g. from [stats::lm()],
#'   [stats::glm()] or `survival::coxph()`.
#' @param label ([formula-list][syntax])\cr Variable labels, e.g.
#'   `list(age ~ "Age, years")`. The default for each variable is its `label`
#'   attribute in the model data, or the variable name when there is none.
#' @param exponentiate (`scalar logical`)\cr Whether to exponentiate the
#'   coefficient estimates and their confidence limits. Default is `FALSE`.
#' @param include ([selector][select_helpers])\cr Variables to include in the
#'   table. Default is `everything()`.
#' @param show_single_row ([selector][select_helpers])\cr Dichotomous
#'   variables to show on a single row (the row of the non-reference level,
#'   labelled with the variable label) instead of a label row, a reference
#'   row and a level row. Default is `NULL`.
#' @param conf.level (`scalar numeric`)\cr Confidence level of the interval.
#'   Default is `0.95`.
#' @param intercept (`scalar logical`)\cr Whether to include the intercept.
#'   Default is `FALSE`.
#' @param estimate_fun (`function`)\cr Function that formats the estimate and
#'   the confidence limits. Default is [label_style_sigfig()] when
#'   `exponentiate = FALSE` and [label_style_ratio()] when it is `TRUE`.
#' @param pvalue_fun (`function`)\cr Function that formats p-values. Default
#'   is `label_style_pvalue(digits = 1)`.
#' @param tidy_fun (`function`)\cr A tidier with the signature of
#'   `broom::tidy()`, `function(x, conf.int, conf.level, exponentiate)`,
#'   returning a data frame with a `term` column and `estimate`, `std.error`,
#'   `statistic`, `p.value`, `conf.low` and `conf.high` columns. Default is
#'   `NULL`, which uses the built-in tidier for `lm`, `glm` and `coxph` models
#'   and `broom::tidy()` for anything else.
#' @param add_estimate_to_reference_rows (`scalar logical`)\cr Whether to show
#'   the reference estimate (`0`, or `1` when exponentiated) on reference
#'   rows. Default is `FALSE`.
#' @param conf.int (`scalar logical`)\cr Whether to compute and show the
#'   confidence interval. Default is `TRUE`.
#' @param ... Not used.
#'
#' @section Variables, levels and labels:
#' Terms are mapped to the variables of the model formula through the
#' model matrix. A factor, character or logical variable is shown as a label
#' row followed by one row per level, with the reference level of treatment
#' contrasts (the first level; the last for `contr.SAS` and `contr.sum`)
#' shown as a reference row with no estimate. Variables coded with Helmert,
#' polynomial or custom contrasts keep the coefficient names as labels and
#' have no reference row. Interaction terms are labelled by their parts
#' joined with `" * "`. A term that spans several columns, such as
#' `splines::ns(age, 3)`, gets a label row and one row per column.
#'
#' @section Confidence intervals:
#' `lm` models use [stats::confint()] (t distribution). `glm` models use the
#' profile-likelihood interval of `stats::confint()`, the interval
#' `broom::tidy()` and gtsummary report; it is computed by stats from R 4.4
#' and by MASS before that. `coxph` models use Wald intervals from the
#' variance matrix, again as broom does.
#'
#' @return A `tbl_regression` object, which is an [ltsummary object][as_ltsummary]
#'   with the model kept in `x$inputs$x`, the total `N` and, for models with
#'   events, `N_event`.
#'
#' @section Why this is not an S3 generic:
#' gtsummary's `tbl_regression()` is a generic with a default method. When
#' both packages are attached, a method named `tbl_regression.default` in
#' ltsummary would be found by gtsummary's generic as well, because R looks
#' along the search path before the generic's own method registry. ltsummary
#' therefore exposes one plain function; model classes without a built-in
#' tidier are supported through `tidy_fun`.
#' @family regression tables
#' @family table builders
#' @seealso The
#'   [tbl_regression() tutorial](https://tgerke.github.io/ltsummary/articles/tbl_regression.html)
#'   walks through the options; [tbl_uvregression()] builds one table of
#'   univariable models.
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # logistic regression with odds ratios
#' glm(response ~ age + grade, trial, family = binomial) |>
#'   tbl_regression(exponentiate = TRUE)
#'
#' # Example 2 ----------------------------------
#' # linear regression with treatment on a single row; its label says which
#' # level is compared with which
#' lm(marker ~ age + trt + grade, trial) |>
#'   tbl_regression(
#'     show_single_row = trt,
#'     label = list(trt = "Drug B vs. Drug A", grade = "Tumor grade")
#'   )
#'
#' # Example 3 ----------------------------------
#' # Cox model with hazard ratios and the number of events
#' if (requireNamespace("survival", quietly = TRUE)) {
#'   survival::coxph(survival::Surv(ttdeath, death) ~ age + grade, trial) |>
#'     tbl_regression(exponentiate = TRUE) |>
#'     add_nevent() |>
#'     bold_labels()
#' }
tbl_regression <- function(x,
                           label = NULL,
                           exponentiate = FALSE,
                           include = everything(),
                           show_single_row = NULL,
                           conf.level = 0.95,
                           intercept = FALSE,
                           estimate_fun = ifelse(exponentiate, label_style_ratio(), label_style_sigfig()),
                           pvalue_fun = label_style_pvalue(digits = 1),
                           tidy_fun = NULL,
                           add_estimate_to_reference_rows = FALSE,
                           conf.int = TRUE,
                           ...) {
  call <- match.call()
  env <- parent.frame()
  if (missing(x)) {
    abort("The `x` argument cannot be missing.")
  }
  # theme defaults; estimate_fun evaluates its own default first because it
  # depends on `exponentiate`
  if (missing(conf.level)) conf.level <- theme_element("tbl_regression-arg:conf.level", conf.level)
  if (missing(conf.int)) conf.int <- theme_element("tbl_regression-arg:conf.int", conf.int)
  if (missing(estimate_fun)) estimate_fun <- theme_element("tbl_regression-arg:estimate_fun", estimate_fun)
  if (missing(pvalue_fun)) pvalue_fun <- theme_element("pkgwide-fn:pvalue_fun", pvalue_fun)
  if (missing(add_estimate_to_reference_rows)) {
    add_estimate_to_reference_rows <- theme_element(
      "tbl_regression-arg:add_estimate_to_reference_rows", add_estimate_to_reference_rows
    )
  }
  check_scalar_logical(exponentiate)
  check_scalar_logical(intercept)
  check_scalar_logical(add_estimate_to_reference_rows)
  check_scalar_logical(conf.int)
  check_conf_level(conf.level)
  check_function(estimate_fun)
  check_function(pvalue_fun)
  check_function(tidy_fun, allow_null = TRUE)

  tidy <- tidy_model(x, conf.int = conf.int, conf.level = conf.level, exponentiate = exponentiate,
                     tidy_fun = tidy_fun)
  design <- model_design(x)
  meta <- tidy_meta(x, tidy)
  include <- eval_select(substitute(include), meta$name, env = env, meta = meta, arg = "include")
  include <- setdiff(include, meta$name[meta$var_type == "intercept"])
  show_single_row <- eval_select(substitute(show_single_row), meta$name, env = env, meta = meta,
                                 arg = "show_single_row")
  label <- resolve_formula_list(label, meta$name, env = env, arg = "label", meta = meta)
  check_formula_list_values(label, "label", function(v) is.character(v) && length(v) == 1L && !is.na(v), "a string")

  body <- tidy_terms(
    x, tidy, label = label, include = include, show_single_row = show_single_row,
    intercept = intercept, add_estimate_to_reference_rows = add_estimate_to_reference_rows,
    exponentiate = exponentiate
  )
  coef_type <- coefficients_type(x)
  events <- if (!is.null(design)) model_events(x, design)
  N_obs <- if (!is.null(design)) sum(design$weights) else tryCatch(stats::nobs(x), error = function(e) NA_real_)
  body$N_obs <- N_obs
  body$N <- N_obs
  if (!is.null(events)) {
    body$N_event <- events$N_event
    body$nevent <- events$N_event
  }
  body$coefficients_type <- coef_type
  body$coefficients_label <- coefficients_label(coef_type, exponentiate)
  body <- body[c(
    intersect(
      c("variable", "var_label", "var_type", "reference_row", "row_type", "header_row", "N_obs", "N_event",
        "N", "nevent", "coefficients_type", "coefficients_label", "label", "term", "var_class", "var_nlevels",
        "contrasts", "contrasts_type", "n_obs", "n_event", "estimate", "std.error", "statistic"),
      names(body)
    ),
    intersect(c("conf.low", "conf.high", "p.value"), names(body))
  )]

  res <- new_ltsummary(
    body,
    stats = list(tbl_regression = tidy),
    N = N_obs,
    N_event = events$N_event,
    inputs = list(
      x = x, label = label, exponentiate = exponentiate, include = include,
      show_single_row = show_single_row, conf.level = conf.level, intercept = intercept,
      estimate_fun = estimate_fun, pvalue_fun = pvalue_fun, tidy_fun = tidy_fun,
      add_estimate_to_reference_rows = add_estimate_to_reference_rows, conf.int = conf.int
    ),
    call_list = list(tbl_regression = call),
    class = "tbl_regression"
  )
  res <- add_regression_styling(res, estimate_fun, pvalue_fun, conf.level)
  res$table_styling$header$modify_stat_N <- N_obs
  if (!is.null(events)) res$table_styling$header$modify_stat_N_event <- events$N_event
  do.call(theme_element("tbl_regression-fn:addnl-fn-to-run", identity), list(res))
}

check_conf_level <- function(conf.level) {
  if (!is.numeric(conf.level) || length(conf.level) != 1L || is.na(conf.level) ||
      conf.level <= 0 || conf.level >= 1) {
    abort("The `conf.level` argument must be a number between 0 and 1.")
  }
  invisible(conf.level)
}

# Variable metadata for the selectors: the model's terms with their type and
# contrasts, as tbl_regression() will report them.
tidy_meta <- function(x, tidy) {
  body <- tidy_terms(x, tidy, intercept = TRUE)
  vars <- unique(body$variable)
  idx <- match(vars, body$variable)
  data.frame(
    name = vars, var_type = body$var_type[idx], contrasts_type = body$contrasts_type[idx],
    stringsAsFactors = FALSE
  )
}

# gtsummary's default headers, formatting, abbreviations and indentation for
# a regression table (.tbl_regression_default_table_header()).
add_regression_styling <- function(x, estimate_fun, pvalue_fun, conf.level) {
  body <- x$table_body
  ref_rows <- rows_predicate(quote(reference_row %in% TRUE))
  # gtsummary reads the reference-row symbol from the theme, default em dash
  em_dash <- theme_element("tbl_regression-str:ref_row_text", "\u2014")
  x <- .modify_table_styling(x, "label", label = paste0("**", translate_string("Characteristic"), "**"), hide = FALSE)

  label <- body$coefficients_label[1]
  # the theme's coefficient header only replaces the generic labels, as in
  # gtsummary's .estimate_column_labels()
  if (label %in% c("Beta", "exp(Beta)")) {
    label <- theme_element("tbl_regression-str:coef_header", label)
  }
  abbrev <- switch(sub("^log\\((.*)\\)$", "\\1", label),
    OR = "OR = Odds Ratio", HR = "HR = Hazard Ratio", RR = "RR = Relative Risk",
    IRR = "IRR = Incidence Rate Ratio", NULL
  )
  x <- .modify_table_styling(
    x, "estimate", label = paste0("**", translate_string(label), "**"), hide = FALSE,
    footnote_abbrev = if (!is.null(abbrev)) translate_string(abbrev), fmt_fun = estimate_fun
  )
  x <- .modify_table_styling(x, "estimate", rows = ref_rows, missing_symbol = em_dash)

  x <- .modify_table_styling(x, "N", label = paste0("**", translate_string("N"), "**"), fmt_fun = label_style_number())
  x <- .modify_table_styling(
    x, intersect(c("N_obs", "N_event", "n_obs", "n_event"), names(body)), fmt_fun = label_style_number()
  )

  if (all(c("conf.low", "conf.high") %in% names(body))) {
    x <- .modify_table_styling(
      x, "conf.low", hide = FALSE,
      label = paste0("**", style_number(conf.level * 100), "% ", translate_string("CI"), "**"),
      footnote_abbrev = translate_string("CI = Confidence Interval")
    )
    x <- .modify_table_styling(x, "conf.low", rows = ref_rows, missing_symbol = em_dash)
    x <- .modify_table_styling(
      x, "conf.low", rows = rows_predicate(quote(!is.na(conf.low))),
      cols_merge_pattern = paste0("{conf.low}", theme_element("pkgwide-str:ci.sep", ", "), "{conf.high}")
    )
    x <- .modify_table_styling(x, c("conf.low", "conf.high"), fmt_fun = estimate_fun)
  }

  if ("p.value" %in% names(body)) {
    x <- .modify_table_styling(
      x, "p.value", label = paste0("**", translate_string("p-value"), "**"), fmt_fun = pvalue_fun, hide = FALSE
    )
  }
  if ("std.error" %in% names(body)) {
    x <- .modify_table_styling(
      x, "std.error", label = paste0("**", translate_string("SE"), "**"),
      footnote_abbrev = translate_string("SE = Standard Error"), fmt_fun = label_style_sigfig(digits = 3)
    )
    x <- .modify_table_styling(x, "std.error", rows = ref_rows, missing_symbol = em_dash)
  }
  if ("statistic" %in% names(body)) {
    x <- .modify_table_styling(
      x, "statistic", label = paste0("**", translate_string("Statistic"), "**"),
      fmt_fun = label_style_sigfig(digits = 3)
    )
    x <- .modify_table_styling(x, "statistic", rows = ref_rows, missing_symbol = em_dash)
  }

  other_numeric <- setdiff(
    names(body)[vapply(body, is.numeric, logical(1))],
    c("estimate", "conf.low", "conf.high", "p.value", "std.error", "statistic", "N", "N_obs", "N_event", "n_obs", "n_event")
  )
  if (length(other_numeric)) {
    x <- .modify_table_styling(x, other_numeric, fmt_fun = label_style_sigfig(digits = 3))
  }
  x <- .modify_table_styling(
    x, "label", rows = rows_predicate(quote(row_type %in% c("level", "missing"))), indent = 4L
  )
  x
}
