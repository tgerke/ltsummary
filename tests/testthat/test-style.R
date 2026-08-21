# Reference values in this file were produced by gtsummary 2.5.1.

test_that("style_number() rounds half away from zero and inserts big marks", {
  expect_equal(
    style_number(c(0.5, 1.5, 2.5, -0.5, -1234.567, 1234.5678, 999.5, 1e6, 0.005, NA)),
    c("1", "2", "3", "-1", "-1,235", "1,235", "1,000", "1,000,000", "0", NA)
  )
  expect_equal(
    style_number(c(1234.5678, 0.05, 0.15), digits = 1),
    c("1,234.6", "0.1", "0.2")
  )
  expect_equal(
    style_number(c(0.005, 0.015, 1234567.891), digits = 2),
    c("0.01", "0.02", "1,234,567.89")
  )
})

test_that("style_number() handles scale, prefix, suffix, na, and recycled digits", {
  expect_equal(style_number(0.123, digits = 1, scale = 100, suffix = "%"), "12.3%")
  expect_equal(style_number(c(1234.5, NA), prefix = "$", na = "missing"), c("$1,235", "missing"))
  expect_equal(style_number(c(1.234, 1.234, 1.234), digits = c(0, 1, 2)), c("1", "1.2", "1.23"))
  expect_equal(style_number(numeric()), character())
  expect_equal(style_number(c(-0.001, 0)), c("0", "0"))
  expect_equal(style_number(c(Inf, -Inf, NaN)), c("Inf", "-Inf", NA))
})

test_that("style_number() keeps names and dimensions", {
  expect_equal(style_number(c(a = 1.5, b = 2.5)), c(a = "2", b = "3"))
  m <- style_number(matrix(c(1.5, 2.5, 1234, 4), nrow = 2))
  expect_equal(dim(m), c(2L, 2L))
  expect_equal(m[1, 2], "1,234")
})

test_that("style_number() honours decimal and big marks", {
  expect_equal(style_number(c(1234.5, 0.5), digits = 1, decimal.mark = ","), c("1\u2009234,5", "0,5"))
  expect_equal(style_number(1234.5, digits = 1, big.mark = ".", decimal.mark = ","), "1.234,5")
  expect_equal(style_number(1234567, big.mark = ""), "1234567")
  withr::local_options(ltsummary.big.mark = " ", ltsummary.decimal.mark = ",")
  expect_equal(style_number(1234.5, digits = 1), "1 234,5")
  expect_equal(label_style_number(digits = 1)(1234.5), "1 234,5")
})

test_that("style_number() validates prefix and suffix", {
  expect_snapshot(style_number(1, prefix = 1), error = TRUE)
  expect_snapshot(style_number(1, suffix = c("a", "b")), error = TRUE)
})

test_that("style_percent() matches gtsummary", {
  x <- c(0, 0.0001, 0.0005, 0.001, 0.004, 0.0095, 0.0149, 0.099, 0.0999, 0.1, 0.105, 0.995, 1, NA)
  expect_equal(
    style_percent(x),
    c("0", "<0.1", "<0.1", "0.1", "0.4", "1.0", "1.5", "9.9", "10.0", "10", "11", "100", "100", NA)
  )
  expect_equal(style_percent(c(0.0001, 0.1, 0.125), digits = 1), c("0.01", "10.0", "12.5"))
  expect_equal(style_percent(c(0, 0.5, NA), suffix = "%", na = "-"), c("0%", "50%", "-"))
  expect_equal(style_percent(c(a = 0.5)), c(a = "50"))
})

test_that("style_pvalue() matches gtsummary", {
  x <- c(1e-4, 0.0009, 0.0011, 0.0099, 0.049, 0.051, 0.099, 0.123, 0.1499, 0.15, 0.2, 0.85, 0.94, 0.95)
  expect_equal(
    style_pvalue(x),
    c("<0.001", "<0.001", "0.001", "0.010", "0.049", "0.051", "0.10", "0.12", "0.15", "0.2", "0.2", "0.9", ">0.9", ">0.9")
  )
  expect_equal(style_pvalue(c(0.0099, 0.099, 0.994, 0.999), digits = 2), c("0.010", "0.10", ">0.99", ">0.99"))
  expect_equal(style_pvalue(c(0.0004, 0.9994, 1), digits = 3), c("<0.001", ">0.999", ">0.999"))
  expect_equal(style_pvalue(c(0.0004, 0.03, 0.95), prepend_p = TRUE), c("p<0.001", "p=0.030", "p>0.9"))
})

test_that("style_pvalue() handles missing and out-of-range values", {
  expect_equal(style_pvalue(c(NA, 1.5, -0.2)), c(NA_character_, NA, NA))
  expect_equal(style_pvalue(c(NA, 0.5), na = "-", prepend_p = TRUE), c("-", "p=0.5"))
  expect_equal(style_pvalue(c(0, 1)), c("<0.001", ">0.9"))
  expect_snapshot(style_pvalue(0.5, digits = 4), error = TRUE)
})

test_that("style_sigfig() matches gtsummary", {
  x <- c(0.00012345, 0.0049, 0.12345, 0.9949, 0.995, 1.2345, 9.95, 9.995, 12.345, 99.5, 123.456, 1234.5)
  expect_equal(
    style_sigfig(x),
    c("0.00", "0.00", "0.12", "1.0", "1.0", "1.2", "10", "10", "12", "100", "123", "1,235")
  )
  expect_equal(style_sigfig(c(0.9949, 1.005, 12.345), digits = 3), c("0.995", "1.01", "12.3"))
  expect_equal(style_sigfig(c(-0.12345, NA), na = "-"), c("-0.12", "-"))
  expect_equal(style_sigfig(0.12345, scale = 100), "12")
  expect_snapshot(style_sigfig(1, digits = 0), error = TRUE)
})

test_that("style_ratio() matches gtsummary", {
  x <- c(0.1234, 0.9949, 0.995, 1.005, 9.95, 10.5, 99.5, 123.4, 123.456)
  expect_equal(
    style_ratio(x),
    c("0.12", "1.0", "1.00", "1.01", "9.95", "10.5", "99.5", "123", "123")
  )
  expect_equal(style_ratio(c(-0.5, -2.345, NA)), c("-0.50", "-2.35", NA))
  # reference values from gtsummary 2.5.1
  expect_equal(
    style_ratio(c(0.1234, 0.9949, 1.005, 12.345, 1234.5, NA), digits = 3, prefix = "[", suffix = "]", na = "n/a"),
    c("[0.123]", "[0.995]", "[1.005]", "[12.35]", "[1,235]", "n/a")
  )
  expect_equal(style_ratio(c(0.5, 1234.5), big.mark = " ", decimal.mark = ","), c("0,50", "1 235"))
  expect_equal(style_ratio(c(0.5, 1234.5), digits = 1), c("0.5", "1,235"))
})

test_that("the marks fall back to OutDec when no option is set", {
  withr::local_options(OutDec = ",", ltsummary.decimal.mark = NULL, ltsummary.big.mark = NULL)
  # reference values from gtsummary 2.5.1 under options(OutDec = ","); the
  # big mark is a thin space (U+2009)
  expect_equal(style_number(c(1234.5, 0.5), digits = 1), c("1\u2009234,5", "0,5"))
  expect_equal(style_sigfig(1234.5), "1\u2009235")
  expect_equal(style_ratio(0.123), "0,12")
})

test_that("label_style_*() factories forward their settings", {
  expect_equal(label_style_number(digits = 1)(c(1.25, 10.35)), c("1.3", "10.4"))
  expect_equal(label_style_percent(suffix = "%")(0.5), "50%")
  expect_equal(label_style_pvalue(digits = 2, prepend_p = TRUE)(0.0234), "p=0.023")
  expect_equal(label_style_sigfig(digits = 3)(1.005), "1.01")
  expect_equal(label_style_ratio()(10.5), "10.5")
  expect_equal(label_style_number(scale = 100, suffix = "%")(0.256), "26%")
  # reference values from gtsummary 2.5.1
  expect_equal(label_style_ratio(digits = 3, prefix = "<", suffix = ">", na = "-")(c(0.1234, 1.005, NA)), c("<0.123>", "<1.005>", "-"))
  expect_equal(
    label_style_sigfig(digits = 3, scale = 10, big.mark = " ", decimal.mark = ",", prefix = "~", suffix = "!", na = "-")(c(123.456, 0.0049, NA)),
    c("~1 235!", "~0,049!", "-")
  )
  expect_equal(label_style_number(digits = 2, big.mark = ".", decimal.mark = ",", prefix = "$", na = "-")(c(1234.567, NA)), c("$1.234,57", "-"))
  expect_equal(
    label_style_percent(digits = 1, prefix = "~", big.mark = " ", decimal.mark = ",", na = "-")(c(0.12345, 12.3456, NA)),
    c("~12,3", "~1 234,6", "-")
  )
  expect_equal(label_style_pvalue(digits = 2, big.mark = " ", decimal.mark = ",", na = "-")(c(0.0234, NA)), c("0,023", "-"))
  expect_equal(style_percent(c(0.12345, 0.5), prefix = "~", big.mark = " ", decimal.mark = ","), c("~12", "~50"))
  expect_equal(style_sigfig(c(1234.5678, 0.5), big.mark = " ", decimal.mark = ",", prefix = "(", suffix = ")"), c("(1 235)", "(0,50)"))
  expect_equal(style_pvalue(c(0.0234, 0.5), big.mark = " ", decimal.mark = ","), c("0,023", "0,5"))
})
