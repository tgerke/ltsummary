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
