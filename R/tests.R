#' Tests and methods available in add_p() and add_difference()
#'
#' @description
#' The tests below are available in [add_p()] and [add_difference()], by
#' name. They are computed with the stats package (and survival for survival
#' tables), so nothing beyond base R is needed to run them. Tests listed
#' with `...` accept additional arguments through `test.args`; for example,
#' to compute a p-value from `t.test()` assuming equal variances, use
#' `tbl_summary(trial, by = trt) |> add_p(age ~ "t.test", test.args = age ~ list(var.equal = TRUE))`.
#'
#' The `test` argument also accepts the name of a function in your session,
#' or a function itself; see the section on custom functions.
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
#' | `"ancova"` | ANCOVA | `lm(variable ~ by + adj.vars, data = data)` | `by` must have two levels; the estimate is the difference between its first and second level, adjusted for `adj.vars`. |
#'
#' The method names reported in the footnote are R's, with three shortened:
#' `"Wilcoxon rank sum test"`, `"Pearson's Chi-squared test"` and
#' `"Fisher's exact test"`.
#'
#' @section `tbl_summary() |> add_difference()`:
#'
#' | **alias** | **description** | **pseudo-code** | **details** |
#' |---|---|---|---|
#' | `"t.test"` | t-test | `t.test(variable ~ as.factor(by), data = data, conf.level = conf.level, ...)` | The difference in means. |
#' | `"wilcox.test"` | Wilcoxon rank sum test | `wilcox.test(as.numeric(variable) ~ as.factor(by), data = data, conf.int = TRUE, conf.level = conf.level, ...)` | The Hodges-Lehmann estimate of the difference in location. |
#' | `"paired.t.test"` | Paired t-test | `t.test(x = variable in by level 1, y = variable in by level 2, paired = TRUE, conf.level = conf.level, ...)` | Observations are paired on `group`. |
#' | `"prop.test"` | Test for equality of proportions | `prop.test(x = successes by level, n = observations by level, conf.level = conf.level, ...)` | Dichotomous variables only; the difference in proportions. |
#' | `"ancova"` | ANCOVA | `lm(variable ~ by + adj.vars, data = data)` | The adjusted difference in means, with `confint()`'s interval. "One-way ANOVA" in the footnote without `adj.vars`. |
#' | `"smd"` | Standardized mean difference | `smd::smd(x = data[[variable]], g = data[[by]], std.error = TRUE)`, computed in base R | Continuous variables use the population variance of each group; factors use the multinomial covariance of the level proportions (Yang and Dalton, 2012). The interval is normal. No p-value. |
#' | `"cohens_d"` | Cohen's d | `effectsize::cohens_d(variable ~ by, data = data, ci = conf.level, ...)`, computed in base R | Numeric variables; `by` must have two levels. The difference in means over the pooled standard deviation, or over the root mean of the two variances with Welch's degrees of freedom when `test.args` passes `pooled_sd = FALSE`; `mu` and `alternative` are also accepted. The interval is the noncentral t interval. No p-value. |
#' | `"hedges_g"` | Hedges' g | `effectsize::hedges_g(variable ~ by, data = data, ci = conf.level, ...)`, computed in base R | Cohen's d and its limits times the exact small-sample correction. |
#' | `"paired_cohens_d"` | Paired Cohen's d | `effectsize::cohens_d(x = variable in by level 1, y = variable in by level 2, paired = TRUE, ci = conf.level, ...)`, computed in base R | Observations are paired on `group`; the mean of the pair differences over their standard deviation. `mu` and `alternative` are accepted in `test.args`. |
#' | `"paired_hedges_g"` | Paired Hedges' g | `effectsize::hedges_g(x = variable in by level 1, y = variable in by level 2, paired = TRUE, ci = conf.level, ...)`, computed in base R | Paired Cohen's d and its limits times the exact small-sample correction. |
#'
#' Not available in ltsummary: `"emmeans"` (emmeans), `"lme4"` and
#' `"ancova_lme4"` (lme4).
#'
#' @section `tbl_continuous() |> add_p()`:
#'
#' | **alias** | **description** | **pseudo-code** | **details** |
#' |---|---|---|---|
#' | `"anova_2way"` | Two-way ANOVA | `lm(continuous_variable ~ variable + by, data = data)`, the omnibus F-test | Both predictors as factors, the include variable first. The default when the table has a `by` variable. |
#' | `"t.test"`, `"oneway.test"`, `"kruskal.test"`, `"wilcox.test"`, `"ancova"` | The `tbl_summary()` tests with the roles swapped | as above, with `variable = continuous_variable` and `by = variable` | Cannot be used when the table has a `by` variable; the p-value is left missing. |
#'
#' A custom function receives the include variable as `variable =`, the `by`
#' variable as `by =` and the summarized variable as `continuous_variable =`.
#' Not available in ltsummary: `"aov"`, `"lme4"` and `"ancova_lme4"`.
#'
#' @section `tbl_survfit() |> add_p()`:
#'
#' | **alias** | **description** | **pseudo-code** |
#' |---|---|---|
#' | `"logrank"` | Log-rank test | `survival::survdiff(Surv(.) ~ variable, data, rho = 0)` |
#' | `"petopeto_gehanwilcoxon"` | Peto & Peto modification of Gehan-Wilcoxon test | `survival::survdiff(Surv(.) ~ variable, data, rho = 1)` |
#' | `"survdiff"` | G-rho family test | `survival::survdiff(Surv(.) ~ variable, data, ...)` |
#' | `"coxph_lrt"` | Cox regression (LRT) | `survival::coxph(Surv(.) ~ variable, data, ...)`, the likelihood ratio test of `summary()` |
#' | `"coxph_wald"` | Cox regression (Wald) | `survival::coxph(Surv(.) ~ variable, data, ...)`, the Wald test of `summary()` |
#' | `"coxph_score"` | Cox regression (Score) | `survival::coxph(Surv(.) ~ variable, data, ...)`, the score test of `summary()` |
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
#' `fun(data =, variable =, by =, group =, type =, value =, test.args =, conf.level =, tbl =, adj.vars =)`.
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
#' | `conf.level=` | Confidence level, `0.95` in `add_p()` and `add_difference(conf.level =)` |
#' | `tbl=` | The `tbl_summary` object |
#' | `adj.vars=` | Character vector, the `adj.vars` variable names, or `NULL` |
#' | `continuous_variable=` | String, the summarized variable of a `tbl_continuous()` table, or `NULL` |
#'
#' Warnings and errors raised by a test are collected, reported once after all
#' tests have run, and the p-value is left `NA`.
#'
#' @name tests
#' @family add statistics
#' @seealso [add_p()], [add_difference()], [all_tests()]
#' @examples
#' # Example 1 ----------------------------------
#' # pass arguments to a built-in test
#' trial |>
#'   tbl_summary(by = trt, include = c(age, marker), missing = "no") |>
#'   add_p(
#'     test = everything() ~ "t.test",
#'     test.args = all_tests("t.test") ~ list(var.equal = TRUE)
#'   )
#'
#' # Example 2 ----------------------------------
#' # paired tests: `group` identifies the pairs, here a made-up patient id, and
#' # the data must hold complete pairs, one row per treatment per patient
#' trial_paired <- trial[c("trt", "marker", "response")]
#' trial_paired$id <- ave(seq_len(nrow(trial)), trial$trt, FUN = seq_along)
#' trial_paired <- trial_paired[complete.cases(trial_paired), ]
#' pair_size <- ave(trial_paired$id, trial_paired$id, FUN = length)
#' trial_paired <- trial_paired[pair_size == 2, ]
#'
#' trial_paired |>
#'   tbl_summary(
#'     by = trt,
#'     include = c(marker, response),
#'     label = list(
#'       marker = "Marker Level (ng/mL)",
#'       response = "Tumor Response"
#'     ),
#'     missing = "no"
#'   ) |>
#'   add_p(
#'     test = list(marker ~ "paired.wilcox.test", response ~ "mcnemar.test"),
#'     group = id
#'   )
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
# `add_p` and `add_difference` say which function the test is built in for,
# as in gtsummary: a name that is not built in for the calling function is
# looked up as a user function.
test_registry <- function() {
  list(
    t.test = list(fun = test_t_test, base = stats::t.test, add_p = TRUE, add_difference = TRUE),
    paired.t.test = list(fun = test_paired_t_test, base = NULL, add_p = TRUE, add_difference = TRUE),
    oneway.test = list(fun = test_oneway_test, base = stats::oneway.test, add_p = TRUE, add_difference = FALSE),
    kruskal.test = list(fun = test_kruskal_test, base = stats::kruskal.test, add_p = TRUE, add_difference = FALSE),
    wilcox.test = list(fun = test_wilcox_test, base = stats::wilcox.test, add_p = TRUE, add_difference = TRUE),
    paired.wilcox.test = list(fun = test_paired_wilcox_test, base = NULL, add_p = TRUE, add_difference = FALSE),
    mood.test = list(fun = test_mood_test, base = stats::mood.test, add_p = TRUE, add_difference = FALSE),
    chisq.test = list(fun = test_chisq_test, base = stats::chisq.test, add_p = TRUE, add_difference = FALSE),
    chisq.test.no.correct = list(fun = test_chisq_test_no_correct, base = NULL, add_p = TRUE, add_difference = FALSE),
    fisher.test = list(fun = test_fisher_test, base = stats::fisher.test, add_p = TRUE, add_difference = FALSE),
    prop.test = list(fun = test_prop_test, base = stats::prop.test, add_p = TRUE, add_difference = TRUE),
    mcnemar.test = list(fun = test_mcnemar_test, base = stats::mcnemar.test, add_p = TRUE, add_difference = FALSE),
    ancova = list(fun = test_ancova, base = NULL, add_p = TRUE, add_difference = TRUE),
    smd = list(fun = test_smd, base = NULL, add_p = FALSE, add_difference = TRUE),
    cohens_d = list(fun = test_cohens_d, base = NULL, add_p = FALSE, add_difference = TRUE),
    hedges_g = list(fun = test_hedges_g, base = NULL, add_p = FALSE, add_difference = TRUE),
    paired_cohens_d = list(fun = test_paired_cohens_d, base = NULL, add_p = FALSE, add_difference = TRUE),
    paired_hedges_g = list(fun = test_paired_hedges_g, base = NULL, add_p = FALSE, add_difference = TRUE)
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

# Arguments a test does not use are an error, as in gtsummary; the error is
# captured by run_test() and reported with the variable.
check_unused_args <- function(test_name, ...) {
  args <- list(...)
  for (nm in names(args)) {
    if (!is.null(args[[nm]]) && length(args[[nm]])) {
      abort("The `", nm, "` argument is not used for the \"", test_name, "\" test.")
    }
  }
  invisible(NULL)
}

# lm(variable ~ by + adj.vars), with the levels of `by` reversed so the
# estimate is level 1 minus level 2; the interval is confint()'s, the one
# broom reports.
test_ancova <- function(data, variable, by, adj.vars = NULL, group = NULL, test.args = list(),
                        conf.level = 0.95, ...) {
  check_unused_args("ancova", group = group, test.args = test.args)
  check_two_levels(data, by, "ancova")
  d <- data[c(variable, by, adj.vars)]
  d[[by]] <- factor(as.character(d[[by]]), levels = rev(levels(as_factor_full(d[[by]]))))
  formula <- stats::reformulate(backtick(c(by, adj.vars)), response = backtick(variable))
  fit <- stats::lm(formula, data = d)
  # the coefficient of `by`, the first term of the model
  i <- which(attr(stats::model.matrix(fit), "assign") == 1L)
  coefs <- summary(fit)$coefficients
  ci <- stats::confint(fit, level = conf.level)
  data.frame(
    estimate = unname(coefs[i, "Estimate"]), std.error = unname(coefs[i, "Std. Error"]),
    statistic = unname(coefs[i, "t value"]), p.value = unname(coefs[i, "Pr(>|t|)"]),
    conf.low = unname(ci[i, 1]), conf.high = unname(ci[i, 2]),
    method = if (is.null(adj.vars)) "One-way ANOVA" else "ANCOVA",
    stringsAsFactors = FALSE
  )
}

# smd::smd(x, g, std.error = TRUE) in base R: numeric variables use the
# population variance of each group, factors and characters the multinomial
# covariance of the level proportions, and the distance uses the
# Moore-Penrose inverse of the average covariance (Yang and Dalton, 2012).
# The standard error is Hedges and Olkin's, and the limits are normal.
test_smd <- function(data, variable, by, group = NULL, adj.vars = NULL, test.args = list(),
                     conf.level = 0.95, ...) {
  check_unused_args("smd", group = group, adj.vars = adj.vars, test.args = test.args)
  check_two_levels(data, by, "smd")
  keep <- !is.na(data[[variable]]) & !is.na(data[[by]])
  x <- data[[variable]][keep]
  g <- droplevels(as_factor_full(data[[by]][keep]))
  if (is.integer(x)) {
    values <- sort(unique(x))
    if (length(values) == 2L && all(values != c(0, 1))) {
      warning(
        "x has two levels, but they are not code as 0/1. SMD is being computed based on the values ",
        paste(values, collapse = ","), ".", call. = FALSE
      )
    }
  }
  moments <- function(v) {
    if (is.factor(v) || is.character(v)) {
      p <- as.vector(prop.table(table(factor(v, levels = levels(as.factor(x))))))
      list(n = length(v), mean = p, var = diag(p, nrow = length(p)) - outer(p, p))
    } else {
      v <- as.numeric(v)
      m <- sum(v) / length(v)
      list(n = length(v), mean = m, var = matrix(sum((v - m)^2) / length(v)))
    }
  }
  parts <- lapply(split(x, g), moments)
  D <- parts[[1]]$mean - parts[[2]]$mean
  S <- (parts[[1]]$var + parts[[2]]$var) / 2
  d <- sqrt(drop(t(D) %*% pseudo_inverse(S) %*% D))
  if (length(D) == 1L) d <- d * sign(D)
  n <- c(parts[[1]]$n, parts[[2]]$n)
  std.error <- sqrt(sum(n) / prod(n) + d^2 / (2 * sum(n)))
  z <- stats::qnorm((1 - conf.level) / 2)
  data.frame(
    estimate = d, std.error = std.error, conf.low = d + z * std.error, conf.high = d - z * std.error,
    method = "Standardized Mean Difference", stringsAsFactors = FALSE
  )
}

# MASS::ginv() without MASS: the Moore-Penrose inverse from the singular
# value decomposition, with the same tolerance.
pseudo_inverse <- function(X, tol = sqrt(.Machine$double.eps)) {
  s <- svd(X)
  positive <- s$d > max(tol * s$d[1L], 0)
  if (all(positive)) {
    s$v %*% (1 / s$d * t(s$u))
  } else if (!any(positive)) {
    array(0, dim(X)[2L:1L])
  } else {
    s$v[, positive, drop = FALSE] %*% ((1 / s$d[positive]) * t(s$u[, positive, drop = FALSE]))
  }
}

# effectsize::cohens_d() and hedges_g() (effectsize 1.0.3) in base R: the
# difference in means over the pooled standard deviation, or over the root
# mean of the two variances with Welch's degrees of freedom when
# `pooled_sd = FALSE`; for the paired forms, the mean of the pair differences
# over their standard deviation. The limits are the noncentral t interval,
# the two noncentrality parameters whose alpha/2 and 1 - alpha/2 quantiles at
# the degrees of freedom equal the t statistic, scaled by the root of the
# variance factor. Hedges' g multiplies the estimate and the limits by the
# exact small-sample correction J. The method strings are cardx's.
test_effect_size <- function(data, variable, by, test_name, adjust, paired, group = NULL,
                             adj.vars = NULL, test.args = list(), conf.level = 0.95) {
  if (paired) {
    check_unused_args(test_name, adj.vars = adj.vars)
  } else {
    check_unused_args(test_name, group = group, adj.vars = adj.vars)
  }
  args <- effect_size_args(test_name, test.args, paired)
  if (!is.numeric(data[[variable]])) {
    abort(
      "The \"", test_name, "\" test requires a numeric variable; `", variable, "` is ",
      class(data[[variable]])[1], "."
    )
  }
  if (paired) {
    w <- paired_wide(data, variable, by, group, test_name)
    keep <- !is.na(w$x1) & !is.na(w$x2)
    differences <- as.numeric(w$x1[keep]) - as.numeric(w$x2[keep])
    n <- length(differences)
    diff <- mean(differences)
    s <- stats::sd(differences)
    hn <- 1 / n
    se <- s / sqrt(n)
    df <- n - 1
  } else {
    check_two_levels(data, by, test_name)
    keep <- !is.na(data[[variable]]) & !is.na(data[[by]])
    groups <- split(as.numeric(data[[variable]][keep]), droplevels(as_factor_full(data[[by]][keep])))
    if (length(groups) != 2L) {
      abort("The \"", test_name, "\" test requires observations of `", variable, "` in both `by` levels.")
    }
    x <- groups[[1]]
    y <- groups[[2]]
    n1 <- length(x)
    n2 <- length(y)
    diff <- mean(x) - mean(y)
    s1 <- stats::sd(x)
    s2 <- stats::sd(y)
    if (args$pooled_sd) {
      s <- sqrt(((n1 - 1) * s1^2 + (n2 - 1) * s2^2) / (n1 + n2 - 2))
      hn <- 1 / n1 + 1 / n2
      se <- s * sqrt(hn)
      df <- n1 + n2 - 2
    } else {
      s <- sqrt((s1^2 + s2^2) / 2)
      hn <- 2 * (n2 * s1^2 + n1 * s2^2) / (n1 * n2 * (s1^2 + s2^2))
      se1 <- sqrt(s1^2 / n1)
      se2 <- sqrt(s2^2 / n2)
      se <- sqrt(se1^2 + se2^2)
      df <- se^4 / (se1^4 / (n1 - 1) + se2^4 / (n2 - 1))
    }
  }
  estimate <- (diff - args$mu) / s
  # a one-sided interval is the two-sided one at 2 * conf.level - 1 with the
  # open side unbounded, as in effectsize
  level <- if (args$alternative == "two.sided") conf.level else 2 * conf.level - 1
  limits <- ncp_t_limits((diff - args$mu) / se, df, level) * sqrt(hn)
  if (args$alternative == "less") limits[1] <- -Inf
  if (args$alternative == "greater") limits[2] <- Inf
  if (adjust) {
    J <- exp(lgamma(df / 2) - log(sqrt(df / 2)) - lgamma((df - 1) / 2))
    estimate <- estimate * J
    limits <- limits * J
  }
  method <- switch(test_name,
    cohens_d = "Cohen's D", hedges_g = "Hedge's G",
    paired_cohens_d = "Paired Cohen's D", paired_hedges_g = "Paired Hedge's G"
  )
  data.frame(
    estimate = estimate, conf.low = limits[1], conf.high = limits[2], method = method,
    stringsAsFactors = FALSE
  )
}

test_cohens_d <- function(data, variable, by, group = NULL, adj.vars = NULL, test.args = list(),
                          conf.level = 0.95, ...) {
  test_effect_size(data, variable, by, "cohens_d", adjust = FALSE, paired = FALSE, group = group,
                   adj.vars = adj.vars, test.args = test.args, conf.level = conf.level)
}

test_hedges_g <- function(data, variable, by, group = NULL, adj.vars = NULL, test.args = list(),
                          conf.level = 0.95, ...) {
  test_effect_size(data, variable, by, "hedges_g", adjust = TRUE, paired = FALSE, group = group,
                   adj.vars = adj.vars, test.args = test.args, conf.level = conf.level)
}

test_paired_cohens_d <- function(data, variable, by, group = NULL, adj.vars = NULL, test.args = list(),
                                 conf.level = 0.95, ...) {
  test_effect_size(data, variable, by, "paired_cohens_d", adjust = FALSE, paired = TRUE, group = group,
                   adj.vars = adj.vars, test.args = test.args, conf.level = conf.level)
}

test_paired_hedges_g <- function(data, variable, by, group = NULL, adj.vars = NULL, test.args = list(),
                                 conf.level = 0.95, ...) {
  test_effect_size(data, variable, by, "paired_hedges_g", adjust = TRUE, paired = TRUE, group = group,
                   adj.vars = adj.vars, test.args = test.args, conf.level = conf.level)
}

# The `test.args` an effect-size method accepts: `pooled_sd`, or its alias
# `var.equal` which wins when both are given, `mu` and `alternative`.
# effectsize drops any other name silently; here it is an error.
effect_size_args <- function(test_name, test.args, paired) {
  accepted <- c("mu", "alternative", if (!paired) c("pooled_sd", "var.equal"))
  nms <- names(test.args)
  if (length(test.args) && (is.null(nms) || any(!nzchar(nms)))) {
    abort("Every element of `test.args` for the \"", test_name, "\" test must be named.")
  }
  unknown <- setdiff(nms, accepted)
  if (length(unknown)) {
    abort(
      "The `", unknown[1], "` argument is not used for the \"", test_name, "\" test; `test.args` ",
      "accepts ", paste0("`", accepted, "`", collapse = ", "), "."
    )
  }
  pooled_sd <- test.args[["var.equal"]] %||% test.args[["pooled_sd"]] %||% TRUE
  if (!is.logical(pooled_sd) || length(pooled_sd) != 1L || is.na(pooled_sd)) {
    abort("The `pooled_sd` argument for the \"", test_name, "\" test must be TRUE or FALSE.")
  }
  mu <- test.args[["mu"]] %||% 0
  if (!is.numeric(mu) || length(mu) != 1L || is.na(mu)) {
    abort("The `mu` argument for the \"", test_name, "\" test must be a single number.")
  }
  alternative <- tryCatch(
    match.arg(test.args[["alternative"]] %||% "two.sided", c("two.sided", "less", "greater")),
    error = function(e) {
      abort(
        "The `alternative` argument for the \"", test_name, "\" test must be one of ",
        "\"two.sided\", \"less\" or \"greater\"."
      )
    }
  )
  list(pooled_sd = pooled_sd, mu = mu, alternative = alternative)
}

# The two noncentrality parameters whose alpha/2 and 1 - alpha/2 quantiles at
# `df` equal `t`, in increasing order. pt() decreases in the noncentrality
# parameter, so each is the root of pt(t, df, ncp) - p, found with uniroot()
# to 1e-10 where effectsize approximates the pair jointly with optim() to
# 1e-9. NA when `t` or `df` is not finite, as when a group has no variance.
ncp_t_limits <- function(t, df, conf.level) {
  if (!is.finite(t) || !is.finite(df)) {
    return(c(NA_real_, NA_real_))
  }
  alpha <- 1 - conf.level
  root <- function(p) {
    f <- function(ncp) suppressWarnings(stats::pt(t, df, ncp = ncp)) - p
    for (width in 2^(0:60)) {
      if (f(t - width) > 0 && f(t + width) < 0) {
        return(stats::uniroot(f, c(t - width, t + width), tol = 1e-10)$root)
      }
    }
    NA_real_
  }
  c(root(1 - alpha / 2), root(alpha / 2))
}

# Resolve a user-supplied `test` value to a function carrying a `test_name`
# attribute when it corresponds to a built-in test of `calling_fun`.
resolve_test <- function(test, variable, env, calling_fun = "add_p") {
  registry <- test_registry()
  registry <- registry[vapply(registry, function(r) isTRUE(r[[calling_fun]]), logical(1))]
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

default_test <- function(data, variable, by, group, type, adj.vars = NULL, calling_fun = "add_p") {
  n_levels <- length(unique(stats::na.omit(data[[by]])))
  continuous <- type %in% c("continuous", "continuous2")
  if (calling_fun == "add_difference") {
    if (!is.null(group)) {
      return(NULL)
    }
    if (continuous) {
      return(if (is.null(adj.vars)) "t.test" else "ancova")
    }
    if (is.null(adj.vars) && type == "dichotomous") {
      return("prop.test")
    }
    if (is.null(adj.vars) && type == "categorical") {
      return("smd")
    }
    return(NULL)
  }
  if (!is.null(group)) {
    return(NULL)
  }
  if (!is.null(adj.vars)) {
    return(if (continuous && n_levels == 2L) "ancova" else NULL)
  }
  if (continuous) {
    # a theme may replace the default tests, e.g. theme_ltsummary_mean_sd()
    return(if (n_levels == 2L) {
      theme_element("add_p.tbl_summary-attr:test.continuous_by2", "wilcox.test")
    } else {
      theme_element("add_p.tbl_summary-attr:test.continuous", "kruskal.test")
    })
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
  if (isTRUE(min_expected >= 5) || is.nan(min_expected)) {
    theme_element("add_p.tbl_summary-attr:test.categorical", "chisq.test.no.correct")
  } else {
    theme_element("add_p.tbl_summary-attr:test.categorical.low_count", "fisher.test")
  }
}

# Run one test, collecting warnings and errors instead of failing.
# `continuous_variable` is only set by `add_p()` on a tbl_continuous table.
run_test <- function(fun, data, variable, by, group, type, value, test.args, conf.level, tbl,
                     adj.vars = NULL, continuous_variable = NULL) {
  args <- list(
    data = data, variable = variable, by = by, group = group, type = type, value = value,
    test.args = test.args %||% list(), conf.level = conf.level, tbl = tbl, adj.vars = adj.vars,
    continuous_variable = continuous_variable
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
  # a failed test leaves every statistic missing, as gtsummary does
  na_result <- as.data.frame(rep_named(test_result_columns, list(NA_real_)))
  if (!is.data.frame(value)) {
    value <- na_result
    if (is.na(res$error)) res$error <- "The test function did not return a data frame or list."
  }
  if (nrow(value) != 1L) {
    value <- na_result
    res$error <- "The test function must return exactly one row."
  }
  list(result = value, warning = res$warning, error = res$error)
}
