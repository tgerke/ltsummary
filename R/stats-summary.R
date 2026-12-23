#' Assign default summary types
#'
#' Determines how each variable is summarized: `"continuous"` (one line of
#' statistics), `"continuous2"` (one line per statistic), `"categorical"` (one
#' line per level) or `"dichotomous"` (one line showing a single level). The
#' rules follow gtsummary: a user-specified `type` wins; a variable with a
#' `value` is dichotomous; logicals, `0/1` numerics and two-level
#' yes/no variables are dichotomous; factors and characters are categorical;
#' numeric, date and time variables with fewer than `cat_threshold` distinct
#' values are categorical and otherwise continuous. Continuous variables get
#' the type `"continuous"` unless `options(ltsummary.default_con_type =
#' "continuous2")` is set.
#'
#' @param data (`data.frame`)\cr A data frame.
#' @param variables (`character`)\cr Variables to assign a type to.
#' @param value (named `list`)\cr Values for dichotomous variables, keyed by
#'   variable name.
#' @param type (named `list`)\cr User-specified types, keyed by variable name.
#' @param cat_threshold (`integer`)\cr Numeric variables with fewer than this
#'   many distinct non-missing values are treated as categorical. The default
#'   can be set with `options(ltsummary.cat_threshold = )`.
#' @param dichotomous_values (named `list`)\cr The level to show for each
#'   dichotomous variable, keyed by variable name. The list takes the place of
#'   the rule for logical, `0/1` and yes/no variables: a variable in it is
#'   dichotomous, and one that is missing from it is not. Default is `NULL`,
#'   which applies the rule. `type` and `value` come before either.
#'
#' @return A named list of summary types.
#' @family summary engine
#' @export
#' @examples
#' assign_summary_type(
#'   data = trial,
#'   variables = c("age", "grade", "response"),
#'   value = NULL
#' )
#'
#' # a numeric variable with few distinct values is categorical by default
#' df <- data.frame(x = rep(1:3, 10))
#' assign_summary_type(df, "x", value = NULL)
#' assign_summary_type(df, "x", value = NULL, cat_threshold = 3L)
#'
#' # name the dichotomous variables instead of having them detected
#' assign_summary_type(
#'   data = trial,
#'   variables = c("age", "grade", "response"),
#'   value = NULL,
#'   dichotomous_values = list(grade = "III")
#' )
assign_summary_type <- function(data, variables, value, type = NULL,
                                cat_threshold = getOption("ltsummary.cat_threshold", 10L),
                                dichotomous_values = NULL) {
  check_data_frame(data)
  # theme > option > built-in default (decisions/0015)
  if (missing(cat_threshold)) {
    cat_threshold <- theme_element("assign_summary_type-arg:cat_threshold", cat_threshold)
  }
  check_scalar_integerish(cat_threshold, min = 1)
  numeric_classes <- c("numeric", "integer", "difftime", "Date", "POSIXt", "double")
  default_continuous <- theme_element(
    "tbl_summary-str:default_con_type",
    getOption("ltsummary.default_con_type", "continuous")
  )
  types <- lapply(variables, function(variable) {
    x <- data[[variable]]
    if (!is.null(type[[variable]])) {
      return(type[[variable]])
    }
    if (!is.null(value[[variable]])) {
      return("dichotomous")
    }
    default_value <- if (is.null(dichotomous_values)) {
      default_dichotomous_value(x)
    } else {
      dichotomous_values[[variable]]
    }
    if (!is.null(default_value)) {
      return("dichotomous")
    }
    if (is.factor(x)) {
      return("categorical")
    }
    if (all(is.na(x))) {
      return("continuous")
    }
    if (is.character(x)) {
      return("categorical")
    }
    if (inherits(x, numeric_classes) && length(unique(stats::na.omit(x))) < cat_threshold) {
      return("categorical")
    }
    if (inherits(x, numeric_classes)) {
      return(default_continuous)
    }
    "categorical"
  })
  stats::setNames(types, variables)
}

default_dichotomous_value <- function(x) {
  if (is.logical(x)) {
    return(TRUE)
  }
  values <- unique(stats::na.omit(x))
  if (inherits(x, c("integer", "numeric")) && setequal(values, c(0, 1))) {
    return(max(values))
  }
  if (is.factor(x) && nlevels(x) == 2L && setequal(toupper(levels(x)), c("NO", "YES"))) {
    return(levels(x)[toupper(levels(x)) == "YES"])
  }
  if (is.character(x) && length(values) == 2L && setequal(toupper(values), c("NO", "YES"))) {
    return(values[toupper(values) == "YES"])
  }
  NULL
}

# Fill in the dichotomous value for variables that need one and check that
# user-supplied values exist.
assign_default_values <- function(data, variables, value, type) {
  for (variable in variables) {
    if (!identical(type[[variable]], "dichotomous")) {
      value[variable] <- list(NULL)
      next
    }
    x <- data[[variable]]
    observed <- if (is.factor(x)) {
      levels(x)
    } else if (is.logical(x)) {
      c(FALSE, TRUE)
    } else {
      unique(stats::na.omit(x))
    }
    if (is.null(value[[variable]])) {
      value[[variable]] <- default_dichotomous_value(x)
    }
    if (is.null(value[[variable]])) {
      abort(
        "Variable \"", variable, "\" is summarized as dichotomous but no `value` could be ",
        "determined. Specify the level to show, e.g. `value = list(", variable, " ~ \"",
        as.character(observed[1]), "\")`."
      )
    }
    if (!as.character(value[[variable]]) %in% as.character(observed)) {
      abort(
        "The value \"", as.character(value[[variable]]), "\" passed in the `value` argument ",
        "for variable \"", variable, "\" is not one of its levels or observed values: ",
        paste0("\"", utils::head(as.character(observed), 10L), "\"", collapse = ", "), "."
      )
    }
  }
  value[variables]
}

#' Assign default formatting functions for summary statistics
#'
#' For every variable, returns a named list of formatting functions keyed by
#' statistic. Continuous statistics default to a number of decimal places
#' guessed from the spread of the variable (the 5th to 95th percentile range:
#' below 0.01 gives 4 decimals, below 0.1 gives 3, below 10 gives 2, below 20
#' gives 1, otherwise 0); integer variables get 0 decimals and dates are shown
#' as text. Counts are formatted with [style_number()] and percentages with
#' [style_percent()]. User-supplied integers become [label_style_number()]
#' (with `scale = 100` for percentages) and user-supplied functions are used
#' as is.
#'
#' @inheritParams assign_summary_type
#' @param statistic (named `list`)\cr Statistic templates keyed by variable,
#'   e.g. `list(age = "{mean} ({sd})")`.
#' @param type (named `list`)\cr Summary types keyed by variable.
#' @param digits (named `list`)\cr User-specified digits keyed by variable:
#'   an integer, a vector of integers, a function, or a list of either. Named
#'   elements apply to the statistic they name, unnamed ones to the statistics
#'   in order.
#'
#' @return A named list (by variable) of named lists (by statistic) of
#'   functions.
#' @family summary engine
#' @export
#' @examples
#' fmt <- assign_summary_digits(
#'   trial,
#'   statistic = list(age = "{mean} ({sd})", grade = "{n} ({p}%)"),
#'   type = list(age = "continuous", grade = "categorical")
#' )
#' fmt$age$mean(45.678)
#' fmt$grade$p(0.456)
assign_summary_digits <- function(data, statistic, type, digits = NULL) {
  check_data_frame(data)
  stat_names <- lapply(statistic, function(x) unique(unlist(extract_braces(x))))
  # gtsummary's percent_fun theme element covers p, p_miss and p_nonmiss
  percent_fun <- theme_element("tbl_summary-fn:percent_fun", label_style_percent())
  missing_fmt <- c(
    rep_named(c("N_obs", "N_miss", "N_nonmiss"), list(label_style_number())),
    rep_named(c("p_miss", "p_nonmiss"), list(percent_fun))
  )
  cat_fmt <- c(
    rep_named(c("n", "N"), list(label_style_number())),
    list(p = percent_fun)
  )
  out <- lapply(names(statistic), function(variable) {
    user <- digits[[variable]]
    if (!is.null(user)) {
      if (is.function(user)) {
        user <- list(user)
      } else if (!is.list(user) && is.atomic(user)) {
        user <- as.list(user)
      }
      # unnamed values go to the statistics in order, then named ones replace
      # the value of the statistic they name
      named <- nzchar(names(user) %||% character(length(user)))
      if (!all(named)) {
        user <- utils::modifyList(
          rep_named(stat_names[[variable]], unname(user[!named])), user[named]
        )
      }
      user <- lapply(seq_along(user), function(i) {
        convert_digits(user[[i]], names(user)[i], variable)
      }) |> stats::setNames(names(user))
      if (setequal(stat_names[[variable]], names(user))) {
        return(utils::modifyList(missing_fmt, user))
      }
    }
    user <- user %||% list()
    if (type[[variable]] %in% c("categorical", "dichotomous")) {
      return(utils::modifyList(c(cat_fmt, missing_fmt), user))
    }
    guessed <- rep_named(stat_names[[variable]], list(guess_continuous_digits(data[[variable]])))
    utils::modifyList(utils::modifyList(guessed, missing_fmt), user)
  })
  stats::setNames(out, names(statistic))
}

convert_digits <- function(value, stat_name, variable) {
  if (is.function(value)) {
    return(value)
  }
  if (is.numeric(value) && length(value) == 1L && !is.na(value) && value == trunc(value)) {
    if (stat_name %in% c("p", "p_miss", "p_nonmiss")) {
      return(label_style_number(digits = value, scale = 100))
    }
    return(label_style_number(digits = value))
  }
  abort(
    "Error in the `digits` argument for variable \"", variable, "\": values must be ",
    "whole numbers or functions."
  )
}

# Recycle `values` over `names` the way rlang::rep_named() does.
rep_named <- function(names, values) {
  if (!length(names)) {
    return(stats::setNames(list(), character()))
  }
  stats::setNames(rep_len(values, length(names)), names)
}

guess_continuous_digits <- function(x) {
  if (all(is.na(x)) || is.integer(x)) {
    return(label_style_number(digits = 0L))
  }
  # tbl_custom_summary() guesses digits for variables of any class; gtsummary's
  # quantile() on a factor errors into 0 digits, so a non-numeric column gets 0
  if (is.factor(x) || is.character(x)) {
    return(label_style_number(digits = 0L))
  }
  if (inherits(x, c("Date", "POSIXct", "POSIXlt"))) {
    return(as.character)
  }
  spread <- tryCatch(
    unname(diff(stats::quantile(as.numeric(x), probs = c(0.05, 0.95), na.rm = TRUE, names = FALSE))),
    error = function(e) NA_real_
  )
  digits <- if (is.na(spread)) {
    0L
  } else if (spread < 0.01) {
    4L
  } else if (spread < 0.1) {
    3L
  } else if (spread < 10) {
    2L
  } else if (spread < 20) {
    1L
  } else {
    0L
  }
  label_style_number(digits = digits)
}

# Labels for every statistic referenced in a template; unknown statistics
# (user functions) are labelled with their own name.
template_stat_labels <- function(template) {
  labels <- default_stat_labels()
  used <- unique(unlist(extract_braces(template)))
  missing <- setdiff(used, names(labels))
  c(labels, stats::setNames(as.list(missing), missing))
}

default_stat_labels <- function() {
  labels <- list(
    mean = "Mean", sd = "SD", var = "Variance", median = "Median", min = "Min",
    max = "Max", sum = "Sum", n = "n", N = "N", p = "%", N_obs = "No. obs.",
    N_miss = "N Missing", N_nonmiss = "N Non-missing", p_miss = "% Missing",
    p_nonmiss = "% Non-missing"
  )
  percentiles <- stats::setNames(as.list(paste0(0:100, "% Centile")), paste0("p", 0:100))
  labels <- c(labels, percentiles)
  labels <- utils::modifyList(labels, list(p25 = "Q1", p50 = "Q2", p75 = "Q3"))
  # language themes translate the labels that have a translation
  lapply(labels, translate_string)
}

missing_stat_names <- c("N_obs", "N_miss", "N_nonmiss", "p_miss", "p_nonmiss")
categorical_stat_names <- c("n", "N", "p")
continuous_builtin_names <- c("mean", "sd", "var", "median", "min", "max", "sum")

# A factor with a level for every value the variable takes, so counts are
# comparable across `by` groups and unused factor levels keep a row.
as_factor_full <- function(x) {
  if (is.factor(x)) {
    return(x)
  }
  if (is.logical(x)) {
    return(factor(x, levels = c(FALSE, TRUE)))
  }
  factor(x, levels = sort(unique(stats::na.omit(x))))
}

# Evaluate an expression, collecting warnings and converting errors to NA so
# one failing statistic does not abort the table.
capture_stat <- function(expr) {
  warnings <- character()
  error <- NA_character_
  value <- withCallingHandlers(
    tryCatch(expr, error = function(e) {
      error <<- conditionMessage(e)
      NA
    }),
    warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
  list(
    value = value,
    warning = if (length(warnings)) paste(unique(warnings), collapse = "; ") else NA_character_,
    error = error
  )
}

continuous_stat_fun <- function(stat_name, env) {
  switch(stat_name,
    mean = function(x) mean(x),
    sd = function(x) stats::sd(x),
    var = function(x) stats::var(x),
    median = function(x) stats::median(x),
    min = function(x) min(x),
    max = function(x) max(x),
    # integers overflow in sum(); gtsummary inherits the same coercion from cards
    sum = function(x) sum(as.double(x)),
    {
      if (grepl("^p\\d{1,3}$", stat_name)) {
        prob <- as.integer(sub("^p", "", stat_name)) / 100
        return(function(x) stats::quantile(x, probs = prob, type = 2, names = FALSE))
      }
      fn <- tryCatch(eval(parse(text = stat_name, keep.source = FALSE)[[1]], envir = env),
                     error = function(e) NULL)
      if (!is.function(fn)) {
        abort(
          "Statistic \"", stat_name, "\" is not a built-in summary statistic and no ",
          "function with that name was found."
        )
      }
      fn
    }
  )
}

# Which statistics a template may use, by summary type. Functions resolvable
# in the caller's environment are also allowed for continuous variables.
check_statistic_available <- function(statistic, type, variable, env) {
  requested <- unique(unlist(extract_braces(statistic)))
  if (!length(requested)) {
    abort(
      "The statistic for variable \"", variable, "\" must reference at least one ",
      "statistic in curly braces, e.g. \"{mean} ({sd})\"."
    )
  }
  if (type %in% c("categorical", "dichotomous")) {
    allowed <- c(categorical_stat_names, missing_stat_names)
    bad <- setdiff(requested, allowed)
    if (length(bad)) {
      abort(
        "Statistic \"", bad[1], "\" is not available for variable \"", variable, "\". ",
        "Select among ", paste0("\"", allowed, "\"", collapse = ", "), "."
      )
    }
    return(invisible(requested))
  }
  for (stat in requested) {
    if (stat %in% c(continuous_builtin_names, missing_stat_names) || grepl("^p\\d{1,3}$", stat)) next
    fn <- tryCatch(eval(parse(text = stat, keep.source = FALSE)[[1]], envir = env), error = function(e) NULL)
    if (!is.function(fn)) {
      abort(
        "Statistic \"", stat, "\" is not available for variable \"", variable, "\". ",
        "Select among \"mean\", \"sd\", \"var\", \"median\", \"min\", \"max\", \"sum\", ",
        "percentiles \"p0\" to \"p100\", \"N_obs\", \"N_miss\", \"N_nonmiss\", \"p_miss\", ",
        "\"p_nonmiss\", or the name of a function."
      )
    }
  }
  invisible(requested)
}

# ---- Long-format statistics -------------------------------------------------
# One row per variable x group x statistic. `column` is the table_body column
# the statistic feeds. This stands in for gtsummary's ARD (decisions/0002).

format_stat <- function(stat, fmt_fun) {
  stat_fmt <- if (is.function(fmt_fun)) {
    tryCatch(as.character(fmt_fun(stat)), error = function(e) NA_character_)
  } else {
    as.character(stat)
  }
  if (!length(stat_fmt)) NA_character_ else stat_fmt[1]
}

# Rows are accumulated as plain lists and assembled into one data frame at the
# end; rbind-ing hundreds of one-row data frames is noticeably slow.
bind_stat_rows <- function(rows) {
  col <- function(name, type) vapply(rows, function(r) r[[name]], type)
  labels <- default_stat_labels()
  stat_name <- col("stat_name", character(1))
  data.frame(
    variable = col("variable", character(1)),
    variable_level = col("variable_level", character(1)),
    group_level = col("group_level", character(1)),
    column = col("column", character(1)),
    context = col("context", character(1)),
    stat_name = stat_name,
    stat_label = vapply(stat_name, function(nm) labels[[nm]] %||% nm, character(1), USE.NAMES = FALSE),
    stat = I(lapply(rows, function(r) r$stat)),
    stat_fmt = col("stat_fmt", character(1)),
    warning = col("warning", character(1)),
    error = col("error", character(1)),
    stringsAsFactors = FALSE
  )
}

# The `by` groups of a summary table: the table_body column, level and row
# indices of each group, plus the df_by frame describing them. Shared with
# compute_continuous_stats().
summary_by_groups <- function(data, by) {
  if (is.null(by)) {
    groups <- list(list(column = "stat_0", level = NA_character_, idx = seq_len(nrow(data))))
    df_by <- data.frame(by = NA_character_, by_col = "stat_0", by_chr = NA_character_,
                        n = nrow(data), N = nrow(data), p = 1, stringsAsFactors = FALSE)
  } else {
    by_fct <- as_factor_full(data[[by]])
    levels_chr <- levels(by_fct)
    groups <- lapply(seq_along(levels_chr), function(i) {
      list(column = paste0("stat_", i), level = levels_chr[i], idx = which(as.integer(by_fct) == i))
    })
    n_by <- vapply(groups, function(g) length(g$idx), integer(1))
    df_by <- data.frame(by = by, by_col = vapply(groups, `[[`, character(1), "column"),
                        by_chr = levels_chr, n = n_by, N = nrow(data), p = n_by / nrow(data),
                        stringsAsFactors = FALSE)
  }
  list(groups = groups, df_by = df_by)
}

# Compute every statistic needed for the table. Returns a list with
#   stats: the long data frame
#   df_by: one row per `by` level (or the single "Overall" column)
compute_summary_stats <- function(data, by, include, type, value, statistic, digits,
                                  percent, env) {
  gb <- summary_by_groups(data, by)
  groups <- gb$groups
  df_by <- gb$df_by

  rows <- list()
  add <- function(variable, variable_level, group_level, column, context, stat_name,
                  stat, fmt_fun, warning = NA_character_, error = NA_character_) {
    rows[[length(rows) + 1L]] <<- list(
      variable = variable, variable_level = as.character(variable_level),
      group_level = as.character(group_level), column = column, context = context,
      stat_name = stat_name, stat = stat, stat_fmt = format_stat(stat, fmt_fun),
      warning = warning, error = error
    )
  }

  for (variable in include) {
    x_all <- data[[variable]]
    var_type <- type[[variable]]
    fmt <- digits[[variable]]
    stat_names <- unique(unlist(extract_braces(statistic[[variable]])))
    fct_all <- if (var_type %in% c("categorical", "dichotomous")) as_factor_full(x_all)

    for (g in groups) {
      x <- x_all[g$idx]
      # missing-data statistics are available to every variable type
      n_obs <- length(x)
      n_miss <- sum(is.na(x))
      miss_stats <- list(N_obs = n_obs, N_miss = n_miss, N_nonmiss = n_obs - n_miss,
                         p_miss = n_miss / n_obs, p_nonmiss = (n_obs - n_miss) / n_obs)
      for (nm in names(miss_stats)) {
        add(variable, NA, g$level, g$column, "missing", nm, miss_stats[[nm]], fmt[[nm]])
      }

      if (var_type %in% c("continuous", "continuous2")) {
        x_obs <- x[!is.na(x)]
        for (nm in setdiff(stat_names, missing_stat_names)) {
          fn <- continuous_stat_fun(nm, env)
          res <- capture_stat(fn(x_obs))
          add(variable, NA, g$level, g$column, "summary", nm, res$value, fmt[[nm]], res$warning, res$error)
        }
      } else {
        fct <- fct_all[g$idx]
        counts <- table(fct)
        denominators <- switch(percent,
          column = rep(sum(counts), length(counts)),
          row = as.vector(table(fct_all)),
          cell = rep(sum(!is.na(fct_all)), length(counts))
        )
        keep <- if (var_type == "dichotomous") as.character(value[[variable]]) else levels(fct)
        for (lvl in keep) {
          i <- match(lvl, levels(fct))
          lvl_stats <- list(n = as.integer(counts[[i]]), N = as.integer(denominators[[i]]),
                            p = as.integer(counts[[i]]) / denominators[[i]])
          for (nm in names(lvl_stats)) {
            add(variable, lvl, g$level, g$column, "tabulate", nm, lvl_stats[[nm]], fmt[[nm]])
          }
        }
      }
    }
  }
  list(stats = bind_stat_rows(rows), df_by = df_by)
}

# Errors and warnings captured while computing statistics are reported once,
# after the table is built, as gtsummary does.
report_stat_conditions <- function(stats, fun_name, by_variable = FALSE) {
  for (kind in c("error", "warning")) {
    sel <- !is.na(stats[[kind]])
    if (!any(sel)) next
    msgs <- unique(paste0(
      "* For variable \"", stats$variable[sel], "\"",
      if (by_variable) "" else paste0(" and \"", stats$stat_name[sel], "\" statistic"),
      ": ", stats[[kind]][sel]
    ))
    inform(
      "The following ", kind, "s were returned during `", fun_name, "`:\n",
      paste(msgs, collapse = "\n")
    )
  }
  invisible(stats)
}

# Pull formatted statistics for one variable/column/level as a named list.
stat_fmt_list <- function(stats, variable, column, variable_level = NULL, contexts = NULL) {
  sel <- stats$variable == variable & stats$column == column
  if (!is.null(variable_level)) {
    sel <- sel & (stats$variable_level %in% variable_level | is.na(stats$variable_level))
  } else {
    sel <- sel & is.na(stats$variable_level)
  }
  if (!is.null(contexts)) sel <- sel & stats$context %in% contexts
  sub <- stats[sel, , drop = FALSE]
  stats::setNames(as.list(sub$stat_fmt), sub$stat_name)
}
