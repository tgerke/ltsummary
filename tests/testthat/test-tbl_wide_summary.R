test_that("continuous statistics go wide, one column per element", {
  x <- tbl_wide_summary(trial, include = c(age, marker))
  b <- x$table_body
  expect_equal(names(b), c("variable", "var_type", "var_label", "row_type", "label", "stat_1", "stat_2"))
  # oracle: median and quartiles of age (type-2 quantiles, as tbl_summary uses)
  q_age <- unname(stats::quantile(trial$age, c(0.25, 0.5, 0.75), na.rm = TRUE, type = 2))
  expect_equal(b$stat_1[1], style_number(q_age[2]))
  expect_equal(b$stat_2[1], paste0(style_number(q_age[1]), ", ", style_number(q_age[3])))
  h <- x$table_styling$header
  expect_equal(h$label[match(c("stat_1", "stat_2"), h$column)], c("**Median**", "**Q1, Q3**"))
  # no footnote and no missing rows, marker's missing values notwithstanding
  expect_equal(nrow(x$table_styling$footnote_header), 0L)
  expect_false(any(b$row_type == "missing"))
  expect_snapshot(snap_body(x))
  expect_snapshot(snap_lt(x))
})

test_that("categorical statistics go wide with per-level rows", {
  x <- tbl_wide_summary(trial, include = c(response, grade))
  b <- x$table_body
  # response is dichotomous: counts on its label row
  n_resp <- sum(trial$response, na.rm = TRUE)
  p_resp <- n_resp / sum(!is.na(trial$response))
  expect_equal(b$stat_1[b$variable == "response"], style_number(n_resp))
  expect_equal(b$stat_2[b$variable == "response"], style_percent(p_resp, suffix = "%"))
  # grade level rows
  expect_equal(b$stat_1[b$label == "I"], style_number(sum(trial$grade == "I")))
  h <- x$table_styling$header
  expect_equal(h$label[match(c("stat_1", "stat_2"), h$column)], c("**n**", "**%**"))
  # a combined element merges the labels
  y <- tbl_wide_summary(trial, include = grade, statistic = "{n} ({p}%)")
  expect_equal(y$table_styling$header$label[y$table_styling$header$column == "stat_1"], "**n (%)**")
})

test_that("label, digits, value and sort options work", {
  x <- tbl_wide_summary(trial, include = response, value = list(response = 0),
                        digits = list(response = c(0, 1)), label = list(response = "No response"))
  n0 <- sum(trial$response == 0, na.rm = TRUE)
  p0 <- n0 / sum(!is.na(trial$response))
  expect_equal(x$table_body$label[1], "No response")
  expect_equal(x$table_body$stat_1[1], style_number(n0))
  expect_equal(x$table_body$stat_2[1], paste0(style_percent(p0, digits = 1), "%"))
  s <- tbl_wide_summary(trial, include = grade, sort = ~"frequency")
  counts <- sort(table(trial$grade), decreasing = TRUE)
  expect_equal(s$table_body$label[s$table_body$row_type == "level"], names(counts))
})

test_that("tbl_wide_summary() validates its input", {
  expect_snapshot(tbl_wide_summary(trial, include = c(age, grade)), error = TRUE)
  expect_snapshot(tbl_wide_summary(trial, include = age, type = age ~ "continuous2"), error = TRUE)
  expect_snapshot(tbl_wide_summary(trial, include = age, statistic = ~"{median}"), error = TRUE)
  expect_snapshot(tbl_wide_summary(trial, include = age, statistic = character()), error = TRUE)
})

test_that("tbl_wide_summary() needs at least one variable", {
  expect_error(tbl_wide_summary(trial, include = starts_with("zz")), "at least one variable")
})
