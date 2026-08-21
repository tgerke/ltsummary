#' Tests available in add_p()
#'
#' The `test` argument of [add_p()] accepts the name of a built-in test, the
#' name of a function, or a function. Built-in tests, all from the `stats`
#' package:
#'
#' | Name | Description | Variable types |
#' |---|---|---|
#' | `"t.test"` | Welch two-sample t-test | continuous, two `by` levels |
#' | `"paired.t.test"` | Paired t-test (needs `group`) | continuous, two `by` levels |
#' | `"oneway.test"` | One-way ANOVA not assuming equal variances | continuous |
#' | `"kruskal.test"` | Kruskal-Wallis rank sum test | continuous |
#' | `"wilcox.test"` | Wilcoxon rank sum test | continuous, two `by` levels |
#' | `"paired.wilcox.test"` | Wilcoxon signed rank test (needs `group`) | continuous, two `by` levels |
#' | `"mood.test"` | Mood two-sample test of scale | continuous, two `by` levels |
#' | `"chisq.test"` | Pearson's chi-squared test with continuity correction | categorical |
#' | `"chisq.test.no.correct"` | Pearson's chi-squared test without correction | categorical |
#' | `"fisher.test"` | Fisher's exact test | categorical |
#' | `"prop.test"` | Two-sample test for equality of proportions | dichotomous, two `by` levels |
#' | `"mcnemar.test"` | McNemar's test (needs `group`) | categorical, two `by` levels |
#'
#' @section Custom tests:
#' A custom test is a function with arguments `data`, `variable`, `by` and
#' `...` that returns a data frame or list with an element `p.value` and,
#' optionally, `method` (used in the footnote), `estimate`, `std.error`,
#' `parameter`, `statistic`, `conf.low` and `conf.high`. For example:
#'
#' ```r
#' my_ttest <- function(data, variable, by, ...) {
#'   res <- t.test(data[[variable]] ~ as.factor(data[[by]]))
#'   list(p.value = res$p.value, method = "Student's t-test")
#' }
#' tbl_summary(trial, by = trt, include = age) |> add_p(test = age ~ my_ttest)
#' ```
#'
#' @name tests
#' @family add statistics
NULL

# Uniform interface: every test takes the data, the variable and `by`
# column names, an optional `group` (pairing id) and `type`, the user's
# `test.args`, and returns a one-row data frame with any of the columns
# estimate, std.error, parameter, statistic, conf.low, conf.high, p.value,
# method.
test_registry <- function() {
  list(
    t.test = list(fun = test_t_test, base = stats::t.test),
    paired.t.test = list(fun = test_paired_t_test, base = NULL),
    oneway.test = list(fun = test_oneway_test, base = stats::oneway.test),
    kruskal.test = list(fun = test_kruskal_test, base = stats::kruskal.test),
    wilcox.test = list(fun = test_wilcox_test, base = stats::wilcox.test),
    paired.wilcox.test = list(fun = test_paired_wilcox_test, base = NULL),
    mood.test = list(fun = test_mood_test, base = stats::mood.test),
    chisq.test = list(fun = test_chisq_test, base = stats::chisq.test),
    chisq.test.no.correct = list(fun = test_chisq_test_no_correct, base = NULL),
    fisher.test = list(fun = test_fisher_test, base = stats::fisher.test),
    prop.test = list(fun = test_prop_test, base = stats::prop.test),
    mcnemar.test = list(fun = test_mcnemar_test, base = stats::mcnemar.test)
  )
}

# Convert an htest object to the one-row data frame the pipeline expects.
htest_to_df <- function(res, estimate = NULL) {
  out <- list(
    estimate = estimate,
    parameter = if (length(res$parameter) == 1L) unname(res$parameter),
    statistic = unname(res$statistic),
    conf.low = if (!is.null(res$conf.int)) res$conf.int[1],
    conf.high = if (!is.null(res$conf.int)) res$conf.int[2],
    p.value = res$p.value,
    method = normalise_method(trimws(res$method))
  )
  out <- out[!vapply(out, is.null, logical(1))]
  as.data.frame(out, stringsAsFactors = FALSE)
}

# gtsummary's display names for three of R's method strings
normalise_method <- function(method) {
  switch(method,
    "Wilcoxon rank sum test with continuity correction" = "Wilcoxon rank sum test",
    "Pearson's Chi-squared test with Yates' continuity correction" = "Pearson's Chi-squared test",
    "Fisher's Exact Test for Count Data" = "Fisher's exact test",
    method
  )
}

check_two_levels <- function(data, by, test_name) {
  if (length(unique(stats::na.omit(data[[by]]))) != 2L) {
    abort("The \"", test_name, "\" test requires a `by` variable with exactly two levels.")
  }
}

test_t_test <- function(data, variable, by, test.args = list(), conf.level = 0.95, ...) {
  check_two_levels(data, by, "t.test")
  args <- c(list(data[[variable]] ~ as.factor(data[[by]]), conf.level = conf.level), test.args)
  res <- do.call(stats::t.test, args)
  htest_to_df(res, estimate = unname(res$estimate[1] - res$estimate[2]))
}

test_wilcox_test <- function(data, variable, by, test.args = list(), conf.level = 0.95, ...) {
  check_two_levels(data, by, "wilcox.test")
  args <- c(
    list(as.numeric(data[[variable]]) ~ as.factor(data[[by]]), conf.int = TRUE, conf.level = conf.level),
    test.args
  )
  res <- do.call(stats::wilcox.test, args)
  htest_to_df(res, estimate = unname(res$estimate))
}

test_kruskal_test <- function(data, variable, by, test.args = list(), ...) {
  args <- c(list(as.numeric(data[[variable]]), as.factor(data[[by]])), test.args)
  htest_to_df(do.call(stats::kruskal.test, args))
}

test_oneway_test <- function(data, variable, by, test.args = list(), ...) {
  args <- c(list(data[[variable]] ~ as.factor(data[[by]])), test.args)
  htest_to_df(do.call(stats::oneway.test, args))
}

test_mood_test <- function(data, variable, by, test.args = list(), ...) {
  check_two_levels(data, by, "mood.test")
  args <- c(list(data[[variable]] ~ as.factor(data[[by]])), test.args)
  htest_to_df(do.call(stats::mood.test, args))
}

test_chisq_test <- function(data, variable, by, test.args = list(), ...) {
  args <- c(list(x = data[[variable]], y = data[[by]]), test.args)
  htest_to_df(do.call(stats::chisq.test, args))
}

test_chisq_test_no_correct <- function(data, variable, by, test.args = list(), ...) {
  args <- c(list(x = data[[variable]], y = data[[by]]), list(correct = FALSE), test.args)
  args <- args[!duplicated(names(args), fromLast = TRUE)]
  htest_to_df(do.call(stats::chisq.test, args))
}

test_fisher_test <- function(data, variable, by, test.args = list(), conf.level = 0.95, ...) {
  args <- c(list(x = data[[variable]], y = data[[by]], conf.level = conf.level), test.args)
  res <- do.call(stats::fisher.test, args)
  htest_to_df(res, estimate = if (!is.null(res$estimate)) unname(res$estimate))
}

test_prop_test <- function(data, variable, by, type = NULL, value = NULL, test.args = list(),
                           conf.level = 0.95, ...) {
  check_two_levels(data, by, "prop.test")
  if (is.null(value)) {
    abort("The \"prop.test\" test can only be used with dichotomous variables.")
  }
  keep <- !is.na(data[[variable]]) & !is.na(data[[by]])
  success <- as.character(data[[variable]][keep]) == as.character(value)
  groups <- as.factor(data[[by]][keep])
  args <- c(
    list(x = tapply(success, groups, sum), n = tapply(success, groups, length), conf.level = conf.level),
    test.args
  )
  res <- do.call(stats::prop.test, args)
  htest_to_df(res, estimate = unname(res$estimate[1] - res$estimate[2]))
}

# Reshape a long data frame to one row per pairing id with a column per
# `by` level; used by the paired tests.
paired_wide <- function(data, variable, by, group, test_name) {
  if (is.null(group) || !length(group)) {
    abort("The \"", test_name, "\" test requires the `group` argument to identify the pairs.")
  }
  check_two_levels(data, by, test_name)
  keep <- !is.na(data[[by]]) & !is.na(data[[group]])
  d <- data[keep, c(variable, by, group)]
  levels_by <- levels(as.factor(d[[by]]))
  ids <- unique(d[[group]])
  get_level <- function(lvl) {
    sub <- d[as.character(d[[by]]) == lvl, , drop = FALSE]
    if (anyDuplicated(sub[[group]])) {
      abort("Each value of `group` may appear at most once per `by` level for the \"", test_name, "\" test.")
    }
    sub[[variable]][match(ids, sub[[group]])]
  }
  x1 <- get_level(levels_by[1])
  x2 <- get_level(levels_by[2])
  if (any(is.na(x1) != is.na(x2))) {
    warning("Some values of `group` do not appear in both `by` levels; unpaired observations were dropped.", call. = FALSE)
  }
  list(x1 = x1, x2 = x2)
}

test_paired_t_test <- function(data, variable, by, group = NULL, test.args = list(), conf.level = 0.95, ...) {
  w <- paired_wide(data, variable, by, group, "paired.t.test")
  args <- c(list(x = w$x1, y = w$x2, paired = TRUE, conf.level = conf.level), test.args)
  res <- do.call(stats::t.test, args)
  htest_to_df(res, estimate = unname(res$estimate))
}

test_paired_wilcox_test <- function(data, variable, by, group = NULL, test.args = list(), conf.level = 0.95, ...) {
  w <- paired_wide(data, variable, by, group, "paired.wilcox.test")
  args <- c(list(x = as.numeric(w$x1), y = as.numeric(w$x2), paired = TRUE, conf.int = TRUE, conf.level = conf.level), test.args)
  res <- do.call(stats::wilcox.test, args)
  htest_to_df(res, estimate = unname(res$estimate))
}

test_mcnemar_test <- function(data, variable, by, group = NULL, test.args = list(), ...) {
  w <- paired_wide(data, variable, by, group, "mcnemar.test")
  args <- c(list(x = table(w$x1, w$x2)), test.args)
  htest_to_df(do.call(stats::mcnemar.test, args))
}

# Resolve a user-supplied `test` value to a function carrying a `test_name`
# attribute when it corresponds to a built-in test.
resolve_test <- function(test, variable, env) {
  registry <- test_registry()
  if (is.character(test) && length(test) == 1L) {
    if (test %in% names(registry)) {
      return(structure(registry[[test]]$fun, test_name = test))
    }
    fn <- tryCatch(eval(parse(text = test, keep.source = FALSE)[[1]], envir = env), error = function(e) NULL)
    if (!is.function(fn)) {
      abort(
        "Could not process the `test` argument for variable \"", variable, "\": \"", test,
        "\" is neither a built-in test nor the name of a function. See `?tests` for the ",
        "built-in tests."
      )
    }
    return(structure(fn, test_name = NA_character_))
  }
  if (is.function(test)) {
    for (nm in names(registry)) {
      base <- registry[[nm]]$base
      if (!is.null(base) && identical(test, base)) {
        return(structure(registry[[nm]]$fun, test_name = nm))
      }
    }
    return(structure(test, test_name = NA_character_))
  }
  abort(
    "The value passed in the `test` argument for variable \"", variable,
    "\" must be a string or a function."
  )
}

default_test <- function(data, variable, by, group, type) {
  n_levels <- length(unique(stats::na.omit(data[[by]])))
  if (!is.null(group)) {
    return(NULL)
  }
  if (type %in% c("continuous", "continuous2")) {
    return(if (n_levels == 2L) "wilcox.test" else "kruskal.test")
  }
  # expected cell counts decide between chi-squared and Fisher's exact test
  min_expected <- tryCatch(
    {
      tab <- table(data[[by]], data[[variable]])
      props <- prop.table(tab)
      expected <- outer(rowSums(props), colSums(props)) * sum(tab)
      min(expected)
    },
    error = function(e) Inf
  )
  if (isTRUE(min_expected >= 5) || is.nan(min_expected)) "chisq.test.no.correct" else "fisher.test"
}

# Run one test, collecting warnings and errors instead of failing.
run_test <- function(fun, data, variable, by, group, type, value, test.args, conf.level, tbl) {
  args <- list(
    data = data, variable = variable, by = by, group = group, type = type, value = value,
    test.args = test.args %||% list(), conf.level = conf.level, tbl = tbl
  )
  formals_fun <- names(formals(fun))
  if (!"..." %in% formals_fun) {
    args <- args[names(args) %in% formals_fun]
  }
  res <- capture_stat(do.call(fun, args))
  value <- res$value
  if (!is.data.frame(value) && is.list(value)) {
    value <- as.data.frame(value[lengths(value) == 1L], stringsAsFactors = FALSE)
  }
  if (!is.data.frame(value)) {
    value <- data.frame(p.value = NA_real_)
    if (is.na(res$error)) res$error <- "The test function did not return a data frame or list."
  }
  if (nrow(value) != 1L) {
    value <- data.frame(p.value = NA_real_)
    res$error <- "The test function must return exactly one row."
  }
  list(result = value, warning = res$warning, error = res$error)
}
