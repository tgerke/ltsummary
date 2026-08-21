body <- data.frame(
  variable = c("age", "grade", "grade", "grade"),
  row_type = c("label", "label", "level", "level"),
  label = c("Age", "Grade", "I", "II"),
  p.value = c(0.03, 0.2, NA, NA),
  stringsAsFactors = FALSE
)
cap <- function(rows) capture_rows(substitute(rows), parent.frame(), body)

test_that("capture_rows() turns expressions into one-sided formulas", {
  f <- cap(row_type == "label")
  expect_s3_class(f, "formula")
  expect_length(f, 2L)
  expect_equal(resolve_rows(f, body), c(TRUE, TRUE, FALSE, FALSE))
  expect_equal(resolve_rows(cap(.data$row_type == "level"), body), c(FALSE, FALSE, TRUE, TRUE))
  body$flag <- c(TRUE, FALSE, TRUE, FALSE)
  expect_equal(resolve_rows(capture_rows(quote(flag), environment(), body), body), c(TRUE, FALSE, TRUE, FALSE))
})

test_that("capture_rows() carries the calling environment", {
  cutoff <- 0.05
  f <- capture_rows(quote(p.value <= cutoff), environment(), body)
  expect_equal(resolve_rows(f, body), c(TRUE, FALSE, FALSE, FALSE))
})

test_that("capture_rows() evaluates non-predicate values", {
  expect_null(cap(NULL))
  expect_equal(cap(TRUE), TRUE)
  expect_equal(resolve_rows(cap(c(1L, 3L)), body), c(TRUE, FALSE, TRUE, FALSE))
  f <- ~ row_type == "level"
  expect_identical(capture_rows(quote(f), environment(), body), f)
  fn <- function(tb) tb$row_type == "level"
  expect_identical(capture_rows(quote(fn), environment(), body), fn)
})

test_that("resolve_rows() accepts every supported form", {
  expect_equal(resolve_rows(NULL, body), rep(TRUE, 4))
  expect_equal(resolve_rows(TRUE, body), rep(TRUE, 4))
  expect_equal(resolve_rows(c(FALSE, TRUE, TRUE, FALSE), body), c(FALSE, TRUE, TRUE, FALSE))
  expect_equal(resolve_rows(c(2L, 3L), body), c(FALSE, TRUE, TRUE, FALSE))
  expect_equal(resolve_rows(function(tb) tb$row_type == "level", body), c(FALSE, FALSE, TRUE, TRUE))
  expect_equal(resolve_rows(~ p.value <= 0.05, body), c(TRUE, FALSE, FALSE, FALSE))
  expect_equal(resolve_rows(rows_predicate(quote(row_type == "label")), body), c(TRUE, TRUE, FALSE, FALSE))
  t <- 0.1
  expect_equal(resolve_rows(rows_predicate(bquote(p.value <= .(t))), body), c(TRUE, FALSE, FALSE, FALSE))
})

test_that("resolve_rows() rejects invalid selections", {
  expect_snapshot(resolve_rows(~ label, body), error = TRUE)
  expect_snapshot(resolve_rows(c(TRUE, FALSE), body), error = TRUE)
  expect_snapshot(resolve_rows(10L, body), error = TRUE)
  expect_snapshot(resolve_rows(y ~ x, body), error = TRUE)
})
