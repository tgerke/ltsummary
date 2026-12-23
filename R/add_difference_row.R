#' Add difference rows
#'
#' Adds rows below each variable of a table created with `tbl_summary(by =)`
#' comparing every other level of the `by` variable against the `reference`
#' level: the difference in means for continuous variables, the difference in
#' proportions for dichotomous variables, and the standardized mean difference
#' for categorical variables. Each comparison subsets the data to the two
#' levels involved, so the estimate is the reference level minus the compared
#' level, shown in the compared level's column.
#'
#' @param x (`tbl_summary`)\cr A table created with [tbl_summary()] with a
#'   `by` variable.
#' @param reference (`scalar`)\cr The level of the `by` variable the other
#'   levels are compared against, as a character string.
#' @param statistic ([formula-list][syntax])\cr The statistics shown, one row
#'   per element, as `"{...}"` templates per variable. Default is
#'   `everything() ~ "{estimate}"`. Available statistics are those the method
#'   returns: `estimate`, `std.error`, `parameter`, `statistic`, `conf.low`,
#'   `conf.high` and `p.value`, e.g.
#'   `statistic = everything() ~ c("{estimate}", "{conf.low}, {conf.high}", "{p.value}")`.
#' @param header (`string`)\cr Text of an unindented label row placed above
#'   each variable's difference rows. Default is `NULL`, no row.
#' @param estimate_fun ([formula-list][syntax])\cr Functions that format the
#'   statistics other than the p-value, per variable. The default formats
#'   differences in proportions as percentages and everything else with
#'   [label_style_sigfig()].
#' @param include ([selector][select_helpers])\cr Variables to add difference
#'   rows for. Default is `everything()`.
#' @param adj.vars ([selector][select_helpers])\cr Variables to adjust for in
#'   an ANCOVA, which becomes the default method for continuous variables.
#'   Default is `NULL`.
#' @inheritParams add_difference
#' @inheritParams add_p
#'
#' @section test argument:
#' The methods are those of [add_difference()], with the same defaults:
#' `"t.test"` for continuous variables (`"ancova"` when `adj.vars` is given),
#' `"prop.test"` for dichotomous variables and `"smd"` for categorical
#' variables. Each comparison runs on the subset of the data holding the
#' reference level and the compared level, with the reference level first.
#' See [?tests][tests] for the methods and how to write your own.
#'
#' @return A table of class `c("tbl_summary", "ltsummary")` with
#'   `row_type = "difference_row"` rows under each included variable. The
#'   reference level's column shows an em dash on those rows.
#' @family add statistics
#' @seealso [add_difference()] for a difference column instead of rows.
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # the difference, its interval and the p-value, each on a row of its own
#' trial |>
#'   tbl_summary(
#'     by = grade,
#'     include = c(age, response),
#'     statistic = all_continuous() ~ "{mean} ({sd})",
#'     missing = "no"
#'   ) |>
#'   add_difference_row(
#'     reference = "I",
#'     statistic = everything() ~
#'       c("{estimate}", "{conf.low}, {conf.high}", "{p.value}"),
#'     header = "Difference vs. Grade I"
#'   )
add_difference_row <- function(x,
                               reference,
                               statistic = everything() ~ "{estimate}",
                               test = NULL,
                               group = NULL,
                               header = NULL,
                               adj.vars = NULL,
                               test.args = NULL,
                               conf.level = 0.95,
                               include = everything(),
                               pvalue_fun = label_style_pvalue(digits = 1),
                               estimate_fun = list(
                                 c(all_continuous(), all_categorical(FALSE)) ~ label_style_sigfig(),
                                 all_dichotomous() ~ label_style_sigfig(scale = 100, suffix = "%"),
                                 all_tests("smd") ~ label_style_sigfig()
                               ),
                               ...) {
  check_ltsummary(x)
  UseMethod("lts_add_difference_row")
}

#' @exportS3Method
#' @noRd
lts_add_difference_row.tbl_summary <- function(x,
                                               reference,
                                               statistic = everything() ~ "{estimate}",
                                               test = NULL,
                                               group = NULL,
                                               header = NULL,
                                               adj.vars = NULL,
                                               test.args = NULL,
                                               conf.level = 0.95,
                                               include = everything(),
                                               pvalue_fun = label_style_pvalue(digits = 1),
                                               estimate_fun = list(
                                                 c(all_continuous(), all_categorical(FALSE)) ~ label_style_sigfig(),
                                                 all_dichotomous() ~ label_style_sigfig(scale = 100, suffix = "%"),
                                                 all_tests("smd") ~ label_style_sigfig()
                                               ),
                                               ...) {
  updated_call_list <- c(x$call_list, list(add_difference_row = match.call()))
  env <- parent.frame()
  if (missing(reference)) {
    abort("The `reference` argument cannot be missing.")
  }
  if (length(reference) != 1L) {
    abort("The `reference` argument must be length 1.")
  }
  if (is.factor(reference)) {
    abort("The scalar in the `reference` argument cannot be a <factor>. Use the <character> level instead.")
  }
  # gtsummary crashes on a numeric reference for a numeric `by`; accepting any
  # scalar through as.character() is a documented deviation (decisions/0012)
  reference <- as.character(reference)
  data <- x$inputs$data
  by <- x$inputs$by
  if (is.null(by)) {
    abort("Cannot run `add_difference_row()` when `tbl_summary()` does not include a `by` argument.")
  }
  if (is.function(estimate_fun)) {
    abort(
      "The `estimate_fun` argument must be a list of formulas, e.g. ",
      "`estimate_fun = everything() ~ label_style_sigfig()`."
    )
  }
  if (missing(pvalue_fun)) pvalue_fun <- theme_element("pkgwide-fn:pvalue_fun", pvalue_fun)
  check_function(pvalue_fun)
  check_conf_level(conf.level)
  check_string(header, arg = "header", allow_null = TRUE)
  include <- eval_select(substitute(include), x$inputs$include, env = env, meta = table_meta(x), arg = "include")
  if (x$inputs$percent != "column" &&
      any(unlist(x$inputs$type[include]) %in% c("categorical", "dichotomous"))) {
    warning(
      "The `add_difference_row()` results for categorical variables may not be compatible with ",
      "`tbl_summary(percent = c('cell', 'row'))`. Use column percentages instead, ",
      "`tbl_summary(percent = 'column')`.",
      call. = FALSE
    )
  }
  group <- select_group(substitute(group), data, env)
  adj.vars <- select_adj_vars(substitute(adj.vars), data, env)

  # the by levels and their table columns
  header_df <- x$table_styling$header
  by_cols <- header_df$column[grepl("^stat_[1-9][0-9]*$", header_df$column) & !is.na(header_df$modify_stat_level)]
  by_levels <- header_df$modify_stat_level[match(by_cols, header_df$column)]
  if (!reference %in% by_levels) {
    quoted <- paste0("\"", by_levels, "\"")
    listed <- if (length(quoted) == 2L) {
      paste(quoted, collapse = " and ")
    } else {
      paste0(paste(quoted[-length(quoted)], collapse = ", "), ", and ", quoted[length(quoted)])
    }
    abort("The `reference` argument must be one of ", listed, ".")
  }
  ref_col <- by_cols[match(reference, by_levels)]
  compare_levels <- setdiff(by_levels, reference)
  compare_cols <- by_cols[match(compare_levels, by_levels)]

  meta <- table_meta(x)
  statistic <- resolve_formula_list(statistic, include, env = env, arg = "statistic", meta = meta, data = data)
  check_formula_list_values(
    statistic, "statistic",
    function(v) is.character(v) && length(v) >= 1L && all(lengths(extract_braces(v)) >= 1L),
    "a character vector of \"{...}\" templates"
  )
  test <- resolve_formula_list(test, include, env = env, arg = "test", meta = meta, data = data)
  tests <- lapply(include, function(variable) {
    value <- test[[variable]] %||%
      default_test(data, variable, by, group, x$inputs$type[[variable]], adj.vars, "add_difference")
    if (is.null(value)) {
      abort(
        "There is no default test for variable \"", variable, "\". Set a value in the `test` ",
        "argument or exclude it with `include = -", variable, "`."
      )
    }
    resolve_test(value, variable, env, "add_difference")
  })
  names(tests) <- include
  test_names <- vapply(tests, function(f) attr(f, "test_name") %||% NA_character_, character(1))

  # `test_name` is updated only on the included variables' rows; earlier
  # difference rows keep their own value (their `variable` has the suffix)
  x <- modify_table_body(x, function(body) {
    if (!"test_name" %in% names(body)) {
      body$test_name <- NA_character_
    }
    upd <- body$variable %in% include
    body$test_name[upd] <- test_names[body$variable[upd]]
    relocate_column(body, "test_name", after = "variable")
  })

  # resolved after the test names are known so `all_tests()` can select by test
  test.args <- resolve_formula_list(test.args, include, env = env, arg = "test.args",
                                    meta = table_meta(x), data = data)
  check_formula_list_values(
    test.args, "test.args",
    function(v) is.list(v) && !is.null(names(v)) && all(nzchar(names(v))),
    "a named list"
  )
  defaults <- eval(formals(lts_add_difference_row.tbl_summary)$estimate_fun)
  estimate_fun <- c(defaults, as_formula_list(estimate_fun))
  estimate_fun <- resolve_formula_list(estimate_fun, include, env = env, arg = "estimate_fun",
                                       meta = table_meta(x), data = data)
  check_formula_list_values(estimate_fun, "estimate_fun", is.function, "a function")

  # one pairwise test per included variable and non-reference level, on the
  # two levels' subset with the reference level first, so the estimate is
  # reference minus compared
  results <- lapply(include, function(variable) {
    res <- lapply(compare_levels, function(lvl) {
      d <- data[!is.na(data[[by]]) & as.character(data[[by]]) %in% c(reference, lvl), , drop = FALSE]
      d[[by]] <- factor(as.character(d[[by]]), levels = c(reference, lvl))
      run_test(
        tests[[variable]], data = d, variable = variable, by = by, group = group,
        type = x$inputs$type[[variable]], value = x$inputs$value[[variable]],
        test.args = test.args[[variable]], conf.level = conf.level, tbl = x, adj.vars = adj.vars
      )
    })
    names(res) <- compare_levels
    res
  })
  names(results) <- include

  # formatted statistics per variable and compared level; `estimate_fun`
  # formats every statistic except the p-value, as upstream (the chi-squared
  # statistic of a prop.test renders as a percentage there too)
  fmt_results <- lapply(include, function(variable) {
    e_fun <- estimate_fun[[variable]] %||% label_style_sigfig(digits = 3)
    lapply(results[[variable]], function(res) {
      out <- list()
      for (nm in setdiff(names(res$result), "method")) {
        v <- as.numeric(res$result[[nm]])
        out[[nm]] <- if (nm == "p.value") pvalue_fun(v) else e_fun(v)
      }
      out
    })
  })
  names(fmt_results) <- include

  x <- modify_table_body(x, function(body) {
    for (variable in rev(include[order(match(include, body$variable))])) {
      returned <- names(results[[variable]][[1L]]$result)
      labels <- difference_row_stat_labels(test_names[[variable]], returned)
      block <- body[rep(NA_integer_, 0L), , drop = FALSE]
      if (!is.null(header)) {
        row <- body[NA_integer_, , drop = FALSE]
        row$variable <- paste0(variable, "-row_difference")
        row$row_type <- "label"
        row$label <- header
        block <- rbind(block, row)
      }
      for (el in statistic[[variable]]) {
        braces <- extract_braces(el)[[1L]]
        absent <- setdiff(braces, setdiff(returned, "method"))
        if (length(absent)) {
          # upstream leaks an internal glue error here (decisions/0012)
          abort(
            "The \"", absent[1L], "\" statistic in the `statistic` argument is not returned by ",
            if (is.na(test_names[[variable]])) "the test function" else paste0("the \"", test_names[[variable]], "\" method"),
            " for variable \"", variable, "\"."
          )
        }
        row <- body[NA_integer_, , drop = FALSE]
        row$variable <- paste0(variable, "-row_difference")
        row$row_type <- "difference_row"
        row$test_name <- test_names[[variable]]
        row$label <- if (identical(el, "{conf.low}, {conf.high}")) {
          paste0(style_number(conf.level, scale = 100), "% ", translate_string("CI"))
        } else {
          sub_braces(el, labels)
        }
        for (i in seq_along(compare_levels)) {
          row[[compare_cols[i]]] <- sub_braces(el, fmt_results[[variable]][[compare_levels[i]]])
        }
        block <- rbind(block, row)
      }
      pos <- max(which(body$variable == variable))
      body <- rbind(
        body[seq_len(pos), , drop = FALSE], block,
        body[seq.int(pos + 1L, length.out = nrow(body) - pos), , drop = FALSE]
      )
    }
    rownames(body) <- NULL
    body
  })

  x <- .modify_table_styling(x, "label", rows = rows_predicate(quote(row_type == "difference_row")), indent = 4L)
  x <- .modify_table_styling(
    x, ref_col, rows = rows_predicate(quote(row_type == "difference_row")),
    missing_symbol = "\u2014"
  )

  rows <- list()
  for (variable in include) {
    for (i in seq_along(compare_levels)) {
      res <- results[[variable]][[compare_levels[i]]]
      for (col in c(test_result_columns, "method")) {
        if (is.null(res$result[[col]])) next
        rows[[length(rows) + 1L]] <- list(
          variable = variable, variable_level = NA_character_, group_level = compare_levels[i],
          column = compare_cols[i], context = "test", stat_name = col, stat = res$result[[col]],
          stat_fmt = if (col == "p.value") pvalue_fun(res$result[[col]]) else as.character(res$result[[col]]),
          warning = res$warning, error = res$error
        )
      }
    }
  }
  stats <- bind_stat_rows(rows)
  x$stats$add_difference_row <- stats
  report_stat_conditions(
    stats[!duplicated(paste(stats$variable, stats$group_level)), , drop = FALSE],
    "add_difference_row()", by_variable = TRUE
  )
  x$call_list <- updated_call_list
  x
}

# Row labels per statistic, keyed by the method, mirroring the labels cardx
# gives gtsummary (including the wilcoxon statistic labelled "X-squared
# Statistic"). A custom test function gets the bare statistic names.
difference_row_stat_labels <- function(test_name, returned) {
  labels <- stats::setNames(as.list(setdiff(returned, "method")), setdiff(returned, "method"))
  labels$conf.low <- "CI Lower Bound"
  labels$conf.high <- "CI Upper Bound"
  labels$p.value <- translate_string("p-value")
  if (is.na(test_name)) {
    return(labels)
  }
  per_test <- switch(test_name,
    t.test = ,
    paired.t.test = list(estimate = "Mean Difference", statistic = "t Statistic", parameter = "Degrees of Freedom"),
    wilcox.test = list(estimate = "Median of the Difference", statistic = "X-squared Statistic"),
    prop.test = list(estimate = "Rate Difference", statistic = "X-squared Statistic", parameter = "Degrees of Freedom"),
    ancova = list(estimate = "Coefficient", std.error = "Standard Error"),
    smd = list(estimate = "Standardized Mean Difference", std.error = "Standard Error"),
    cohens_d = ,
    hedges_g = ,
    paired_cohens_d = ,
    paired_hedges_g = list(estimate = "Effect Size Estimate"),
    list()
  )
  utils::modifyList(labels, lapply(per_test, translate_string))
}
