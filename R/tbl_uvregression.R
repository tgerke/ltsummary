#' Univariable regression tables
#'
#' @description
#' Fits one regression model per variable and stacks the results in a single
#' table. With `y` the outcome is fixed and each column of `data` in
#' `include` is the predictor in turn; with `x` the predictor is fixed and
#' each column is the outcome in turn. Each model is summarized with
#' [tbl_regression()], so every argument of that function applies.
#'
#' @param data (`data.frame`)\cr A data frame.
#' @param y,x (`string` or bare column name)\cr The outcome (`y`) or the
#'   predictor (`x`) used in every model. Exactly one of the two must be
#'   given. Either can be an expression that is not a column, e.g.
#'   `y = survival::Surv(ttdeath, death)`, passed as a string.
#' @param method (`function` or `string`)\cr The model function, e.g. `lm`,
#'   `glm`, `"glm"` or `survival::coxph`.
#' @param method.args (named `list`)\cr Extra arguments for `method`, e.g.
#'   `list(family = binomial)`.
#' @param include ([selector][select_helpers])\cr Columns of `data` to fit a
#'   model for. Columns named in `x`, `y` or `formula` are left out. Default
#'   is `everything()`.
#' @param hide_n (`scalar logical`)\cr Whether to leave out the `N` column.
#'   Default is `FALSE`.
#' @param formula (`string`)\cr Template of the model formula. `{y}` stands
#'   for the outcome and `{x}` for the predictor; both must appear exactly
#'   once, on their side of the `~`. Default is `"{y} ~ {x}"`; use e.g.
#'   `"{y} ~ {x} + age"` to adjust every model for age.
#' @inheritParams tbl_regression
#' @param ... Passed to [tbl_regression()].
#'
#' @return A `tbl_uvregression` object, an [ltsummary object][as_ltsummary]
#'   whose `tbls` element holds the `tbl_regression` table of each model. The
#'   table is built with [tbl_stack()]'s machinery, so a hidden `tbl_id1`
#'   column of `table_body` records which model each row came from.
#' @inheritSection tbl_regression Why this is not an S3 generic
#' @family regression tables
#' @family table builders
#' @seealso The
#'   [tbl_regression() tutorial](https://tgerke.github.io/ltsummary/articles/tbl_regression.html)
#'   for the two forms side by side.
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # a logistic model for each predictor
#' trial |>
#'   tbl_uvregression(
#'     y = response,
#'     include = c(age, grade, trt),
#'     method = glm,
#'     method.args = list(family = binomial),
#'     exponentiate = TRUE
#'   )
#'
#' # Example 2 ----------------------------------
#' # a linear model for each outcome, with the predictor on a single row
#' trial |>
#'   tbl_uvregression(
#'     x = trt,
#'     include = c(age, marker),
#'     method = lm,
#'     show_single_row = trt
#'   )
tbl_uvregression <- function(data,
                             y = NULL,
                             x = NULL,
                             method,
                             method.args = list(),
                             exponentiate = FALSE,
                             label = NULL,
                             include = everything(),
                             tidy_fun = NULL,
                             hide_n = FALSE,
                             show_single_row = NULL,
                             conf.level = 0.95,
                             estimate_fun = ifelse(exponentiate, label_style_ratio(), label_style_sigfig()),
                             pvalue_fun = label_style_pvalue(digits = 1),
                             formula = "{y} ~ {x}",
                             add_estimate_to_reference_rows = FALSE,
                             conf.int = TRUE,
                             ...) {
  call <- match.call()
  env <- parent.frame()
  if (missing(data)) {
    abort("The `data` argument cannot be missing.")
  }
  check_data_frame(data)
  if (missing(method)) {
    abort("The `method` argument cannot be missing.")
  }
  if (is.character(method)) {
    method <- match.fun(method)
  }
  check_function(method)
  if (!is.list(method.args) || (length(method.args) && is.null(names(method.args)))) {
    abort("The `method.args` argument must be a named list.")
  }
  # the tbl_regression theme defaults apply here too, as in gtsummary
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
  check_scalar_logical(hide_n)
  check_scalar_logical(add_estimate_to_reference_rows)
  check_scalar_logical(conf.int)
  check_conf_level(conf.level)
  check_function(estimate_fun)
  check_function(pvalue_fun)
  check_uvregression_formula(formula)

  x <- uvregression_variable(substitute(x), data, env, "x")
  y <- uvregression_variable(substitute(y), data, env, "y")
  if ((is.null(x) && is.null(y)) || (!is.null(x) && !is.null(y))) {
    abort("Must specify one and only one of arguments `x` and `y`.")
  }
  # the all_*() selectors use the summary types of tbl_summary()
  types <- tryCatch(assign_summary_type(data, names(data), value = NULL), error = function(e) NULL)
  meta <- data.frame(
    name = names(data),
    var_type = if (is.null(types)) NA_character_ else unname(unlist(types[names(data)])),
    stringsAsFactors = FALSE
  )
  include <- eval_select(substitute(include), names(data), env = env, meta = meta, data = data, arg = "include")
  in_formula <- tryCatch(all.vars(stats::as.formula(glue_lite(formula, list(y = "1", x = "1")))), error = function(e) character())
  include <- setdiff(include, c(all.vars(stats::as.formula(paste("~", paste(c(x, y), collapse = "+")))), in_formula))
  if (!length(include)) {
    abort("The `include` argument cannot be empty.")
  }
  show_single_row <- eval_select(substitute(show_single_row), names(data), env = env, meta = meta,
                                 arg = "show_single_row")
  show_single_row <- intersect(show_single_row, if (is.null(x)) include else x)
  label <- resolve_formula_list(label, include, env = env, arg = "label", meta = meta, data = data)
  check_formula_list_values(label, "label", function(v) is.character(v) && length(v) == 1L && !is.na(v), "a string")
  label <- fill_formula_defaults(label, include, function(v) attr(data[[v]], "label") %||% v)

  backtick <- function(v) if (make.names(v) == v) v else paste0("`", v, "`")
  tbls <- lapply(include, function(variable) {
    model_formula <- tryCatch(
      stats::as.formula(glue_lite(formula, list(y = y %||% backtick(variable), x = x %||% backtick(variable)))),
      error = function(e) {
        abort("There was an error constructing the formula for variable \"", variable, "\". ", conditionMessage(e))
      }
    )
    model <- tryCatch(
      do.call(method, c(list(model_formula, data = data), method.args)),
      error = function(e) {
        abort("There was an error constructing the model for variable \"", variable, "\". ", conditionMessage(e))
      }
    )
    model_variable <- x %||% variable
    tbl <- tryCatch(
      tbl_regression(
        model, include = all_of(model_variable), label = stats::setNames(list(label[[variable]]), model_variable),
        exponentiate = exponentiate, tidy_fun = tidy_fun,
        show_single_row = all_of(intersect(model_variable, show_single_row)), conf.level = conf.level,
        estimate_fun = estimate_fun, pvalue_fun = pvalue_fun,
        add_estimate_to_reference_rows = add_estimate_to_reference_rows, conf.int = conf.int, ...
      ),
      error = function(e) {
        abort("There was an error running `tbl_regression()` for variable \"", variable, "\". ", conditionMessage(e))
      }
    )
    if (is.null(y)) {
      tbl$table_body$variable <- variable
      tbl$table_body$var_type <- NA_character_
    }
    tbl
  })
  names(tbls) <- include

  res <- stack_tables(tbls, quiet = TRUE, tbl_ids = include, class = "tbl_uvregression")
  if (!is.null(x)) {
    res <- .modify_table_styling(res, "label", label = paste0("**", translate_string("Outcome"), "**"))
  }
  for (col in grep("^modify_stat_", names(res$table_styling$header), value = TRUE)) {
    res$table_styling$header[[col]] <- NA
  }
  if (!hide_n) {
    res <- add_n(res, location = "label")
  }
  res$inputs <- list(
    data = data, y = y, x = x, method = method, method.args = method.args, exponentiate = exponentiate,
    label = label, include = include, tidy_fun = tidy_fun, hide_n = hide_n, show_single_row = show_single_row,
    conf.level = conf.level, estimate_fun = estimate_fun, pvalue_fun = pvalue_fun, formula = formula,
    add_estimate_to_reference_rows = add_estimate_to_reference_rows, conf.int = conf.int
  )
  res$call_list <- list(tbl_uvregression = call)
  res
}

# `x` and `y` accept a bare column name, a string or an expression such as
# survival::Surv(ttdeath, death); anything that is not a column is deparsed.
uvregression_variable <- function(expr, data, env, arg) {
  if (is.null(expr)) {
    return(NULL)
  }
  if (is.symbol(expr) && as.character(expr) %in% names(data)) {
    return(as.character(expr))
  }
  value <- tryCatch(eval(expr, envir = env), error = function(e) NULL)
  if (is.null(value) && is.symbol(expr)) {
    abort_missing_columns(as.character(expr), names(data), arg)
  }
  if (is.character(value) && length(value) == 1L) {
    return(value)
  }
  if (is.null(value) || is.call(expr)) {
    return(deparse1(expr))
  }
  abort("The `", arg, "` argument must be a column name or a string.")
}

check_uvregression_formula <- function(formula) {
  check_string(formula, arg = "formula")
  sides <- strsplit(formula, "~", fixed = TRUE)[[1]]
  if (length(sides) != 2L) {
    abort("The `formula` argument must have the structure of a standard formula, e.g. \"{y} ~ {x}\".")
  }
  count <- function(s, what) lengths(regmatches(s, gregexpr(what, s, fixed = TRUE)))
  if (count(formula, "{y}") != 1L || count(sides[1], "{y}") != 1L) {
    abort(
      "Error in argument `formula` structure. The substring \"{y}\" must appear once in the ",
      "string and it must be on the LHS of the formula."
    )
  }
  if (count(formula, "{x}") != 1L || count(sides[2], "{x}") != 1L) {
    abort(
      "Error in argument `formula` structure. The substring \"{x}\" must appear once in the ",
      "string and it must be on the RHS of the formula."
    )
  }
  invisible(formula)
}
