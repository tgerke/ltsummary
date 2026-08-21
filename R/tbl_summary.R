#' Summary table
#'
#' Builds a table of descriptive statistics for the variables in a data frame,
#' optionally split by the levels of a `by` variable. Continuous variables are
#' summarised with the median and quartiles, categorical variables with counts
#' and percentages, and dichotomous variables on a single line. Every default
#' can be changed per variable with the formula-list syntax shown in the
#' examples. The interface follows `gtsummary::tbl_summary()`.
#'
#' @param data (`data.frame`)\cr A data frame.
#' @param by ([selector][selectors])\cr A single column to split the table
#'   by. Rows with a missing `by` value are dropped with a message.
#' @param label ([formula-list][syntax])\cr Variable labels, e.g.
#'   `list(age ~ "Age, years")`. Defaults to the `label` attribute of the
#'   column, or the column name.
#' @param statistic ([formula-list][syntax])\cr Statistics to display, as
#'   strings with the statistic names in curly braces. Continuous variables
#'   may use `{mean}`, `{sd}`, `{var}`, `{median}`, `{min}`, `{max}`, `{sum}`,
#'   any percentile `{p0}` to `{p100}`, and the name of any function of one
#'   argument; categorical variables may use `{n}`, `{N}` and `{p}`. All
#'   variables may use `{N_obs}`, `{N_miss}`, `{N_nonmiss}`, `{p_miss}` and
#'   `{p_nonmiss}`. A `"continuous2"` variable takes a vector of strings, one
#'   per line.
#' @param digits ([formula-list][syntax])\cr Number of decimal places, or
#'   formatting functions, for the statistics of a variable: a single value
#'   applied to every statistic, a vector recycled over the statistics in the
#'   order they appear, or a named list such as `list(mean = 1, sd = 2)`. See
#'   [assign_summary_digits()] for the defaults.
#' @param type ([formula-list][syntax])\cr Summary type: `"continuous"`,
#'   `"continuous2"`, `"categorical"` or `"dichotomous"`. See
#'   [assign_summary_type()] for the defaults.
#' @param value ([formula-list][syntax])\cr For dichotomous variables, the
#'   level to display, e.g. `list(grade ~ "III")`.
#' @param missing (`string` or [formula-list][syntax])\cr Whether to add a row
#'   counting missing values: `"ifany"` (the default), `"no"` or `"always"`.
#'   A formula list sets the behaviour per variable.
#' @param missing_text (`string`)\cr Label of the missing-value row.
#' @param missing_stat (`string`)\cr Statistic shown in the missing-value row,
#'   using `{N_obs}`, `{N_miss}`, `{N_nonmiss}`, `{p_miss}` or `{p_nonmiss}`.
#' @param sort ([formula-list][syntax])\cr Order of the levels of categorical
#'   variables: `"alphanumeric"` (the order of the factor levels) or
#'   `"frequency"` (most frequent first).
#' @param percent (`string`)\cr Denominator of the percentages of categorical
#'   variables: `"column"` (the default), `"row"` or `"cell"`.
#' @param include ([selector][selectors])\cr Variables to summarise. Defaults
#'   to every column; the `by` variable is never summarised.
#'
#' @return An object of class `c("tbl_summary", "ltsummary")`.
#' @family table builders
#' @seealso [add_p()], [add_overall()], [add_n()], [modify_header()],
#'   [bold_labels()], [as_lt()]
#' @export
#' @examples
#' tbl_summary(trial, include = c(age, grade, response))
#'
#' tbl_summary(
#'   trial,
#'   by = trt,
#'   include = c(age, marker, grade, response),
#'   statistic = list(all_continuous() ~ "{mean} ({sd})", all_categorical() ~ "{n} / {N} ({p}%)"),
#'   digits = list(age ~ 1),
#'   label = list(grade ~ "Tumor Grade"),
#'   missing = "no"
#' )
#'
#' # one line per statistic
#' tbl_summary(
#'   trial,
#'   include = c(age, marker),
#'   type = all_continuous() ~ "continuous2",
#'   statistic = all_continuous() ~ c("{median} ({p25}, {p75})", "{min}, {max}")
#' )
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
  if (is.data.frame(percent)) {
    abort("Passing a data frame in the `percent` argument is not supported by ltsummary.")
  }
  percent <- arg_match(percent, c("column", "row", "cell"))
  if (is.character(missing)) {
    missing <- arg_match(missing, c("ifany", "no", "always"))
  }
  check_string(missing_text)
  check_string(missing_stat)

  tbl_summary_impl(
    data = data, by = by, include = include, label = label, statistic = statistic,
    digits = digits, type = type, value = value, missing = missing,
    missing_text = missing_text, missing_stat = missing_stat, sort = sort,
    percent = percent, env = env, call = match.call()
  )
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

  statistic <- resolve_formula_list(statistic, include, env, "statistic", meta = meta, data = data)
  statistic <- fill_formula_defaults(statistic, include, function(v) {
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

  sort <- resolve_formula_list(sort, include, env, "sort", meta = meta, data = data)
  check_formula_list_values(
    sort, "sort",
    function(v) is.character(v) && length(v) == 1L && v %in% c("alphanumeric", "frequency"),
    "one of \"alphanumeric\" or \"frequency\""
  )
  sort <- fill_formula_defaults(sort, include, "alphanumeric")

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

  digits <- resolve_formula_list(digits, include, env, "digits", meta = meta, data = data)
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
        "Variable \"", v, "\" is class <", class(x)[1], "> and cannot be summarised as ",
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
# built summary table.
add_summary_styling <- function(x, statistic, type, df_by, by) {
  stat_cols <- df_by$by_col
  x <- .modify_table_styling(
    x, "label", label = paste0("**", translate_string("Characteristic"), "**"), hide = FALSE
  )
  x <- .modify_table_styling(
    x, "label", rows = rows_predicate(quote(row_type != "label")), indent = 4L
  )
  x <- .modify_table_styling(x, stat_cols, hide = FALSE)
  footnote <- construct_summary_footnote(statistic, type)
  if (!is.null(footnote)) {
    x <- .modify_table_styling(x, stat_cols, footnote = footnote)
  }
  x <- set_header_stats(x, df_by, by)
  header <- x$table_styling$header
  template <- if (is.null(by)) {
    "**N = {style_number(N)}**"
  } else {
    "**{level}**  \nN = {style_number(n)}"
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
