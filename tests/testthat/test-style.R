# Expected values are hand-derived in decimal arithmetic from each function's
# documented rounding rule (decisions/0016); the boundary cases cite the rule
# they exercise. Formatting parity with gtsummary 2.5.1 is verified live in
# test-parity-gtsummary.R.

test_that("style_number() rounds half away from zero and inserts big marks", {
  # half away from zero: 0.5 -> 1, 2.5 -> 3, -0.5 -> -1 (round() would give 0, 2, 0);
  # the big mark starts at |x| >= 1,000, so 999.5 -> "1,000"
  expect_equal(
    style_number(c(0.5, 1.5, 2.5, -0.5, -1234.567, 1234.5678, 999.5, 1e6, 0.005, NA)),
    c("1", "2", "3", "-1", "-1,235", "1,235", "1,000", "1,000,000", "0", NA)
  )
  # 0.05 -> "0.1" by half away from zero (round() gives 0 by half to even);
  # 0.15 sits below 0.15 in binary, and round5()'s epsilon guard keeps "0.2"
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
  expect_equal(style_number(c(-0.001, 0)), c("0", "0")) # never "-0"
  expect_equal(style_number(c(Inf, -Inf, NaN)), c("Inf", "-Inf", NA))
})

test_that("style_number() keeps names and dimensions", {
  expect_equal(style_number(c(a = 1.5, b = 2.5)), c(a = "2", b = "3"))
  m <- style_number(matrix(c(1.5, 2.5, 1234, 4), nrow = 2))
  expect_equal(dim(m), c(2L, 2L))
  expect_equal(m[1, 2], "1,234")
})

test_that("style_number() honours decimal and big marks", {
  # a comma decimal mark switches the default big mark to a thin space (U+2009)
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

test_that("style_percent() gives values below 10% one extra decimal place", {
  # rule: with y = 100 * x, y >= 10 gets `digits` (0) places, 0.1 <= y < 10 gets
  # one more, 0 < y < 0.1 becomes "<0.1", and exact zero is "0"
  x <- c(0, 0.0001, 0.0005, 0.001, 0.004, 0.0095, 0.0149, 0.099, 0.0999, 0.1, 0.105, 0.995, 1, NA)
  # boundaries: y = 0.95 -> "1.0" (half away from zero), y = 9.99 stays in the
  # 1-place branch -> "10.0" while y = 10 crosses it -> "10", y = 10.5 -> "11"
  expect_equal(
    style_percent(x),
    c("0", "<0.1", "<0.1", "0.1", "0.4", "1.0", "1.5", "9.9", "10.0", "10", "11", "100", "100", NA)
  )
  # digits = 1: the small-value cutoff moves to y >= 0.01, so y = 0.01 shows as "0.01"
  expect_equal(style_percent(c(0.0001, 0.1, 0.125), digits = 1), c("0.01", "10.0", "12.5"))
  expect_equal(style_percent(c(0, 0.5, NA), suffix = "%", na = "-"), c("0%", "50%", "-"))
  expect_equal(style_percent(c(a = 0.5)), c(a = "50"))
})

test_that("style_pvalue() shrinks the decimal places as the p-value grows", {
  # rule (digits = 1): > 0.9 -> ">0.9"; 1 place when the value rounds to >= 0.2
  # at 1 place; 2 places when it rounds to >= 0.1 at 2 places; 3 places down to
  # 0.001; "<0.001" below
  x <- c(1e-4, 0.0009, 0.0011, 0.0099, 0.049, 0.051, 0.099, 0.123, 0.1499, 0.15, 0.2, 0.85, 0.94, 0.95)
  # boundaries: 0.099 rounds to 0.10 at 2 places -> "0.10"; 0.15 rounds to 0.2
  # at 1 place (half away from zero) -> "0.2"; 0.85 rounds up to "0.9" but only
  # values above 0.9 hit the ceiling
  expect_equal(
    style_pvalue(x),
    c("<0.001", "<0.001", "0.001", "0.010", "0.049", "0.051", "0.10", "0.12", "0.15", "0.2", "0.2", "0.9", ">0.9", ">0.9")
  )
  # digits = 2 and 3 move the ceiling to 0.99 and 0.999; the 1-place branch
  # (and for digits = 3 the 2-place branch) drops out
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

test_that("style_sigfig() rounds to significant figures without scientific notation", {
  # rule (digits = 2): 2 places when the value rounds below ~1 (round5(|x|, 3)
  # < 0.995), 1 place when it rounds below ~10 (round5(|x|, 2) < 9.95),
  # otherwise whole numbers, so large values keep all their integer digits
  x <- c(0.00012345, 0.0049, 0.12345, 0.9949, 0.995, 1.2345, 9.95, 9.995, 12.345, 99.5, 123.456, 1234.5)
  # boundaries: 0.9949 rounds to 0.995 at 3 places, so it moves to the 1-place
  # branch -> "1.0"; 9.95 is not below 9.95, so it moves to whole numbers -> "10"
  expect_equal(
    style_sigfig(x),
    c("0.00", "0.00", "0.12", "1.0", "1.0", "1.2", "10", "10", "12", "100", "123", "1,235")
  )
  # digits = 3: 1.005 sits below 1.005 in binary; round5()'s epsilon guard
  # keeps "1.01"
  expect_equal(style_sigfig(c(0.9949, 1.005, 12.345), digits = 3), c("0.995", "1.01", "12.3"))
  expect_equal(style_sigfig(c(-0.12345, NA), na = "-"), c("-0.12", "-"))
  expect_equal(style_sigfig(0.12345, scale = 100), "12")
  expect_snapshot(style_sigfig(1, digits = 0), error = TRUE)
})

test_that("style_ratio() rounds similarly on each side of 1", {
  # rule: `digits` significant figures when |x| rounds below 1 at `digits`
  # places, `digits + 1` for everything else
  x <- c(0.1234, 0.9949, 0.995, 1.005, 9.95, 10.5, 99.5, 123.4, 123.456)
  # boundaries: 0.9949 rounds to 0.99, stays small -> 2 significant figures
  # -> "1.0"; 0.995 rounds to 1.00, crosses -> 3 significant figures -> "1.00"
  expect_equal(
    style_ratio(x),
    c("0.12", "1.0", "1.00", "1.01", "9.95", "10.5", "99.5", "123", "123")
  )
  expect_equal(style_ratio(c(-0.5, -2.345, NA)), c("-0.50", "-2.35", NA))
  # digits = 3: 0.9949 rounds to 0.995 at 3 places, stays small -> "0.995";
  # 1.005 crosses to 4 significant figures -> "1.005"; 12.345 -> "12.35"
  expect_equal(
    style_ratio(c(0.1234, 0.9949, 1.005, 12.345, 1234.5, NA), digits = 3, prefix = "[", suffix = "]", na = "n/a"),
    c("[0.123]", "[0.995]", "[1.005]", "[12.35]", "[1,235]", "n/a")
  )
  expect_equal(style_ratio(c(0.5, 1234.5), big.mark = " ", decimal.mark = ","), c("0,50", "1 235"))
  expect_equal(style_ratio(c(0.5, 1234.5), digits = 1), c("0.5", "1,235"))
})

test_that("the marks fall back to OutDec when no option is set", {
  withr::local_options(OutDec = ",", ltsummary.decimal.mark = NULL, ltsummary.big.mark = NULL)
  # a comma decimal mark switches the default big mark to a thin space (U+2009)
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
  expect_equal(label_style_ratio(digits = 3, prefix = "<", suffix = ">", na = "-")(c(0.1234, 1.005, NA)), c("<0.123>", "<1.005>", "-"))
  # scale is applied before the significant-figure rule: 123.456 * 10 has four
  # integer digits -> whole number, 0.0049 * 10 rounds below 1 -> 3 places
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
