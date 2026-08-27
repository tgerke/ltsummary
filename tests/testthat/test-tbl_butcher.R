tbl <- tbl_summary(trial, by = trt, include = c(age, grade))

test_that("tbl_butcher() keeps only what printing needs", {
  x <- tbl_butcher(tbl)
  expect_equal(names(x), c("table_body", "table_styling"))
  expect_equal(class(x), class(tbl))
  expect_identical(as.data.frame(x), as.data.frame(tbl))
  expect_lt(as.numeric(object.size(x)), as.numeric(object.size(tbl)))
})

test_that("tbl_butcher() retains requested elements in their original position", {
  x <- tbl_butcher(tbl, include = "inputs")
  expect_equal(names(x), c("table_body", "table_styling", "inputs"))
  expect_identical(x$inputs, tbl$inputs)
})

test_that("a butchered table still supports cell-addressed inline_text()", {
  x <- tbl_butcher(tbl)
  expect_identical(
    inline_text(x, variable = age, column = "stat_1"),
    inline_text(tbl, variable = age, column = "stat_1")
  )
})

test_that("functions that need the removed elements degrade cleanly", {
  x <- tbl_butcher(tbl)
  expect_error(add_p(x), "Cannot run `add_p()`", fixed = TRUE)
  expect_message(y <- add_overall(x), "Returning table unaltered")
  expect_identical(y, x)
})

test_that("tbl_butcher() validates its input", {
  expect_snapshot(tbl_butcher(tbl, include = "nope"), error = TRUE)
  expect_snapshot(tbl_butcher(trial), error = TRUE)
})
