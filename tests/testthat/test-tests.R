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

test_that("the effect sizes reproduce effectsize's definitions", {
  # df_small: a is 1, 2, 3 (mean 2, variance 1) and b is 10, 20 (mean 15,
  # variance 50); the pooled variance is (2 * 1 + 1 * 50) / 3
  x <- c(1, 2, 3)
  y <- c(10, 20)
  s_pooled <- sqrt(52 / 3)
  hn <- 1 / 3 + 1 / 2
  d <- test_cohens_d(df_small, "num", "grp")
  expect_equal(names(d), c("estimate", "conf.low", "conf.high", "method"))
  expect_equal(d$estimate, -13 / s_pooled)
  expect_equal(d$method, "Cohen's D")
  # the limits are noncentrality parameters, scaled, whose 97.5% and 2.5%
  # quantiles at df = 3 equal the t statistic
  t <- -13 / (s_pooled * sqrt(hn))
  expect_equal(pt(t, 3, ncp = d$conf.low / sqrt(hn)), 0.975)
  expect_equal(pt(t, 3, ncp = d$conf.high / sqrt(hn)), 0.025)
  expect_equal(ncp_t_limits(t, 3, 0.95), c(d$conf.low, d$conf.high) / sqrt(hn))
  # Hedges' g is d times the exact correction J(df) = G(df/2) / (sqrt(df/2) G((df-1)/2))
  J <- gamma(3 / 2) / (sqrt(3 / 2) * gamma(1))
  g <- test_hedges_g(df_small, "num", "grp")
  expect_equal(g$estimate, d$estimate * J)
  expect_equal(c(g$conf.low, g$conf.high), c(d$conf.low, d$conf.high) * J)
  expect_equal(g$method, "Hedge's G")

  # unpooled: the root mean of the variances, and Welch's degrees of freedom
  u <- test_cohens_d(df_small, "num", "grp", test.args = list(pooled_sd = FALSE))
  expect_equal(u$estimate, -13 / sqrt((1 + 50) / 2))
  se <- sqrt(1 / 3 + 50 / 2)
  hn_u <- 2 * (2 * 1 + 3 * 50) / (3 * 2 * (1 + 50))
  df_welch <- unname(t.test(x, y)$parameter)
  expect_equal(pt(-13 / se, df_welch, ncp = u$conf.low / sqrt(hn_u)), 0.975)
  expect_equal(test_cohens_d(df_small, "num", "grp", test.args = list(var.equal = FALSE))$estimate, u$estimate)
  # var.equal wins over pooled_sd, as in effectsize
  expect_equal(test_cohens_d(df_small, "num", "grp", test.args = list(pooled_sd = FALSE, var.equal = TRUE))$estimate, d$estimate)

  # mu shifts the difference; a one-sided interval is the two-sided one at
  # 2 * conf.level - 1 with the open side unbounded
  expect_equal(test_cohens_d(df_small, "num", "grp", test.args = list(mu = -3))$estimate, -10 / s_pooled)
  ninety <- test_cohens_d(df_small, "num", "grp", conf.level = 0.9)
  greater <- test_cohens_d(df_small, "num", "grp", test.args = list(alternative = "greater"))
  expect_equal(c(greater$conf.low, greater$conf.high), c(ninety$conf.low, Inf))
  less <- test_cohens_d(df_small, "num", "grp", test.args = list(alternative = "l"))
  expect_equal(c(less$conf.low, less$conf.high), c(-Inf, ninety$conf.high))

  # paired: post (x1) minus pre (x2) is 1, 3, 0, 2, over its standard deviation
  long <- data.frame(
    id = rep(1:4, 2), time = rep(c("pre", "post"), each = 4),
    score = c(10, 12, 9, 14, 11, 15, 9, 16)
  )
  pd <- test_paired_cohens_d(long, "score", "time", group = "id")
  expect_equal(pd$estimate, 1.5 / sqrt(5 / 3))
  t_p <- 1.5 / (sqrt(5 / 3) / 2)
  expect_equal(pt(t_p, 3, ncp = pd$conf.low * 2), 0.975)
  expect_equal(pt(t_p, 3, ncp = pd$conf.high * 2), 0.025)
  expect_equal(pd$method, "Paired Cohen's D")
  pg <- test_paired_hedges_g(long, "score", "time", group = "id")
  expect_equal(pg$estimate, pd$estimate * J)
  expect_equal(pg$method, "Paired Hedge's G")
  # an incomplete pair is dropped, with the reshape's warning
  long$score[8] <- NA
  expect_warning(pd3 <- test_paired_cohens_d(long, "score", "time", group = "id"), "unpaired observations")
  expect_equal(pd3$estimate, mean(c(1, 3, 0)) / sd(c(1, 3, 0)))

  # no variance: an infinite estimate and missing limits, as in effectsize
  flat <- data.frame(g = c("a", "a", "b", "b"), v = c(1, 1, 2, 2))
  z <- test_cohens_d(flat, "v", "g")
  expect_equal(z$estimate, -Inf)
  expect_equal(c(z$conf.low, z$conf.high), c(NA_real_, NA_real_))
  expect_equal(ncp_t_limits(NA_real_, 3, 0.95), c(NA_real_, NA_real_))
})

test_that("the effect sizes match effectsize", {
  skip_if_not_installed("effectsize")
  # effectsize approximates the noncentral t roots with optim(), so its
  # limits sit about 1e-7 from the exact ones (decisions/0012)
  expect_effectsize <- function(res, ref) {
    expect_equal(res$estimate, ref[[1]])
    expect_equal(c(res$conf.low, res$conf.high), c(ref$CI_low, ref$CI_high), tolerance = 1e-6)
  }
  complete <- trial[!is.na(trial$marker), ]
  quiet <- function(...) effectsize::cohens_d(..., verbose = FALSE)
  expect_effectsize(test_cohens_d(trial, "marker", "trt"), quiet(marker ~ trt, data = complete))
  expect_effectsize(test_hedges_g(trial, "marker", "trt"), effectsize::hedges_g(marker ~ trt, data = complete, verbose = FALSE))
  expect_effectsize(
    test_cohens_d(trial, "marker", "trt", test.args = list(pooled_sd = FALSE, mu = 0.2), conf.level = 0.9),
    quiet(marker ~ trt, data = complete, pooled_sd = FALSE, mu = 0.2, ci = 0.9)
  )
  expect_effectsize(
    test_cohens_d(trial, "marker", "trt", test.args = list(alternative = "greater")),
    quiet(marker ~ trt, data = complete, alternative = "greater")
  )
  long <- data.frame(
    id = rep(1:4, 2), time = rep(c("pre", "post"), each = 4),
    score = c(10, 12, 9, 14, 11, 15, 9, 16)
  )
  expect_effectsize(test_paired_cohens_d(long, "score", "time", group = "id"), quiet(long$score[5:8], long$score[1:4], paired = TRUE))
  expect_effectsize(test_paired_hedges_g(long, "score", "time", group = "id"), effectsize::hedges_g(long$score[5:8], long$score[1:4], paired = TRUE, verbose = FALSE))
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
  # the effect sizes: numeric variables, no group or adj.vars, and named,
  # known test.args
  expect_snapshot(test_cohens_d(df_small, "cat", "grp"), error = TRUE)
  expect_snapshot(test_cohens_d(df_small, "num", "grp", group = "flag"), error = TRUE)
  expect_snapshot(test_paired_cohens_d(df_small, "num", "grp", group = "flag", adj.vars = "cat"), error = TRUE)
  expect_snapshot(test_cohens_d(df_small, "num", "grp", test.args = list(reference = "a")), error = TRUE)
  expect_snapshot(test_paired_hedges_g(df_small, "num", "grp", group = "flag", test.args = list(pooled_sd = FALSE)), error = TRUE)
  expect_snapshot(test_cohens_d(df_small, "num", "grp", test.args = list(TRUE)), error = TRUE)
  expect_snapshot(test_cohens_d(df_small, "num", "grp", test.args = list(pooled_sd = NA)), error = TRUE)
  expect_snapshot(test_cohens_d(df_small, "num", "grp", test.args = list(mu = "0")), error = TRUE)
  expect_snapshot(test_cohens_d(df_small, "num", "grp", test.args = list(alternative = "both")), error = TRUE)
  one_sided <- data.frame(g = c("a", "a", "b"), v = c(1, 2, NA))
  expect_snapshot(test_cohens_d(one_sided, "v", "g"), error = TRUE)
  # built in for add_difference() only
  expect_snapshot(resolve_test("cohens_d", "age", environment(), "add_p"), error = TRUE)
})

test_that("pseudo_inverse() of a zero matrix is the transposed zero matrix", {
  expect_equal(pseudo_inverse(matrix(0, 2, 3)), matrix(0, 3, 2))
})
