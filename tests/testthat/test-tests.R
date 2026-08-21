# The registry functions are called directly here; test-add_p.R covers them
# through add_p(). Expected values come from the matching stats:: call.

test_that("two-sample tests return the statistics of the matching stats:: call", {
  t <- test_t_test(df_small, "num", "grp")
  ref <- t.test(num ~ grp, data = df_small)
  expect_equal(names(t), c("estimate", "parameter", "statistic", "conf.low", "conf.high", "p.value", "method"))
  expect_equal(t$p.value, ref$p.value)
  expect_equal(t$estimate, unname(ref$estimate[1] - ref$estimate[2]))
  expect_equal(c(t$conf.low, t$conf.high), as.numeric(ref$conf.int))
  expect_equal(t$method, "Welch Two Sample t-test")
  expect_equal(test_t_test(df_small, "num", "grp", test.args = list(var.equal = TRUE))$method, "Two Sample t-test")

  # six observations: wilcox.test() warns that the exact interval is coarse
  w <- suppressWarnings(test_wilcox_test(df_small, "num", "grp"))
  ref <- suppressWarnings(wilcox.test(num ~ grp, data = df_small, conf.int = TRUE))
  expect_equal(w$p.value, ref$p.value)
  expect_equal(w$estimate, unname(ref$estimate))
  expect_equal(w$method, "Wilcoxon rank sum exact test")

  m <- test_mood_test(df_small, "num", "grp")
  expect_equal(m$p.value, mood.test(num ~ grp, data = df_small)$p.value)
  expect_equal(names(m), c("statistic", "p.value", "method"))
})

test_that("k-sample tests accept any number of groups", {
  k <- test_kruskal_test(trial, "age", "grade")
  expect_equal(k$p.value, kruskal.test(trial$age, trial$grade)$p.value)
  expect_equal(k$parameter, 2)
  o <- test_oneway_test(trial, "age", "grade", test.args = list(var.equal = TRUE))
  expect_equal(o$p.value, oneway.test(age ~ grade, data = trial, var.equal = TRUE)$p.value)
  expect_equal(o$method, "One-way analysis of means")
})

test_that("categorical tests match stats:: and shorten the method names", {
  chisq <- test_chisq_test(trial, "grade", "trt")
  expect_equal(chisq$p.value, chisq.test(trial$grade, trial$trt)$p.value)
  expect_equal(chisq$method, "Pearson's Chi-squared test")
  two_by_two <- test_chisq_test(trial, "response", "trt")
  expect_equal(two_by_two$p.value, chisq.test(trial$response, trial$trt)$p.value)
  expect_equal(two_by_two$method, "Pearson's Chi-squared test")
  no_correct <- test_chisq_test_no_correct(trial, "response", "trt")
  expect_equal(no_correct$p.value, chisq.test(trial$response, trial$trt, correct = FALSE)$p.value)
  # a user-supplied `correct` wins over the built-in FALSE
  expect_equal(test_chisq_test_no_correct(trial, "response", "trt", test.args = list(correct = TRUE))$p.value, two_by_two$p.value)

  f <- test_fisher_test(trial, "response", "trt")
  ref <- fisher.test(trial$response, trial$trt)
  expect_equal(f$p.value, ref$p.value)
  expect_equal(f$estimate, unname(ref$estimate))
  expect_equal(f$method, "Fisher's exact test")
  expect_false("estimate" %in% names(test_fisher_test(trial, "grade", "trt")))

  p <- test_prop_test(trial, "response", "trt", value = 1)
  counts <- table(trial$trt[!is.na(trial$response)], trial$response[!is.na(trial$response)])
  ref <- prop.test(counts[, "1"], rowSums(counts))
  expect_equal(p$p.value, ref$p.value)
  expect_equal(p$estimate, unname(ref$estimate[1] - ref$estimate[2]))
  expect_equal(p$parameter, 1)
})

test_that("paired tests reshape on the group column", {
  long <- data.frame(
    id = rep(1:4, 2), time = rep(c("pre", "post"), each = 4),
    score = c(10, 12, 9, 14, 11, 15, 9, 16), flag = c(0, 1, 0, 1, 1, 1, 0, 0)
  )
  # by levels sort alphabetically: post (x1) before pre (x2)
  wide <- paired_wide(long, "score", "time", "id", "paired.t.test")
  expect_equal(wide$x1, c(11, 15, 9, 16))
  expect_equal(wide$x2, c(10, 12, 9, 14))
  expect_equal(test_paired_t_test(long, "score", "time", group = "id")$p.value, t.test(wide$x1, wide$x2, paired = TRUE)$p.value)
  expect_equal(test_paired_t_test(long, "score", "time", group = "id")$estimate, mean(wide$x1 - wide$x2))
  expect_equal(
    suppressWarnings(test_paired_wilcox_test(long, "score", "time", group = "id"))$p.value,
    suppressWarnings(wilcox.test(wide$x1, wide$x2, paired = TRUE))$p.value
  )
  expect_equal(
    test_mcnemar_test(long, "flag", "time", group = "id")$p.value,
    mcnemar.test(table(c(1, 1, 0, 0), c(0, 1, 0, 1)))$p.value
  )
  expect_snapshot(paired_wide(long[-1, ], "score", "time", "id", "paired.t.test"))
})

test_that("htest_to_df() keeps only the components the test produced", {
  res <- chisq.test(trial$grade, trial$trt)
  df <- htest_to_df(res)
  expect_s3_class(df, "data.frame")
  expect_equal(nrow(df), 1L)
  expect_equal(names(df), c("parameter", "statistic", "p.value", "method"))
  expect_equal(df$parameter, 2)
  expect_equal(htest_to_df(res, estimate = 3)$estimate, 3)
})

test_that("run_test() accepts lists and reports functions that return neither", {
  as_list <- function(data, variable, by, ...) list(p.value = 0.25, method = "listed", extra = 1:2)
  res <- run_test(as_list, trial, "age", "trt", NULL, "continuous", NULL, NULL, 0.95, NULL)
  expect_equal(res$result, data.frame(p.value = 0.25, method = "listed"))
  expect_true(is.na(res$error))
  as_number <- function(data, variable, by, ...) 0.25
  res <- run_test(as_number, trial, "age", "trt", NULL, "continuous", NULL, NULL, 0.95, NULL)
  expect_true(is.na(res$result$p.value))
  expect_equal(res$error, "The test function did not return a data frame or list.")
  no_dots <- function(data, variable, by) data.frame(p.value = 0.1)
  expect_equal(run_test(no_dots, trial, "age", "trt", NULL, "continuous", NULL, NULL, 0.95, NULL)$result$p.value, 0.1)
})

test_that("the registry functions validate the design", {
  expect_snapshot(test_t_test(trial, "age", "grade"), error = TRUE)
  expect_snapshot(test_prop_test(trial, "grade", "trt"), error = TRUE)
  expect_snapshot(test_paired_t_test(trial, "age", "trt"), error = TRUE)
  doubled <- data.frame(id = c(1, 1, 2, 2), time = c("a", "a", "b", "b"), score = 1:4)
  expect_snapshot(paired_wide(doubled, "score", "time", "id", "paired.t.test"), error = TRUE)
  expect_snapshot(resolve_test(1, "age", environment()), error = TRUE)
})
