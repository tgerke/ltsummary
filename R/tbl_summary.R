#' Summary table
#'
#' `tbl_summary()` calculates descriptive statistics for continuous,
#' categorical and dichotomous variables and presents them in a
#' publication-ready table, the kind that opens a clinical paper as Table 1.
#' The interface is that of `gtsummary::tbl_summary()`, so the
#' [tbl_summary() tutorial](https://tgerke.github.io/ltsummary/articles/tbl_summary.html)
#' and the [FAQ and gallery](https://tgerke.github.io/ltsummary/articles/gallery.html)
#' cover the same ground as gtsummary's.
#'
#' @param data (`data.frame`)\cr A data frame.
#' @param by ([selector][select_helpers])\cr A single column of `data`. The
#'   statistics are stratified by its levels, one column per level. Rows with
#'   a missing `by` value are dropped with a message. Default is `NULL`.
#' @param label ([formula-list][syntax])\cr Variable labels, e.g.
#'   `list(age = "Age, years")`. The default for each variable is its `label`
#'   attribute, `attr(., "label")`, or the column name when there is none.
#' @param statistic ([formula-list][syntax])\cr The statistics shown for each
#'   variable, as strings with statistic names in curly braces. The default is
#'   `list(all_continuous() ~ "{median} ({p25}, {p75})", all_categorical() ~ "{n} ({p}%)")`.
#'   See the section below.
#' @param digits ([formula-list][syntax])\cr How the statistics are rounded:
#'   integers or formatting functions. When not specified, the defaults come
#'   from [assign_summary_digits()]. See the section below.
#' @param type ([formula-list][syntax])\cr The summary type, one of
#'   `c("continuous", "continuous2", "categorical", "dichotomous")`. When not
#'   specified, the default comes from [assign_summary_type()]. See the
#'   section below.
#' @param value ([formula-list][syntax])\cr The level of a variable to show on
#'   a single row, e.g. `list(grade = "III")`. Selectors such as
#'   `all_dichotomous()` cannot be used here. Default is `NULL`. See the
#'   section below.
#' @param missing,missing_text,missing_stat
#'   How missing values are presented:
#'   - `missing`: one of `c("ifany", "no", "always")`, or a
#'     [formula-list][syntax] giving one of them per variable.
#'   - `missing_text`: the label of the missing-value row. Default is
#'     `"Unknown"`.
#'   - `missing_stat`: the statistic shown on the missing-value row. Default is
#'     `"{N_miss}"`; `N_obs`, `N_nonmiss`, `p_miss` and `p_nonmiss` are also
#'     available.
#' @param sort ([formula-list][syntax])\cr The order of the levels of
#'   categorical variables: `"alphanumeric"` (the order of the factor levels)
#'   or `"frequency"` (most frequent first). Default is
#'   `all_categorical(FALSE) ~ "alphanumeric"`.
#' @param percent (`string`)\cr The denominator of the percentages of
#'   categorical variables: `"column"` (the default), `"row"` or `"cell"`.
#' @param include ([selector][select_helpers])\cr Variables to include in the
#'   table. Default is `everything()`; the `by` variable is never summarized.
#'
#' @section statistic argument:
#' The `statistic` argument specifies the statistics presented in the table.
#' `statistic = list(age ~ "{mean} ({sd})")` reports the mean and standard
#' deviation of age; `statistic = list(all_continuous() ~ "{mean} ({sd})")`
#' reports them for every continuous variable.
#'
#' A name between curly braces is a statistic, and the formatted value of that
#' statistic replaces it in the table.
#'
#' For categorical variables the available statistics are `{n}` (frequency),
#' `{N}` (denominator) and `{p}` (percentage).
#'
#' For continuous variables the built-in statistics are `{median}`, `{mean}`,
#' `{sd}`, `{var}`, `{min}`, `{max}` and `{sum}`, plus `{p##}` for any
#' percentile, where `##` is an integer from 0 to 100; for example `{p25}` is
#' `quantile(x, probs = 0.25, type = 2)`. Beyond these, **the name of any
#' function of one argument may be used**, for example `"{IQR}"` or
#' `"{my_trimmed_mean}"`. The function is called on the non-missing values.
#'
#' When the summary type is `"continuous2"`, pass a vector of statistics. Each
#' element of the vector becomes a row of the table.
#'
#' For both categorical and continuous variables, the number and proportion of
#' missing and non-missing observations can be displayed:
#' - `{N_obs}` total number of observations
#' - `{N_miss}` number of missing observations
#' - `{N_nonmiss}` number of non-missing observations
#' - `{p_miss}` percentage of observations missing
#' - `{p_nonmiss}` percentage of observations not missing
#'
#' @section digits argument:
#' The `digits` argument specifies the number of decimal places, or the
#' formatting function, for each statistic.
#'
#' The value for a variable can be a single integer, a vector of integers, a
#' function, or a list of integers and functions. A single integer or function is recycled
#' over the statistics in the order they appear. For the statistic
#' `"{mean} ({sd})"`, the values `1`, `c(1, 1)`, `label_style_number(digits = 1)`
#' and `list(label_style_number(digits = 1), label_style_number(digits = 1))`
#' are equivalent.
#'
#' A named list changes the formatting of single statistics and leaves the
#' defaults of the others in place, e.g. `list(sd = label_style_number(digits = 1))`.
#' In a list that mixes unnamed and named values, the unnamed ones go to the
#' statistics in order and each named one then replaces the value of its
#' statistic: `list(1, sd = 2)` shows every statistic with one decimal place
#' and the standard deviation with two. The statistics of the missing row can
#' be named too, e.g. `list(p_miss = 1)`.
#'
#' Percentages (`p`, `p_miss`, `p_nonmiss`) default to [label_style_percent()].
#' Integers passed for them are applied after scaling to 0-100, so
#' `digits = list(grade ~ c(0, 1))` shows whole counts with percentages to one
#' decimal place, such as `"83 (41.5%)"`.
#'
#' @section type and value arguments:
#' There are four summary types. Use the `type` argument to change the
#' default.
#' - `"continuous"` summaries are shown on a *single row*. Most numeric
#'   variables default to this type.
#' - `"continuous2"` summaries are shown on *two or more rows*, one per
#'   statistic.
#' - `"categorical"` summaries are *multi-line*, one row per level. Character
#'   variables, factors and numeric variables with fewer than 10 distinct
#'   values default to this type. To summarize such a numeric variable as
#'   continuous, use `type = list(varname ~ "continuous")`.
#' - `"dichotomous"` variables are categorical variables shown on a *single
#'   row* rather than one row per level. Variables coded `TRUE`/`FALSE`,
#'   `0`/`1` or `yes`/`no` are assumed to be dichotomous, and the `TRUE`, `1`
#'   and `yes` rows are shown. For any other variable the value to show must be
#'   given in the `value` argument, e.g. `value = list(varname ~ "level to show")`.
#'
#' @return A table of class `c("tbl_summary", "ltsummary")`.
#' @family table builders
#' @seealso The
#'   [tbl_summary() tutorial](https://tgerke.github.io/ltsummary/articles/tbl_summary.html)
#'   and the [FAQ and gallery](https://tgerke.github.io/ltsummary/articles/gallery.html)
#'   for worked examples.
#' @seealso [Formula-list and selector syntax][syntax], used throughout the
#'   package.
#' @seealso [add_p()], [add_overall()], [add_n()], [add_stat_label()] to add
#'   columns, and [modify_header()], [bold_labels()] and friends to change the
#'   appearance.
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # the default table: labels from the data, variable types detected
#' trial |>
#'   tbl_summary(include = c(age, grade, response))
#'
#' # Example 2 ----------------------------------
#' # stratified by treatment, with custom statistics, digits and a label
#' trial |>
#'   tbl_summary(
#'     by = trt,
#'     include = c(age, grade, response),
#'     label = list(age = "Patient Age"),
#'     statistic = list(all_continuous() ~ "{mean} ({sd})"),
#'     digits = list(age = c(0, 1))
#'   )
#'
#' # Example 3 ----------------------------------
#' # continuous variables on several lines, without the missing row
#' trial |>
#'   tbl_summary(
#'     include = c(age, marker),
#'     type = all_continuous() ~ "continuous2",
#'     statistic = all_continuous() ~ c("{median} ({p25}, {p75})", "{min}, {max}"),
#'     missing = "no"
#'   )
#'
#' # Example 4 ----------------------------------
#' # row percentages, levels sorted by frequency, and a dichotomous level
#' trial |>
#'   tbl_summary(
#'     by = trt,
#'     include = c(stage, grade),
#'     percent = "row",
#'     sort = stage ~ "frequency",
#'     value = grade ~ "III",
#'     label = grade ~ "Grade III"
#'   )
tbl_summary <- function(data,
                        by = NULL,
                        label = NULL,
                        statistic = list(
                          all_continuous() ~ "{median} ({p25}, {p75})",
                          all_categorical() ~ "{n} ({p}%)"
                        ),
                        digits = NULL,
                        type = NULL,
                        value = NULL,
                        missing = c("ifany", "no", "always"),
                        missing_text = "Unknown",
                        missing_stat = "{N_miss}",
                        sort = all_categorical(FALSE) ~ "alphanumeric",
                        percent = c("column", "row", "cell"),
                        include = everything()) {
  check_data_frame(data)
  env <- parent.frame()
  by <- eval_select(substitute(by), names(data), env = env, data = data, arg = "by")
  include <- eval_select(substitute(include), names(data), env = env, data = data, arg = "include")
  # an active theme supplies the default of every argument the user left out;
  # only the default of missing_text is translated, as in gtsummary
  if (missing(statistic)) statistic <- theme_element("tbl_summary-arg:statistic", statistic)
  if (missing(digits)) digits <- theme_element("tbl_summary-arg:digits", digits)
  if (missing(type)) type <- theme_element("tbl_summary-arg:type", type)
  if (missing(value)) value <- theme_element("tbl_summary-arg:value", value)
  if (missing(missing)) missing <- theme_element("tbl_summary-arg:missing", missing)
  if (missing(missing_text)) {
    missing_text <- theme_element("tbl_summary-arg:missing_text", translate_string(missing_text))
  }
  if (missing(missing_stat)) missing_stat <- theme_element("tbl_summary-arg:missing_stat", missing_stat)
  if (missing(sort)) sort <- theme_element("tbl_summary-arg:sort", sort)
  if (missing(percent)) percent <- theme_element("tbl_summary-arg:percent", percent)
  if (is.data.frame(percent)) {
    abort("Passing a data frame in the `percent` argument is not supported by ltsummary.")
  }
  percent <- arg_match(percent, c("column", "row", "cell"))
  if (is.character(missing)) {
    missing <- arg_match(missing, c("ifany", "no", "always"))
  }
  check_string(missing_text)
  check_string(missing_stat)

  x <- tbl_summary_impl(
    data = data, by = by, include = include, label = label, statistic = statistic,
    digits = digits, type = type, value = value, missing = missing,
    missing_text = missing_text, missing_stat = missing_stat, sort = sort,
    percent = percent, env = env, call = match.call()
  )
  # a theme may post-process the finished table; internal rebuilds through
  # tbl_summary_impl() skip this hook, as gtsummary's do
  do.call(theme_element("tbl_summary-fn:addnl-fn-to-run", identity), list(x))
}

# Standard-evaluation core shared with add_overall(): `by` and `include` are
# character vectors, everything else is as passed by the user.
tbl_summary_impl <- function(data, by, include, label, statistic, digits, type, value,
                             missing, missing_text, missing_stat, sort, percent, env, call) {
  data <- as.data.frame(data, stringsAsFactors = FALSE)
  if (!nrow(data) || !ncol(data)) {
    abort("The `data` argument must have at least one row and one column.")
  }
  if (length(by) > 1L) {
    abort(
      "The `by` argument must be length 1 or empty. ",
      "Use `tbl_strata()` for more than one `by` variable."
    )
  }
  by <- if (length(by)) by else NULL
  data <- drop_missing_by_obs(data, by)
  include <- setdiff(include, by)
  if (!length(include)) {
    abort("The `include` argument must select at least one variable.")
  }
  check_variable_classes(data, c(include, by))

  # types first: `value` forces dichotomous, then `type` overrides the default
  value <- resolve_formula_list(value, include, env, "value", data = data)
  default_type <- assign_summary_type(data, include, value)
  meta <- data.frame(name = include, var_type = unlist(default_type), stringsAsFactors = FALSE)
  type <- resolve_formula_list(type, include, env, "type", meta = meta, data = data)
  check_formula_list_values(
    type, "type",
    function(v) is.character(v) && length(v) == 1L && v %in% summary_types,
    paste0("one of ", paste0("\"", summary_types, "\"", collapse = ", "))
  )
  type <- utils::modifyList(default_type, type)[include]
  check_continuous_classes(data, type)
  meta$var_type <- unlist(type)
  value <- assign_default_values(data, include, value, type)

  # a theme's formula-list fills the variables a partial user list left out,
  # before the built-in defaults, as gtsummary's fill step does
  theme_statistic <- resolve_formula_list(
    theme_element("tbl_summary-arg:statistic"), include, env, "statistic", meta = meta, data = data
  )
  statistic <- resolve_formula_list(statistic, include, env, "statistic", meta = meta, data = data)
  statistic <- fill_formula_defaults(statistic, include, function(v) {
    theme_statistic[[v]] %||%
      if (type[[v]] %in% c("categorical", "dichotomous")) "{n} ({p}%)" else "{median} ({p25}, {p75})"
  })
  for (v in include) {
    ok <- is.character(statistic[[v]]) && !anyNA(statistic[[v]]) &&
      (length(statistic[[v]]) == 1L || type[[v]] == "continuous2")
    if (!ok) {
      abort(
        "The value passed in the `statistic` argument for variable \"", v, "\" must be ",
        if (type[[v]] == "continuous2") "a character vector." else "a string."
      )
    }
    check_statistic_available(statistic[[v]], type[[v]], v, env)
  }

  label <- resolve_formula_list(label, include, env, "label", meta = meta, data = data)
  check_formula_list_values(label, "label", function(v) is.character(v) && length(v) == 1L && !is.na(v), "a string")
  label <- fill_formula_defaults(label, include, function(v) attr(data[[v]], "label") %||% v)

  theme_sort <- resolve_formula_list(
    theme_element("tbl_summary-arg:sort"), include, env, "sort", meta = meta, data = data
  )
  sort <- resolve_formula_list(sort, include, env, "sort", meta = meta, data = data)
  check_formula_list_values(
    sort, "sort",
    function(v) is.character(v) && length(v) == 1L && v %in% c("alphanumeric", "frequency"),
    "one of \"alphanumeric\" or \"frequency\""
  )
  sort <- fill_formula_defaults(sort, include, function(v) theme_sort[[v]] %||% "alphanumeric")

  if (is.character(missing)) {
    missing <- rep_named(include, list(missing))
  } else {
    missing <- resolve_formula_list(missing, include, env, "missing", meta = meta, data = data)
    check_formula_list_values(
      missing, "missing",
      function(v) is.character(v) && length(v) == 1L && v %in% c("ifany", "no", "always"),
      "one of \"ifany\", \"no\" or \"always\""
    )
    missing <- fill_formula_defaults(missing, include, "ifany")
  }
  bad_missing_stat <- setdiff(extract_braces(missing_stat)[[1]], missing_stat_names)
  if (length(bad_missing_stat)) {
    abort(
      "The `missing_stat` argument may only use ",
      paste0("{", missing_stat_names, "}", collapse = ", "), "."
    )
  }

  theme_digits <- resolve_formula_list(
    theme_element("tbl_summary-arg:digits"), include, env, "digits", meta = meta, data = data
  )
  digits <- resolve_formula_list(digits, include, env, "digits", meta = meta, data = data)
  digits <- utils::modifyList(theme_digits, digits)
  digits <- assign_summary_digits(data, statistic, type, digits)

  for (v in include) {
    if (sort[[v]] == "frequency" && type[[v]] %in% c("categorical", "dichotomous")) {
      data[[v]] <- sort_data_infreq(data[[v]])
    }
  }

  res <- compute_summary_stats(data, by, include, type, value, statistic, digits, percent, env)
  report_stat_conditions(res$stats, "tbl_summary()")
  table_body <- build_summary_body(
    include, type, label, statistic, missing, missing_text, missing_stat, res$stats, res$df_by
  )

  x <- new_ltsummary(
    table_body,
    stats = list(tbl_summary = res$stats),
    df_by = res$df_by,
    inputs = list(
      data = data, by = by, include = include, label = label, statistic = statistic,
      digits = digits, type = type, value = value, missing = missing,
      missing_text = missing_text, missing_stat = missing_stat, sort = sort, percent = percent,
      env = env
    ),
    call_list = list(tbl_summary = call),
    class = "tbl_summary"
  )
  add_summary_styling(x, statistic, type, res$df_by, by)
}

summary_types <- c("continuous", "continuous2", "categorical", "dichotomous")

drop_missing_by_obs <- function(data, by) {
  if (is.null(by) || !anyNA(data[[by]])) {
    return(data)
  }
  drop <- is.na(data[[by]])
  inform(
    sum(drop), " missing row", if (sum(drop) == 1L) "" else "s",
    " in the \"", by, "\" column ", if (sum(drop) == 1L) "has" else "have", " been removed."
  )
  subset_rows(data, !drop)
}

# `[.data.frame` drops vector attributes such as `label`; keep them.
subset_rows <- function(data, keep) {
  out <- data[keep, , drop = FALSE]
  for (nm in names(data)) {
    lbl <- attr(data[[nm]], "label")
    if (!is.null(lbl)) attr(out[[nm]], "label") <- lbl
  }
  rownames(out) <- NULL
  out
}

check_variable_classes <- function(data, variables) {
  for (v in variables) {
    x <- data[[v]]
    if (inherits(x, "haven_labelled")) {
      abort(
        "Column \"", v, "\" is class <haven_labelled>, which is not supported. ",
        "Convert it with `haven::as_factor()` or `haven::zap_labels()` first."
      )
    }
    if (is.factor(x) && anyNA(levels(x))) {
      abort("Factor \"", v, "\" has a missing value as a level, which is not supported.")
    }
    if (is.data.frame(x) || is.list(x)) {
      abort("Column \"", v, "\" is a list or data frame column, which is not supported.")
    }
  }
  invisible(data)
}

check_continuous_classes <- function(data, type) {
  for (v in names(type)) {
    x <- data[[v]]
    if (type[[v]] %in% c("continuous", "continuous2") && !all(is.na(x)) &&
        !(is.numeric(x) || inherits(x, c("difftime", "Date", "POSIXt")))) {
      abort(
        "Variable \"", v, "\" is class <", class(x)[1], "> and cannot be summarized as ",
        type[[v]], ". Use `type = list(", v, " ~ \"categorical\")` or convert it to numeric."
      )
    }
  }
  invisible(data)
}

sort_data_infreq <- function(x) {
  f <- as_factor_full(x)
  counts <- table(f)
  out <- factor(f, levels = levels(f)[order(-counts)])
  attr(out, "label") <- attr(x, "label")
  out
}

# Assemble table_body: one label row per variable, level rows for categorical
# and continuous2 variables, and an optional missing-value row.
build_summary_body <- function(include, type, label, statistic, missing, missing_text,
                               missing_stat, stats, df_by) {
  stat_cols <- df_by$by_col
  rows <- list()
  add_row <- function(variable, row_type, row_label, cells) {
    rows[[length(rows) + 1L]] <<- c(
      list(variable = variable, var_type = type[[variable]], var_label = label[[variable]],
           row_type = row_type, label = row_label),
      stats::setNames(as.list(cells), stat_cols)
    )
  }
  na_cells <- rep(NA_character_, length(stat_cols))

  for (v in include) {
    var_type <- type[[v]]
    template <- statistic[[v]]
    cells_for <- function(tmpl, level = NULL) {
      vapply(stat_cols, function(col) {
        sub_braces(tmpl, stat_fmt_list(stats, v, col, variable_level = level))
      }, character(1), USE.NAMES = FALSE)
    }
    if (var_type == "continuous") {
      add_row(v, "label", label[[v]], cells_for(template))
    } else if (var_type == "continuous2") {
      add_row(v, "label", label[[v]], na_cells)
      for (tmpl in template) {
        stat_label <- sub_braces(gsub("\\{(p|p_miss|p_nonmiss)\\}%", "{\\1}", tmpl), template_stat_labels(tmpl))
        add_row(v, "level", stat_label, cells_for(tmpl))
      }
    } else if (var_type == "categorical") {
      add_row(v, "label", label[[v]], na_cells)
      levels_v <- unique(stats$variable_level[stats$variable == v & !is.na(stats$variable_level)])
      for (lvl in levels_v) {
        add_row(v, "level", lvl, cells_for(template, lvl))
      }
    } else {
      lvl <- unique(stats$variable_level[stats$variable == v & !is.na(stats$variable_level)])
      add_row(v, "label", label[[v]], cells_for(template, lvl))
    }
    n_miss <- unlist(stats$stat[stats$variable == v & stats$stat_name == "N_miss"])
    if (missing[[v]] == "always" || (missing[[v]] == "ifany" && any(n_miss > 0))) {
      miss_cells <- vapply(stat_cols, function(col) {
        sub_braces(missing_stat, stat_fmt_list(stats, v, col, contexts = "missing"))
      }, character(1), USE.NAMES = FALSE)
      add_row(v, "missing", missing_text, miss_cells)
    }
  }
  body <- as.data.frame(
    lapply(names(rows[[1]]), function(nm) vapply(rows, function(r) as.character(r[[nm]]), character(1))),
    stringsAsFactors = FALSE
  )
  names(body) <- names(rows[[1]])
  body
}

# Header labels, indentation, footnotes and header statistics for a freshly
# built summary table. `footnote_prefix` prepends "<prefix>: " to the
# statistic footnote, as tbl_continuous() labels whose variable is summarized
# (observed in gtsummary 2.5.1: "Age: Median (Q1, Q3)").
add_summary_styling <- function(x, statistic, type, df_by, by, footnote_prefix = NULL) {
  stat_cols <- df_by$by_col
  x <- .modify_table_styling(
    x, "label", label = paste0("**", translate_string("Characteristic"), "**"), hide = FALSE
  )
  # "level"/"missing", not `!= "label"`: rows add_variable_group_header()
  # inserts later must stay un-indented, as in gtsummary
  x <- .modify_table_styling(
    x, "label", rows = rows_predicate(quote(row_type %in% c("level", "missing"))), indent = 4L
  )
  x <- .modify_table_styling(x, stat_cols, hide = FALSE)
  footnote <- construct_summary_footnote(statistic, type)
  if (!is.null(footnote) && !is.null(footnote_prefix)) {
    footnote <- paste0(footnote_prefix, ": ", footnote)
  }
  if (!is.null(footnote)) {
    x <- .modify_table_styling(x, stat_cols, footnote = footnote)
  }
  x <- set_header_stats(x, df_by, by)
  header <- x$table_styling$header
  template <- if (is.null(by)) {
    theme_element("tbl_summary-str:header-noby", "**N = {style_number(N)}**")
  } else {
    theme_element("tbl_summary-str:header-withby", "**{level}**  \nN = {style_number(n)}")
  }
  labels <- vapply(stat_cols, function(col) {
    i <- match(col, header$column)
    glue_lite(template, list(
      N = header$modify_stat_N[i], n = header$modify_stat_n[i],
      p = header$modify_stat_p[i], level = header$modify_stat_level[i]
    ), env = environment())
  }, character(1), USE.NAMES = FALSE)
  .modify_table_styling(x, stat_cols, label = labels)
}

set_header_stats <- function(x, df_by, by) {
  header <- x$table_styling$header
  header$modify_stat_N <- df_by$N[1]
  if (is.null(by)) {
    header$modify_stat_level <- translate_string("Overall")
    header$modify_stat_n <- df_by$N[1]
    header$modify_stat_p <- 1
  } else {
    idx <- match(df_by$by_col, header$column)
    header$modify_stat_level[idx] <- df_by$by_chr
    header$modify_stat_n[idx] <- df_by$n
    header$modify_stat_p[idx] <- df_by$p
  }
  x$table_styling$header <- header
  x
}

construct_summary_footnote <- function(statistic, type) {
  notes <- vapply(names(statistic), function(v) {
    if (type[[v]] == "continuous2") {
      return(NA_character_)
    }
    tmpl <- gsub("\\{(p|p_miss|p_nonmiss)\\}%", "{\\1}", statistic[[v]])
    sub_braces(tmpl, template_stat_labels(tmpl))
  }, character(1), USE.NAMES = FALSE)
  notes <- unique(notes[!is.na(notes)])
  if (!length(notes)) {
    return(NULL)
  }
  paste(notes, collapse = "; ")
}
