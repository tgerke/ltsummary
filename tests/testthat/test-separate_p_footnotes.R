test_that("separate_p_footnotes() replaces the combined add_p() footnote", {
  x <- suppressMessages(tbl_summary(trial, by = trt, include = c(age, grade)) |> add_p()) |>
    separate_p_footnotes()
  fh <- x$table_styling$footnote_header
  expect_true(any(fh$column == "p.value" & fh$remove))
  fb <- x$table_styling$footnote_body
  expect_equal(fb$column, c("p.value", "p.value"))
  expect_equal(fb$footnote, c("Wilcoxon rank sum test", "Pearson's Chi-squared test"))
  expect_equal(names(x$call_list), c("tbl_summary", "add_p", "remove_footnote_header", "separate_p_footnotes"))
  expect_snapshot(snap_styling(x, "footnote_body"))
  expect_snapshot(snap_lt(x))
})

test_that("separate_p_footnotes() covers every shown add_difference() column", {
  x <- suppressMessages(
    tbl_summary(trial, by = trt, include = c(age, response), missing = "no") |> add_difference()
  ) |>
    separate_p_footnotes()
  fb <- x$table_styling$footnote_body
  expect_equal(fb$column, rep(c("estimate", "conf.low", "p.value"), times = 2))
  expect_equal(unique(fb$footnote[1:3]), "Welch Two Sample t-test")
  expect_equal(
    unique(fb$footnote[4:6]),
    "2-sample test for equality of proportions with continuity correction"
  )
})

test_that("variables whose test reports no method are skipped", {
  p_only <- function(data, variable, by, ...) {
    list(p.value = stats::t.test(data[[variable]] ~ data[[by]])$p.value)
  }
  x <- suppressMessages(
    tbl_summary(trial, by = trt, include = c(age, grade)) |> add_p(test = age ~ p_only)
  ) |>
    separate_p_footnotes()
  fb <- x$table_styling$footnote_body
  expect_equal(fb$footnote, "Pearson's Chi-squared test")
})

test_that("separate_p_footnotes() validates its input", {
  tbl <- tbl_summary(trial, by = trt, include = age)
  expect_snapshot(separate_p_footnotes(tbl), error = TRUE)
  both <- suppressMessages(add_p(tbl) |> add_difference())
  expect_snapshot(separate_p_footnotes(both), error = TRUE)
  expect_snapshot(separate_p_footnotes(tbl_regression(lm(age ~ marker, trial))), error = TRUE)
})
