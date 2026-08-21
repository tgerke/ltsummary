#' Tests available in add_p()
#'
#' @description
#' The tests below are available in [add_p()], by name. They all come from the
#' stats package, so nothing beyond base R is needed to run them. Tests listed
#' with `...` accept additional arguments through `add_p(test.args =)`; for
#' example, to compute a p-value from `t.test()` assuming equal variances, use
#' `tbl_summary(trial, by = trt) |> add_p(age ~ "t.test", test.args = age ~ list(var.equal = TRUE))`.
#'
#' The `test` argument of `add_p()` also accepts the name of a function in
#' your session, or a function itself; see the section on custom functions.
#'
#' @section `tbl_summary() |> add_p()`:
#'
#' | **alias** | **description** | **pseudo-code** | **details** |
#' |---|---|---|---|
#' | `"t.test"` | t-test | `t.test(variable ~ as.factor(by), data = data, conf.level = 0.95, ...)` | `by` must have two levels. Welch's test unless `var.equal = TRUE` is passed in `test.args`. |
#' | `"paired.t.test"` | Paired t-test | `t.test(x = variable in by level 1, y = variable in by level 2, paired = TRUE, conf.level = 0.95, ...)` | Observations are paired on `group`. |
#' | `"oneway.test"` | One-way ANOVA | `oneway.test(variable ~ as.factor(by), data = data, ...)` | Welch's ANOVA unless `var.equal = TRUE` is passed in `test.args`. |
#' | `"kruskal.test"` | Kruskal-Wallis test | `kruskal.test(data[[variable]], as.factor(data[[by]]), ...)` | |
#' | `"wilcox.test"` | Wilcoxon rank sum test | `wilcox.test(as.numeric(variable) ~ as.factor(by), data = data, conf.int = TRUE, conf.level = 0.95, ...)` | `by` must have two levels. |
#' | `"paired.wilcox.test"` | Paired Wilcoxon rank sum test | `wilcox.test(x = variable in by level 1, y = variable in by level 2, paired = TRUE, conf.int = TRUE, conf.level = 0.95, ...)` | Observations are paired on `group`. |
#' | `"mood.test"` | Mood two-sample test of scale | `mood.test(variable ~ as.factor(by), data = data, ...)` | `by` must have two levels. |
#' | `"chisq.test"` | chi-square test of independence | `chisq.test(x = data[[variable]], y = data[[by]], ...)` | With Yates' continuity correction for 2 x 2 tables. |
#' | `"chisq.test.no.correct"` | chi-square test of independence | `chisq.test(x = data[[variable]], y = data[[by]], correct = FALSE, ...)` | |
#' | `"fisher.test"` | Fisher's exact test | `fisher.test(x = data[[variable]], y = data[[by]], conf.level = 0.95, ...)` | For large tables pass `test.args = list(simulate.p.value = TRUE)`. |
#' | `"prop.test"` | Test for equality of proportions | `prop.test(x = successes by level, n = observations by level, conf.level = 0.95, ...)` | Dichotomous variables only; `by` must have two levels. |
#' | `"mcnemar.test"` | McNemar's test | `mcnemar.test(x = table(variable in by level 1, variable in by level 2), ...)` | Observations are paired on `group`. |
#'
#' The method names reported in the footnote are R's, with three shortened:
#' `"Wilcoxon rank sum test"`, `"Pearson's Chi-squared test"` and
#' `"Fisher's exact test"`.
#'
#' @section Custom functions:
#'
#' To report a p-value from a test that is not listed, write a function. It
#' returns a one-row data frame, or a list of scalars, with a column named
#' `"p.value"` and optionally `"method"` (shown in the footnote),
#' `"estimate"`, `"statistic"`, `"std.error"`, `"parameter"`, `"conf.low"` and
#' `"conf.high"`. This is the shape of `broom::tidy()` applied to an `htest`
#' object, so a function ending in `broom::tidy()` works as is.
#'
#' Example calculating a p-value from a t-test assuming a common variance
#' between groups.
#'
#' ```r
#' ttest_common_variance <- function(data, variable, by, ...) {
#'   res <- t.test(data[[variable]] ~ as.factor(data[[by]]), var.equal = TRUE)
#'   list(p.value = res$p.value, method = "t-test with equal variances")
#' }
#'
#' trial |>
#'   tbl_summary(by = trt, include = age) |>
#'   add_p(test = age ~ "ttest_common_variance")
#' ```
#'
#' The function can be passed by name, as above, or as the function object,
#' `add_p(test = age ~ ttest_common_variance)`.
#'
#' ### Function arguments
#'
#' The custom function is called with the arguments
#' `fun(data =, variable =, by =, group =, type =, value =, test.args =, conf.level =, tbl =)`.
#' A function that accepts `...` receives all of them; otherwise only the
#' arguments it declares are passed, so `function(data, variable, by)` is
#' enough for most tests. Include `...` to stay compatible with arguments
#' added in the future.
#'
#' | **argument** | **value** |
#' |---|---|
#' | `data=` | The data frame passed to `tbl_summary()`, without rows with a missing `by` value |
#' | `variable=` | String, the variable name |
#' | `by=` | String, the `by` variable name |
#' | `group=` | String, the `add_p(group =)` variable name, or `NULL` |
#' | `type=` | String, the summary type of the variable |
#' | `value=` | The level shown for a dichotomous variable, or `NULL` |
#' | `test.args=` | The list given for the variable in `add_p(test.args =)`, or an empty list |
#' | `conf.level=` | Confidence level, `0.95` |
#' | `tbl=` | The `tbl_summary` object |
#'
#' Warnings and errors raised by a test are collected, reported once after all
#' tests have run, and the p-value is left `NA`.
#'
#' @name tests
#' @family add statistics
#' @seealso [add_p()], [all_tests()]
#' @examples
#' # Example 1 ----------------------------------
#' # pass arguments to a built-in test
#' trial |>
#'   tbl_summary(by = trt, include = c(age, marker), missing = "no") |>
#'   add_p(test = everything() ~ "t.test", test.args = all_tests("t.test") ~ list(var.equal = TRUE))
#'
#' # Example 2 ----------------------------------
#' # paired tests: `group` identifies the pairs, here a made-up patient id, and
#' # the data must hold complete pairs, one row per treatment per patient
#' trial_paired <- trial[c("trt", "marker", "response")]
#' trial_paired$id <- ave(seq_len(nrow(trial_paired)), trial_paired$trt, FUN = seq_along)
#' trial_paired <- trial_paired[complete.cases(trial_paired), ]
#' trial_paired <- trial_paired[trial_paired$id %in% names(which(table(trial_paired$id) == 2)), ]
#'
#' trial_paired |>
#'   tbl_summary(
#'     by = trt,
#'     include = c(marker, response),
#'     label = list(marker = "Marker Level (ng/mL)", response = "Tumor Response"),
#'     missing = "no"
#'   ) |>
#'   add_p(test = list(marker ~ "paired.wilcox.test", response ~ "mcnemar.test"), group = id)
#'
#' # Example 3 ----------------------------------
#' # a custom test function
#' ttest_common_variance <- function(data, variable, by, ...) {
#'   res <- t.test(data[[variable]] ~ as.factor(data[[by]]), var.equal = TRUE)
#'   list(p.value = res$p.value, method = "t-test with equal variances")
#' }
#'
#' trial |>
#'   tbl_summary(by = trt, include = c(age, marker), missing = "no") |>
#'   add_p(test = all_continuous() ~ ttest_common_variance)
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
