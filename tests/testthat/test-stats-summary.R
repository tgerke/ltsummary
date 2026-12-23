test_that("assign_summary_type() follows the gtsummary rules", {
  d <- data.frame(
    lgl = c(TRUE, FALSE, NA), zero_one = c(0L, 1L, 1L), yes_no = factor(c("No", "Yes", "No")),
    yn_chr = c("yes", "NO", "yes"), fct = factor(c("a", "b", "c")), chr = c("a", "b", "a"),
    few = c(1, 2, 3), many = seq(1, 30, by = 1.5)[1:3] * 1000, all_na = NA_real_,
    dt = as.Date("2024-01-01") + 0:2, stringsAsFactors = FALSE
  )
  d$many <- c(1.5, 22.7, 300.1)
  types <- assign_summary_type(d, names(d), value = list())
  expect_equal(types$lgl, "dichotomous")
  expect_equal(types$zero_one, "dichotomous")
  expect_equal(types$yes_no, "dichotomous")
  expect_equal(types$yn_chr, "dichotomous")
  expect_equal(types$fct, "categorical")
  expect_equal(types$chr, "categorical")
  expect_equal(types$few, "categorical")
  expect_equal(types$all_na, "continuous")
  expect_equal(types$dt, "categorical")
  expect_equal(assign_summary_type(d, "few", value = list(), cat_threshold = 2L)$few, "continuous")
  expect_equal(assign_summary_type(d, "many", value = list(), cat_threshold = 10L)$many, "categorical")
  expect_equal(assign_summary_type(d, "fct", value = list(fct = "a"))$fct, "dichotomous")
  expect_equal(assign_summary_type(d, "fct", value = list(), type = list(fct = "dichotomous"))$fct, "dichotomous")
  expect_equal(assign_summary_type(trial, "age", value = list())$age, "continuous")
  withr::local_options(ltsummary.cat_threshold = 3L)
  expect_equal(assign_summary_type(d, "few", value = list())$few, "continuous")
})

test_that("dichotomous_values replaces the detection of dichotomous variables", {
  types <- function(...) unlist(assign_summary_type(trial, c("age", "grade", "response"), ...))
  expect_equal(
    types(value = NULL, dichotomous_values = list(grade = "III")),
    c(age = "continuous", grade = "dichotomous", response = "categorical")
  )
  expect_equal(
    types(value = NULL, dichotomous_values = list()),
    c(age = "continuous", grade = "categorical", response = "categorical")
  )
  # `type` and `value` come first
  expect_equal(
    types(value = NULL, type = list(grade = "categorical"), dichotomous_values = list(grade = "III"))[["grade"]],
    "categorical"
  )
  expect_equal(types(value = list(response = 0), dichotomous_values = list())[["response"]], "dichotomous")
})

test_that("default_dichotomous_value() returns the level to show", {
  expect_true(default_dichotomous_value(c(TRUE, NA)))
  expect_equal(default_dichotomous_value(c(0, 1, 1)), 1)
  expect_equal(default_dichotomous_value(c(0L, 1L)), 1L)
  expect_null(default_dichotomous_value(c(1, 1)))
  expect_equal(default_dichotomous_value(factor(c("NO", "Yes"))), "Yes")
  expect_equal(default_dichotomous_value(c("no", "YES", "no")), "YES")
  expect_null(default_dichotomous_value(c("no", "yes", "maybe")))
  expect_null(default_dichotomous_value(factor(c("a", "b"))))
})

test_that("assign_default_values() fills and validates dichotomous values", {
  d <- data.frame(resp = c(0, 1, 1), grade = factor(c("I", "II", "III")), x = c(1, 2, 3))
  v <- assign_default_values(d, c("resp", "grade", "x"), list(grade = "III"),
                             list(resp = "dichotomous", grade = "dichotomous", x = "continuous"))
  expect_equal(v, list(resp = 1, grade = "III", x = NULL))
  expect_snapshot(
    assign_default_values(d, "x", list(), list(x = "dichotomous")),
    error = TRUE
  )
  expect_snapshot(
    assign_default_values(d, "grade", list(grade = "IV"), list(grade = "dichotomous")),
    error = TRUE
  )
})

test_that("rep_named() recycles values over names", {
  expect_equal(rep_named(c("a", "b", "c"), 1:2), c(a = 1L, b = 2L, c = 1L))
  expect_equal(rep_named(character(), 1), stats::setNames(list(), character()))
})

test_that("guess_continuous_digits() follows the spread rule", {
  expect_equal(guess_continuous_digits(c(0.001, 0.002, 0.003))(0.123456), "0.1235")
  expect_equal(guess_continuous_digits(c(0.01, 0.05, 0.09))(0.123456), "0.123")
  expect_equal(guess_continuous_digits(c(1, 5, 9))(0.123456), "0.12")
  expect_equal(guess_continuous_digits(c(1, 10, 19))(0.123456), "0.1")
  expect_equal(guess_continuous_digits(c(1, 50, 100))(0.123456), "0")
  expect_equal(guess_continuous_digits(c(1L, 2L))(0.5), "1")
  expect_equal(guess_continuous_digits(c(NA_real_, NA_real_))(0.5), "1")
  expect_identical(guess_continuous_digits(as.Date("2024-01-01") + 0:3), as.character)
  expect_equal(guess_continuous_digits(trial$age)(45.6), "46")
  expect_equal(guess_continuous_digits(trial$marker)(0.456), "0.46")
  expect_equal(guess_continuous_digits(trial$ttdeath)(12.34), "12.3")
})

test_that("assign_summary_digits() builds formatting functions per statistic", {
  statistic <- list(age = "{mean} ({sd})", grade = "{n} ({p}%)", marker = "{median}")
  type <- list(age = "continuous", grade = "categorical", marker = "continuous")
  fmt <- assign_summary_digits(trial, statistic, type)
  expect_equal(fmt$age$mean(45.678), "46")
  expect_equal(fmt$age$N_miss(11), "11")
  expect_equal(fmt$age$p_miss(0.055), "5.5")
  expect_equal(fmt$grade$n(1234), "1,234")
  expect_equal(fmt$grade$p(0.456), "46")
  expect_equal(fmt$marker$median(0.4567), "0.46")

  fmt <- assign_summary_digits(trial, statistic, type, digits = list(
    age = c(1, 2), grade = c(0, 1), marker = list(median = label_style_sigfig(digits = 3))
  ))
  expect_equal(fmt$age$mean(45.678), "45.7")
  expect_equal(fmt$age$sd(1.2345), "1.23")
  expect_equal(fmt$grade$p(0.456), "45.6")
  expect_equal(fmt$grade$N_miss(12), "12")
  expect_equal(fmt$marker$median(0.4567), "0.457")
  expect_equal(fmt$marker$N_miss(3), "3")

  fmt <- assign_summary_digits(trial, statistic["age"], type["age"], digits = list(age = 3))
  expect_equal(fmt$age$sd(1), "1.000")
  fmt <- assign_summary_digits(trial, statistic["age"], type["age"], digits = list(age = as.character))
  expect_equal(fmt$age$mean(1.5), "1.5")
  expect_snapshot(assign_summary_digits(trial, statistic["age"], type["age"], digits = list(age = 1.5)), error = TRUE)
})

test_that("assign_summary_digits() combines unnamed and named values", {
  statistic <- list(age = "{median} ({p25}, {p75})")
  digits_of <- function(digits) {
    assign_summary_digits(trial, statistic, list(age = "continuous"), digits = list(age = digits))$age
  }
  # the unnamed value covers every statistic, the named one replaces its own
  fmt <- digits_of(list(2, p75 = 3))
  expect_equal(c(fmt$median(1), fmt$p25(1), fmt$p75(1)), c("1.00", "1.00", "1.000"))
  fmt <- digits_of(c(2, p75 = 3))
  expect_equal(c(fmt$median(1), fmt$p25(1), fmt$p75(1)), c("1.00", "1.00", "1.000"))
  # unnamed values keep their order wherever the named one stands
  fmt <- digits_of(list(p25 = 0, 1, 2))
  expect_equal(c(fmt$median(1), fmt$p25(1), fmt$p75(1)), c("1.0", "1", "1.0"))
  # functions mix with integers, and a missing-row statistic can be named
  fmt <- digits_of(list(as.character, p25 = 1, p_miss = 2))
  expect_equal(c(fmt$median(1.25), fmt$p25(1.25), fmt$p75(1.25)), c("1.25", "1.3", "1.25"))
  expect_equal(fmt$p_miss(0.055), "5.50")
  # named values alone leave the other statistics at their defaults
  fmt <- digits_of(list(p75 = 1))
  expect_equal(c(fmt$median(47), fmt$p75(57)), c("47", "57.0"))
})

test_that("default_stat_labels() covers percentiles", {
  labels <- default_stat_labels()
  expect_equal(labels$median, "Median")
  expect_equal(labels$p25, "Q1")
  expect_equal(labels$p50, "Q2")
  expect_equal(labels$p10, "10% Centile")
  expect_equal(labels$p, "%")
})

test_that("as_factor_full() and sort_data_infreq() keep every level", {
  expect_equal(levels(as_factor_full(c(TRUE, NA))), c("FALSE", "TRUE"))
  expect_equal(levels(as_factor_full(c(3, 1, 2, NA))), c("1", "2", "3"))
  expect_equal(levels(as_factor_full(c("b", "a"))), c("a", "b"))
  f <- factor(c("a", "b"), levels = c("a", "b", "c"))
  expect_identical(as_factor_full(f), f)
  x <- c("b", "b", "a", "c", "c", "c")
  attr(x, "label") <- "lbl"
  s <- sort_data_infreq(x)
  expect_equal(levels(s), c("c", "b", "a"))
  expect_equal(attr(s, "label"), "lbl")
  expect_equal(levels(sort_data_infreq(factor(c("a", "b", "b"), levels = c("a", "b", "c")))), c("b", "a", "c"))
})

test_that("continuous_stat_fun() resolves built-ins, percentiles, and user functions", {
  x <- c(1, 2, 3, 10, 20)
  expect_equal(continuous_stat_fun("median", environment())(x), 3)
  expect_equal(continuous_stat_fun("p25", environment())(x), 2)
  expect_equal(continuous_stat_fun("p75", environment())(x), 10)
  expect_equal(continuous_stat_fun("sum", environment())(c(.Machine$integer.max, 1L)), 2147483648)
  my_fun <- function(v) max(v) - min(v)
  expect_equal(continuous_stat_fun("my_fun", environment())(x), 19)
  expect_equal(continuous_stat_fun("stats::mad", environment())(x), stats::mad(x))
  expect_snapshot(continuous_stat_fun("nope", environment()), error = TRUE)
})

test_that("capture_stat() records warnings and errors", {
  res <- capture_stat(min(numeric()))
  expect_equal(res$value, Inf)
  expect_match(res$warning, "no non-missing arguments")
  res <- capture_stat(stop("boom"))
  expect_true(is.na(res$value))
  expect_equal(res$error, "boom")
  res <- capture_stat(mean(1:3))
  expect_equal(res$value, 2)
  expect_true(is.na(res$warning))
})

test_that("check_statistic_available() rejects unknown statistics", {
  expect_snapshot(check_statistic_available("{N} ({mean})", "continuous", "age", environment()), error = TRUE)
  expect_snapshot(check_statistic_available("{mean}", "categorical", "grade", environment()), error = TRUE)
  expect_snapshot(check_statistic_available("no braces", "continuous", "age", environment()), error = TRUE)
  expect_invisible(check_statistic_available("{n} ({p}%) {N_miss}", "dichotomous", "resp", environment()))
  expect_invisible(check_statistic_available("{p5} {mean} {stats::mad}", "continuous", "age", environment()))
})

test_that("compute_summary_stats() produces the long table", {
  type <- list(num = "continuous", cat = "categorical", flag = "dichotomous")
  statistic <- list(num = "{median} ({p25}, {p75})", cat = "{n} ({p}%)", flag = "{n} ({p}%)")
  digits <- assign_summary_digits(df_small, statistic, type)
  res <- compute_summary_stats(df_small, "grp", c("num", "cat", "flag"), type, list(flag = TRUE),
                               statistic, digits, "column", environment())
  expect_equal(res$df_by$by_col, c("stat_1", "stat_2"))
  expect_equal(res$df_by$n, c(3L, 3L))
  s <- res$stats
  expect_equal(unique(s$context), c("missing", "summary", "tabulate"))
  get <- function(variable, column, stat_name, level = NA) {
    s$stat_fmt[s$variable == variable & s$column == column & s$stat_name == stat_name & (is.na(level) | s$variable_level %in% level)]
  }
  expect_equal(get("num", "stat_1", "median"), "2.0")
  expect_equal(get("num", "stat_2", "median"), "15.0")
  expect_equal(get("num", "stat_2", "N_miss"), "1")
  expect_equal(get("cat", "stat_1", "p", "x"), "67")
  expect_equal(get("cat", "stat_2", "n", "y"), "2")
  expect_equal(get("flag", "stat_2", "p", "TRUE"), "50")
  expect_equal(nrow(s[s$variable == "flag" & s$context == "tabulate", ]), 6L)
})

test_that("guess_continuous_digits() falls back to no decimals when the spread is undefined", {
  # a list column has no quantiles: quantile() errors and the guess is 0 digits
  expect_equal(guess_continuous_digits(list(1:2, 3:4))(1234.56), style_number(1234.56, digits = 0))
  expect_equal(guess_continuous_digits(c(NA_real_, NA_real_))(1234.56), style_number(1234.56, digits = 0))
})
