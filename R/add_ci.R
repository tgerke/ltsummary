#' Add confidence interval columns
#'
#' Adds a column with the confidence interval of the proportion or mean
#' shown in each cell of a table created with [tbl_summary()], one column
#' next to each statistic column (and to the overall column of
#' [add_overall()] when present).
#'
#' @param x (`tbl_summary`)\cr A table created with [tbl_summary()].
#' @param method ([formula-list][syntax])\cr The method for each variable.
#'   Default is `list(all_continuous() ~ "t.test", all_categorical() ~ "wilson")`.
#'   See the section below.
#' @param include ([selector][select_helpers])\cr Variables to compute an
#'   interval for. Default is `everything()`.
#' @param statistic ([formula-list][syntax])\cr How the interval is shown,
#'   with `{conf.low}` and `{conf.high}` in curly braces. Default is
#'   `list(all_continuous() ~ "{conf.low}, {conf.high}", all_categorical() ~ "{conf.low}%, {conf.high}%")`.
#' @param conf.level (`scalar numeric`)\cr Confidence level. Default is
#'   `0.95`.
#' @param style_fun ([formula-list][syntax])\cr Functions that format the
#'   limits. Default is
#'   `list(all_continuous() ~ label_style_sigfig(), all_categorical() ~ label_style_sigfig(scale = 100))`.
#' @param pattern (`string`)\cr A pattern merging the interval into the
#'   statistic column, with `{stat}` standing for the statistic and `{ci}`
#'   for the interval, e.g. `pattern = "{stat} ({ci})"`. Default is `NULL`,
#'   which keeps the intervals in their own columns.
#' @param ... Not used.
#'
#' @section method argument:
#' For categorical and dichotomous variables, an interval for the
#' proportion of each level (or of the `value` level), with the denominator
#' of `tbl_summary(percent =)`:
#' - `"wilson"`, `"wilson.no.correct"`: `prop.test(correct = TRUE)` and
#'   `prop.test(correct = FALSE)`;
#' - `"exact"`: the Clopper-Pearson interval of `binom.test()`;
#' - `"wald"`, `"wald.no.correct"`: the Wald interval with and without the
#'   continuity correction `1 / (2n)`, truncated to \[0, 1\];
#' - `"agresti.coull"`: the Wald interval after adding `z^2 / 2` successes
#'   and failures;
#' - `"jeffreys"`: the `Beta(n + 1/2, N - n + 1/2)` quantiles.
#'
#' For continuous variables, an interval for the mean or the pseudo-median:
#' - `"t.test"`: `t.test(x)`;
#' - `"wilcox.test"`: `wilcox.test(x, conf.int = TRUE)`.
#'
#' A message is given when `"t.test"` is requested for a variable whose
#' statistic does not show the mean.
#'
#' @return A table of class `c("tbl_summary", "ltsummary")` with a `ci_stat_k`
#'   column after each `stat_k` column, headed by the confidence level, or
#'   with the intervals merged into the statistic columns when `pattern` is
#'   given.
#' @family add statistics
#' @seealso [add_difference()] for the interval of the difference between
#'   two groups.
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_summary(
#'     missing = "no",
#'     statistic = all_continuous() ~ "{mean} ({sd})",
#'     include = c(marker, response, trt)
#'   ) |>
#'   add_ci()
#'
#' # Example 2 ----------------------------------
#' # intervals merged into the cells
#' trial |>
#'   tbl_summary(
#'     statistic = all_categorical() ~ "{p}%",
#'     missing = "no",
#'     include = c(response, grade)
#'   ) |>
#'   add_ci(pattern = "{stat} ({ci})") |>
#'   remove_footnote_header(everything())
#'
#' # Example 3 ----------------------------------
#' # by group with an overall column, exact intervals, a different level
#' trial |>
#'   tbl_summary(
#'     by = trt,
#'     include = c(age, response),
#'     statistic = age ~ "{mean} ({sd})",
#'     missing = "no"
#'   ) |>
#'   add_overall() |>
#'   add_ci(
#'     method = response ~ "exact",
#'     conf.level = 0.9,
#'     statistic = age ~ "{conf.low} to {conf.high}"
#'   )
add_ci <- function(x,
                   method = list(all_continuous() ~ "t.test", all_categorical() ~ "wilson"),
                   include = everything(),
                   statistic = list(
                     all_continuous() ~ "{conf.low}, {conf.high}",
                     all_categorical() ~ "{conf.low}%, {conf.high}%"
                   ),
                   conf.level = 0.95,
                   style_fun = list(
                     all_continuous() ~ label_style_sigfig(),
                     all_categorical() ~ label_style_sigfig(scale = 100)
                   ),
                   pattern = NULL,
                   ...) {
  check_ltsummary(x)
  UseMethod("lts_add_ci")
}

continuous_ci_methods <- c("t.test", "wilcox.test")
categorical_ci_methods <- c("wald", "wald.no.correct", "exact", "wilson", "wilson.no.correct", "agresti.coull", "jeffreys", "asymptotic")

#' @exportS3Method
#' @noRd
lts_add_ci.tbl_summary <- function(x,
                                   method = list(all_continuous() ~ "t.test", all_categorical() ~ "wilson"),
                                   include = everything(),
                                   statistic = list(
                                     all_continuous() ~ "{conf.low}, {conf.high}",
                                     all_categorical() ~ "{conf.low}%, {conf.high}%"
                                   ),
                                   conf.level = 0.95,
                                   style_fun = list(
                                     all_continuous() ~ label_style_sigfig(),
                                     all_categorical() ~ label_style_sigfig(scale = 100)
                                   ),
                                   pattern = NULL,
                                   ...) {
  updated_call_list <- c(x$call_list, list(add_ci = match.call()))
  env <- parent.frame()
  if (missing(method)) method <- theme_element("add_ci.tbl_summary-arg:method", method)
  check_conf_level(conf.level)
  check_string(pattern, allow_null = TRUE)
  if (!is.null(pattern)) {
    elements <- extract_braces(pattern)[[1]]
    if (length(setdiff(elements, c("stat", "ci")))) {
      abort("The `pattern` argument allows only for elements \"stat\" and \"ci\" to be included in curly brackets.")
    }
    if (!setequal(elements, c("stat", "ci"))) {
      abort("The `pattern` argument must include references to both \"{stat}\" and \"{ci}\".")
    }
  }
  data <- x$inputs$data
  meta <- table_meta(x)
  include <- eval_select(substitute(include), x$inputs$include, env = env, meta = meta, arg = "include")
  defaults <- formals(lts_add_ci.tbl_summary)
  resolve_with_defaults <- function(value, arg) {
    resolved <- resolve_formula_list(value, include, env = env, arg = arg, meta = meta, data = data)
    default <- resolve_formula_list(eval(defaults[[arg]]), include, env = environment(), arg = arg, meta = meta, data = data)
    utils::modifyList(default, resolved)
  }
  method <- resolve_with_defaults(method, "method")
  statistic <- resolve_with_defaults(statistic, "statistic")
  style_fun <- resolve_with_defaults(style_fun, "style_fun")
  check_formula_list_values(
    statistic, "statistic",
    function(v) {
      is.character(v) && length(v) == 1L && !is.na(v) && length(extract_braces(v)[[1]]) > 0L &&
        all(extract_braces(v)[[1]] %in% c("conf.low", "conf.high"))
    },
    "a string with only \"{conf.low}\" and \"{conf.high}\" in curly braces"
  )
  check_formula_list_values(style_fun, "style_fun", is.function, "a function")
  for (variable in include) {
    type <- x$inputs$type[[variable]]
    allowed <- if (type %in% c("continuous", "continuous2")) continuous_ci_methods else categorical_ci_methods
    if (!is.character(method[[variable]]) || length(method[[variable]]) != 1L || !method[[variable]] %in% allowed) {
      abort(
        "The value of the `method` argument for ", if (type %in% c("continuous", "continuous2")) "continuous" else "categorical",
        " variable \"", variable, "\" must be one of ",
        paste0("\"", setdiff(allowed, "asymptotic"), "\"", collapse = ", "), "."
      )
    }
    if (method[[variable]] == "t.test" && !"mean" %in% unlist(extract_braces(x$inputs$statistic[[variable]]))) {
      inform(
        "A confidence interval for the mean in variable \"", variable, "\" was requested; however, ",
        "the primary table does not contain a mean."
      )
    }
  }

  # one column per statistic column, the overall column included when present
  overall <- list(column = "stat_0", level = NA_character_, idx = seq_len(nrow(data)))
  if (is.null(x$inputs$by)) {
    groups <- list(overall)
  } else {
    df_by <- x$df_by
    by_values <- as.character(data[[x$inputs$by]])
    groups <- lapply(seq_len(nrow(df_by)), function(i) {
      list(column = df_by$by_col[i], level = df_by$by_chr[i], idx = which(by_values == df_by$by_chr[i]))
    })
    if ("stat_0" %in% names(x$table_body)) {
      groups <- c(groups, list(overall))
    }
  }

  rows <- list()
  results <- list()
  for (variable in include) {
    type <- x$inputs$type[[variable]]
    continuous <- type %in% c("continuous", "continuous2")
    levels <- if (continuous) {
      NA_character_
    } else if (type == "dichotomous") {
      as.character(x$inputs$value[[variable]])
    } else {
      levels(as_factor_full(data[[variable]]))
    }
    cells <- list()
    for (g in groups) {
      for (lvl in levels) {
        res <- capture_stat(compute_ci(
          data, variable, x$inputs$by, g, lvl, method[[variable]], conf.level,
          percent = x$inputs$percent, continuous = continuous
        ))
        value <- if (is.na(res$error)) res$value else list(estimate = NA_real_, conf.low = NA_real_, conf.high = NA_real_)
        fmt <- list()
        for (nm in c("estimate", "conf.low", "conf.high")) {
          fmt[[nm]] <- format_stat(value[[nm]], style_fun[[variable]])
          rows[[length(rows) + 1L]] <- list(
            variable = variable, variable_level = lvl, group_level = g$level, column = paste0("ci_", g$column),
            context = "ci", stat_name = nm, stat = value[[nm]], stat_fmt = fmt[[nm]],
            warning = res$warning, error = res$error
          )
        }
        cells[[paste0("ci_", g$column)]] <- c(cells[[paste0("ci_", g$column)]], sub_braces(statistic[[variable]], fmt))
      }
    }
    df <- as.data.frame(cells, stringsAsFactors = FALSE, check.names = FALSE)
    df$variable <- variable
    df$row_type <- if (type == "categorical") "level" else "label"
    results[[variable]] <- df
  }
  stats <- bind_stat_rows(rows)
  report_stat_conditions(stats[!duplicated(stats[c("variable", "column", "variable_level")]), , drop = FALSE], "add_ci()", by_variable = TRUE)
  x$stats$add_ci <- stats

  x <- add_stat_columns(x, results, updated_call_list)
  stat_cols <- grep("^stat_\\d+$", names(x$table_body), value = TRUE)
  stat_cols <- stat_cols[paste0("ci_", stat_cols) %in% names(x$table_body)]
  x <- modify_table_body(x, function(body) {
    for (col in stat_cols) body <- relocate_column(body, paste0("ci_", col), after = col)
    body
  })
  ci_cols <- paste0("ci_", stat_cols)
  ci_header <- paste0("**", conf.level * 100, "% ", translate_string("CI"), "**")
  if (is.null(pattern)) {
    x <- .modify_table_styling(x, ci_cols, label = ci_header, hide = FALSE)
  } else {
    for (col in stat_cols) {
      ci_col <- paste0("ci_", col)
      x <- .modify_table_styling(
        x, col, rows = rows_predicate(bquote(!is.na(.(as.name(ci_col))))),
        cols_merge_pattern = sub_braces(pattern, list(stat = paste0("{", col, "}"), ci = paste0("{", ci_col, "}")))
      )
      i <- match(col, x$table_styling$header$column)
      x$table_styling$header$label[i] <- sub_braces(pattern, list(stat = x$table_styling$header$label[i], ci = ci_header))
    }
  }
  x <- modify_abbreviation(x, translate_string("CI = Confidence Interval"))
  x <- fill_header_stats(x)
  x$call_list <- updated_call_list
  x
}

# The interval of one cell: a level's proportion with the table's
# denominator, or a continuous variable's mean or pseudo-median.
compute_ci <- function(data, variable, by, group, level, method, conf.level, percent, continuous) {
  values <- data[[variable]]
  if (continuous) {
    v <- values[group$idx]
    v <- v[!is.na(v)]
    res <- switch(method,
      t.test = stats::t.test(v, conf.level = conf.level),
      wilcox.test = stats::wilcox.test(v, conf.int = TRUE, conf.level = conf.level)
    )
    return(list(estimate = unname(res$estimate), conf.low = res$conf.int[1], conf.high = res$conf.int[2]))
  }
  is_level <- as.character(values) == level
  if (percent == "row" && is.null(by)) {
    # every row percentage is 100% without a by variable
    x <- rep(TRUE, sum(is_level, na.rm = TRUE))
  } else if (percent == "row") {
    in_group <- seq_along(values) %in% group$idx
    if (is.na(group$level)) in_group <- rep(TRUE, length(values))
    x <- in_group[!is.na(is_level) & is_level]
  } else if (percent == "cell" && !is.null(by)) {
    in_group <- if (is.na(group$level)) rep(TRUE, length(values)) else seq_along(values) %in% group$idx
    x <- (is_level & in_group)[!is.na(is_level)]
  } else {
    x <- is_level[group$idx]
    x <- x[!is.na(x)]
  }
  proportion_ci(x, method, conf.level)
}

# The proportion intervals of cardx, in base R: `x` is a logical vector
# without missing values.
proportion_ci <- function(x, method, conf.level) {
  n <- length(x)
  k <- sum(x)
  p <- k / n
  z <- stats::qnorm((1 + conf.level) / 2)
  limits <- switch(method,
    wald = ,
    wald.no.correct = ,
    asymptotic = {
      err <- z * sqrt(p * (1 - p)) / sqrt(n) + if (method == "wald") 1 / (2 * n) else 0
      c(max(0, p - err), min(1, p + err))
    },
    wilson = ,
    wilson.no.correct = as.numeric(stats::prop.test(k, n, correct = method == "wilson", conf.level = conf.level)$conf.int),
    exact = as.numeric(stats::binom.test(k, n, conf.level = conf.level)$conf.int),
    agresti.coull = {
      n_tilde <- n + z^2
      p_tilde <- (k + z^2 / 2) / n_tilde
      err <- z * sqrt(p_tilde * (1 - p_tilde)) / sqrt(n_tilde)
      c(max(0, p_tilde - err), min(1, p_tilde + err))
    },
    jeffreys = {
      alpha <- 1 - conf.level
      c(
        if (k == 0) 0 else stats::qbeta(alpha / 2, k + 0.5, n - k + 0.5),
        if (k == n) 1 else stats::qbeta(1 - alpha / 2, k + 0.5, n - k + 0.5)
      )
    }
  )
  list(estimate = p, conf.low = limits[1], conf.high = limits[2])
}
