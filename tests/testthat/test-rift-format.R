test_that("rift_digits() drops decimals at and above the thresholds, ratios only by the caller's choice", {
  decrease <- c("2.995" = -1, "9.95" = -2)
  x <- c(0.5, 1.23, 2.994, 2.995, 3.4, 9.94, 9.95, 12, NA)
  expect_equal(rift_digits(x, 2, decrease), c(2, 2, 2, 1, 1, 1, 0, 0, 2))
  expect_equal(rift_digits(x, 2), rep(2, 9))
  expect_equal(rift_digits(x, 2, NULL), rep(2, 9))
  # unsorted thresholds and a floor at zero decimals
  expect_equal(rift_digits(c(1, 5, 20), 1, c("9.95" = -2, "2.995" = -1)), c(1, 0, 0))
  expect_error(check_ratio_digits_decrease(c(a = -1)), "`ratio_digits_decrease`")
  expect_error(check_ratio_digits_decrease(-1), "`ratio_digits_decrease`")
  expect_null(check_ratio_digits_decrease(NULL))
})

test_that("rift_number() formats with the theme's marks and shows missing values as --", {
  expect_equal(rift_number(c(0.5, 1.234, 3.456, 12.34), 2, c("2.995" = -1, "9.95" = -2)), c("0.50", "1.23", "3.5", "12"))
  expect_equal(rift_number(c(NA, Inf, -Inf, NaN), 1), rep("--", 4))
  expect_equal(rift_number(0.123, 0, scale = 100), "12")
  expect_equal(rift_number(1234.5, 1), "1,234.5")
  expect_equal(rift_number(numeric(), 1), character())
  withr::local_options(ltsummary.decimal.mark = ",")
  expect_equal(rift_number(1.5, 1), "1,5")
  expect_match(rift_count(1234), "^1.234$")
})

test_that("cells are assembled around the estimate", {
  expect_equal(rift_ci_cell(0.8, 0.7, 0.9, 2, ", "), "0.80 (0.70, 0.90)")
  expect_equal(rift_ci_cell(0.8, 0.7, 0.9, 0, " to ", scale = 100, suffix = "%"), "80% (70 to 90)")
  expect_equal(rift_ci_cell(3.4, 2.1, 12.3, 2, ", ", decrease = c("2.995" = -1, "9.95" = -2)), "3.4 (2.10, 12)")
  expect_equal(rift_ci_cell(NA, 0.7, 0.9, 2, ", "), "--")
  expect_equal(rift_ci_cell(0.8, NA, Inf, 2, ", "), "0.80 (--, --)")
  expect_equal(rift_reference_cell(1, "(reference)"), "1 (reference)")
  expect_equal(rift_reference_cell(0, ""), "0")
  expect_equal(rift_suppressed_cell(5), "-- (<5)")
})
