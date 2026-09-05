# a stat_fns function that records what it is called with
recorder <- function() {
  env <- new.env()
  env$log <- list()
  fn <- function(...) {
    env$log[[length(env$log) + 1L]] <- list(...)
    data.frame(s = 1)
  }
  list(fn = fn, env = env)
}

d_small <- data.frame(
  trt = rep(c("A", "B"), each = 4),
  grade = factor(c("I", "I", "II", NA, "I", "II", "II", "II"), levels = c("I", "II", "III")),
  age = c(10, 20, 30, 40, 50, 60, 70, 80)
)

test_that("stat_fns receives the observed gtsummary calling contract", {
  # continuous variable, with `by`: one call per by level
  r <- recorder()
  invisible(tbl_custom_summary(d_small, by = trt, include = age, type = age ~ "continuous",
                               stat_fns = ~r$fn, statistic = ~"{s}"))
  log <- r$env$log
  expect_length(log, 2L)
  a <- log[[1]]
  expect_setequal(names(a), c("x", "data", "full_data", "variable", "by", "strata"))
  expect_false("trt" %in% names(a$data))
  expect_equal(a$x, d_small$age[d_small$trt == "A"])
  expect_identical(a$full_data, d_small)
  expect_equal(a$variable, "age")
  expect_equal(a$by, "trt")
  expect_null(a$strata)

  # categorical variable, with `by`: one call per (by level, variable level)
  # cell, unused levels and empty cells included, with zero-row data
  r2 <- recorder()
  invisible(tbl_custom_summary(d_small, by = trt, include = grade, stat_fns = ~r2$fn, statistic = ~"{s}"))
  log2 <- r2$env$log
  expect_length(log2, 6L)
  b <- log2[[1]]
  expect_null(b$x)
  expect_false(any(c("trt", "grade") %in% names(b$data)))
  expect_equal(b$by, c("trt", "grade"))
  # full_data drops the rows where the variable is missing
  expect_equal(nrow(b$full_data), 7L)
  # the A / grade III cell is empty but still called
  expect_equal(nrow(log2[[3]]$data), 0L)

  # continuous without `by`: by is character(0)
  r3 <- recorder()
  invisible(tbl_custom_summary(d_small, include = age, type = age ~ "continuous",
                               stat_fns = ~r3$fn, statistic = ~"{s}"))
  expect_equal(r3$env$log[[1]]$by, character(0))
})

test_that("cells hold the stat_fns results, hand-computed", {
  mean_age <- function(data, ...) data.frame(m = mean(data$age))
  x <- tbl_custom_summary(d_small, by = trt, include = grade,
                          stat_fns = ~mean_age, statistic = ~"{m}", digits = ~1)
  b <- x$table_body
  # A grade I: mean(10, 20) = 15; A II: 30; B II: mean(60, 70, 80) = 70
  expect_equal(b$stat_1[b$label == "I"], "15.0")
  expect_equal(b$stat_1[b$label == "II"], "30.0")
  expect_equal(b$stat_2[b$label == "II"], "70.0")
  expect_equal(names(x$call_list), "tbl_custom_summary")
  expect_snapshot(snap_body(x))
  expect_snapshot(snap_lt(x))
})

test_that("overall_row summarizes every observation of the by group", {
  mean_age <- function(data, ...) data.frame(m = mean(data$age))
  o <- tbl_custom_summary(d_small, by = trt, include = grade, stat_fns = ~mean_age,
                          statistic = ~"{m}", digits = ~1,
                          overall_row = TRUE, overall_row_label = "All grades")
  expect_equal(o$table_body$variable[1], ".overall")
  expect_equal(o$table_body$label[1], "All grades")
  # every A row counts, the missing-grade one included: mean(10, 20, 30, 40)
  expect_equal(o$table_body$stat_1[1], "25.0")
  last <- tbl_custom_summary(d_small, by = trt, include = grade, stat_fns = ~mean_age,
                             statistic = ~"{m}", overall_row = TRUE, overall_row_last = TRUE)
  expect_equal(last$table_body$variable[nrow(last$table_body)], ".overall")
})

test_that("default digits are guessed as if every variable were continuous", {
  d3 <- data.frame(g = factor(c("a", "b")), flag = c(TRUE, TRUE), m = c(1.2, 3.4))
  fn <- function(data, ...) data.frame(v = 1.23456789)
  x <- tbl_custom_summary(d3, include = c(g, flag, m), type = m ~ "continuous",
                          stat_fns = ~fn, statistic = ~"{v}")
  b <- x$table_body
  # a factor guesses 0 digits, a constant logical 4 (spread < 0.01), and a
  # numeric with spread 2.2 guesses 2
  expect_equal(b$stat_0[b$variable == "g" & b$row_type == "level"], c("1", "1"))
  expect_equal(b$stat_0[b$variable == "flag"], "1.2346")
  expect_equal(b$stat_0[b$variable == "m"], "1.23")
  # named partial digits override per statistic
  y <- tbl_custom_summary(d3, include = m, type = m ~ "continuous", stat_fns = ~fn,
                          statistic = ~"{v}", digits = ~list(v = 3))
  expect_equal(y$table_body$stat_0[1], "1.235")
})

test_that("character statistics pass through unformatted", {
  fn <- function(data, ...) data.frame(txt = "hello", stringsAsFactors = FALSE)
  x <- tbl_custom_summary(d_small, include = age, type = age ~ "continuous",
                          stat_fns = ~fn, statistic = ~"{txt}")
  expect_equal(x$table_body$stat_0[1], "hello")
})

test_that("`type = ~\"continuous\"` is legal on a factor", {
  n_lvls <- function(x, ...) data.frame(k = length(unique(x)))
  x <- tbl_custom_summary(d_small, include = grade, type = grade ~ "continuous",
                          missing = "no", stat_fns = ~n_lvls, statistic = ~"{k}")
  expect_equal(nrow(x$table_body), 1L)
  expect_equal(x$table_body$stat_0[1], "2")
})

test_that("the tbl_summary method surface works by inheritance", {
  mean_age <- function(data, ...) data.frame(m = mean(data$age, na.rm = TRUE))
  x <- suppressMessages(
    tbl_custom_summary(trial, by = trt, include = grade, stat_fns = ~mean_age,
                       statistic = ~"{m}", digits = ~1)
  )
  expect_s3_class(x, c("tbl_custom_summary", "tbl_summary", "ltsummary"), exact = TRUE)
  # add_p() tests the row variable against `by`
  p <- suppressMessages(add_p(x))
  p_oracle <- stats::chisq.test(table(trial$grade, trial$trt))$p.value
  expect_equal(p$table_body$p.value[1], p_oracle, tolerance = 1e-12)
  # add_n() counts the row variable
  expect_equal(add_n(x)$table_body$n[1], "200")
  # inline_text() addresses cells; the cell is the stat_fns mean
  cell_oracle <- mean(trial$age[trial$trt == "Drug A" & trial$grade == "I"], na.rm = TRUE)
  expect_equal(
    inline_text(x, variable = grade, level = "I", column = "stat_1"),
    style_number(cell_oracle, digits = 1)
  )
  # add_overall() rebuilds without duplicating the overall row
  o <- suppressMessages(
    tbl_custom_summary(trial, by = trt, include = grade, stat_fns = ~mean_age,
                       statistic = ~"{m}", digits = ~1, overall_row = TRUE)
  )
  oo <- suppressMessages(add_overall(o))
  expect_equal(sum(oo$table_body$variable == ".overall"), 1L)
  all_oracle <- mean(trial$age, na.rm = TRUE)
  expect_equal(oo$table_body$stat_0[1], style_number(all_oracle, digits = 1))
  # an overall statistic override touches only the overall column
  o2 <- suppressMessages(add_overall(o, statistic = ~"{m} !"))
  expect_match(o2$table_body$stat_0[1], "!$")
  expect_equal(o2$table_body$stat_1, oo$table_body$stat_1)
})

test_that("ratio_summary() computes Poisson-interval ratios", {
  d <- trial[1:20, ]
  res <- ratio_summary("response", "ttdeath")(d)
  num <- sum(d$response, na.rm = TRUE)
  denom <- sum(d$ttdeath)
  pt <- stats::poisson.test(num, denom)
  expect_equal(names(res), c("num", "denom", "ratio", "conf.low", "conf.high"))
  expect_equal(res$ratio, num / denom)
  expect_equal(c(res$conf.low, res$conf.high), pt$conf.int, ignore_attr = TRUE)
  # a non-integer numerator has no interval
  res2 <- ratio_summary("marker", "ttdeath")(d)
  expect_true(is.na(res2$conf.low) && is.na(res2$conf.high))
})

test_that("proportion_summary() reproduces the base-R intervals", {
  d <- data.frame(y = c(rep(1, 5), rep(0, 15)))
  wilson <- proportion_summary("y", value = 1)(d)
  pt <- suppressWarnings(stats::prop.test(5, 20, correct = TRUE))
  expect_equal(names(wilson), c("n", "N", "prop", "conf.low", "conf.high"))
  expect_equal(wilson$n, 5)
  expect_equal(wilson$prop, 0.25)
  expect_equal(c(wilson$conf.low, wilson$conf.high), pt$conf.int, ignore_attr = TRUE)
  ex <- proportion_summary("y", value = 1, method = "exact")(d)
  bt <- stats::binom.test(5, 20)
  expect_equal(c(ex$conf.low, ex$conf.high), bt$conf.int, ignore_attr = TRUE)
  # "asymptotic" is the uncorrected Wald interval
  asym <- proportion_summary("y", value = 1, method = "asymptotic")(d)
  se <- sqrt(0.25 * 0.75 / 20)
  expect_equal(c(asym$conf.low, asym$conf.high), 0.25 + c(-1, 1) * stats::qnorm(0.975) * se)
  # frequency weights repeat the rows
  dw <- data.frame(cls = c("A", "B"), n = c(3L, 1L))
  w <- suppressWarnings(proportion_summary("cls", value = "A", weights = "n")(dw))
  expect_equal(w$N, 4)
  expect_equal(w$prop, 0.75)
  # na.rm = FALSE keeps missing rows in the denominator
  dn <- data.frame(y = c(1, 1, NA, 0))
  expect_equal(suppressWarnings(proportion_summary("y", value = 1, na.rm = FALSE)(dn))$N, 4)
})

test_that("tbl_custom_summary() validates and reports", {
  fn <- function(data, ...) data.frame(m = 1)
  expect_snapshot(tbl_custom_summary(trial, include = age, statistic = ~"{m}"), error = TRUE)
  expect_snapshot(tbl_custom_summary(trial, include = age, stat_fns = ~fn), error = TRUE)
  expect_snapshot(
    tbl_custom_summary(trial, include = age, stat_fns = ~"nope", statistic = ~"{m}"),
    error = TRUE
  )
  expect_snapshot(
    tbl_custom_summary(trial, include = age, stat_fns = ~fn, statistic = ~"{nope}"),
    error = TRUE
  )
  # a return that is not a one-row data frame degrades to a captured error
  bad <- function(data, ...) data.frame(m = 1:2)
  expect_snapshot(x <- tbl_custom_summary(trial, include = age, stat_fns = ~bad, statistic = ~"{m}"))
  # the failed cell renders "NA", as a failed tbl_summary() statistic does
  expect_equal(x$table_body$stat_0[1], "NA")
})

test_that("add_overall() on a custom summary forwards digits and needs a by variable", {
  mean_num <- function(data, variable, ...) data.frame(m = mean(data[[variable]], na.rm = TRUE))
  x <- tbl_custom_summary(df_small, by = grp, include = num, stat_fns = ~mean_num, statistic = ~"{m}",
                          type = num ~ "continuous")
  y <- add_overall(x, digits = ~2)
  # mean of 1, 2, 3, 10, 20
  expect_equal(y$table_body$stat_0[1], style_number(7.2, digits = 2))
  noby <- tbl_custom_summary(df_small, include = num, stat_fns = ~mean_num, statistic = ~"{m}",
                             type = num ~ "continuous")
  expect_message(same <- add_overall(noby), "Returning table unaltered")
  expect_identical(same, noby)
  expect_error(inline_text(noby), "`variable` argument cannot be missing")
})

test_that("tbl_custom_summary() validates its arguments and reports stat_fns conditions", {
  mean_num <- function(data, variable, ...) data.frame(m = mean(data[[variable]], na.rm = TRUE))
  expect_error(tbl_custom_summary(df_small[0, ], include = num, stat_fns = ~mean_num, statistic = ~"{m}"), "at least one row")
  expect_error(tbl_custom_summary(df_small, by = c(grp, cat), include = num, stat_fns = ~mean_num, statistic = ~"{m}"), "length 1 or empty")
  expect_error(tbl_custom_summary(df_small, by = grp, include = grp, stat_fns = ~mean_num, statistic = ~"{m}"), "at least one variable")
  expect_error(tbl_custom_summary(df_small, include = num, stat_fns = ~mean_num, statistic = ~"{m}", missing_stat = "{foo}"), "`missing_stat`")
  expect_error(tbl_custom_summary(df_small, include = c(num, cat), stat_fns = ~mean_num, statistic = num ~ "{m}"), "no value for variable \"cat\"")
  expect_error(tbl_custom_summary(df_small, include = num, stat_fns = ~mean_num, statistic = ~1), "must be a string")
  expect_error(tbl_custom_summary(df_small, include = c(num, cat), stat_fns = num ~ mean_num, statistic = ~"{m}"), "`stat_fns` argument has no value")
  boom <- function(...) stop("boom")
  noisy <- function(data, variable, ...) {
    warning("careful")
    data.frame(m = 1)
  }
  expect_snapshot(x <- tbl_custom_summary(df_small, include = num, stat_fns = ~boom, statistic = ~"{m}", type = num ~ "continuous"))
  expect_equal(x$table_body$stat_0[1], "NA")
  st <- x$stats$tbl_custom_summary
  expect_equal(st$error[st$stat_name == "m"], "boom")
  expect_snapshot(y <- tbl_custom_summary(df_small, include = num, stat_fns = ~noisy, statistic = ~"{m}", type = num ~ "continuous"))
  expect_match(y$table_body$stat_0[1], "^1")
  expect_error(proportion_summary("response", 1, conf.level = 2), "`conf.level`")
  expect_error(proportion_summary(value = 1), "`variable` argument cannot be missing")
})
