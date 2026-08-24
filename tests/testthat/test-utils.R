test_that("%||% returns the fallback only for NULL", {
  expect_equal(NULL %||% 1, 1)
  expect_equal(2 %||% 1, 2)
  expect_equal(NA %||% 1, NA)
})

test_that("round5() rounds half away from zero", {
  expect_equal(round5(c(0.5, 1.5, 2.5, -0.5, -2.5)), c(1, 2, 3, -1, -3))
  expect_equal(round5(0.15, 1), 0.2)
  expect_equal(round5(c(0.125, 0.135), 2), c(0.13, 0.14))
  expect_equal(round5(c(NA, Inf, -Inf)), c(NA, Inf, -Inf))
  expect_equal(round5(numeric()), numeric())
})

test_that("abort() and inform() produce plain conditions without a call", {
  expect_snapshot(abort("Something ", "went wrong."), error = TRUE)
  expect_message(inform("note ", 1), "^note 1\n$")
})

test_that("bind_rows_lite() unions columns in first-seen order", {
  a <- data.frame(x = 1:2, y = c("a", "b"), stringsAsFactors = FALSE)
  b <- data.frame(y = "c", z = 9, stringsAsFactors = FALSE)
  out <- bind_rows_lite(list(a, b))
  expect_equal(names(out), c("x", "y", "z"))
  expect_equal(out$x, c(1L, 2L, NA))
  expect_equal(out$z, c(NA, NA, 9))
  # list columns are padded with empty lists, not NA
  lc <- data.frame(x = 1)
  lc$rows <- I(list(quote(a == 1)))
  out2 <- bind_rows_lite(list(data.frame(x = 2), lc))
  expect_equal(out2$rows, I(list(NULL, quote(a == 1))))
  expect_null(bind_rows_lite(list(NULL, NULL)))
})

test_that("quote_and() joins quoted names like cli", {
  expect_equal(quote_and("a"), "\"a\"")
  expect_equal(quote_and(c("a", "b")), "\"a\" and \"b\"")
  expect_equal(quote_and(c("a", "b", "c")), "\"a\", \"b\", and \"c\"")
})
