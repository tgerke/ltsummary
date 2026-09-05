tbl <- tbl_summary(trial, include = c(age, grade, response), type = response ~ "categorical")

test_that("remove_row_type() removes the requested rows", {
  x <- remove_row_type(tbl, type = "missing")
  expect_false(any(x$table_body$row_type == "missing"))
  y <- remove_row_type(tbl, age, type = "missing")
  expect_equal(sum(y$table_body$row_type == "missing"), 1L)
  z <- remove_row_type(tbl, grade, type = "header")
  expect_false(any(z$table_body$variable == "grade" & z$table_body$row_type == "label"))
  expect_true(any(z$table_body$variable == "response" & z$table_body$row_type == "label"))
  w <- remove_row_type(tbl, response, type = "level", level_value = "0")
  expect_equal(w$table_body$label[w$table_body$variable == "response"], c("Tumor Response", "1", "Unknown"))
  v <- remove_row_type(tbl, c(age, grade), type = "all")
  expect_equal(unique(v$table_body$variable), "response")
  expect_equal(names(v$call_list), c("tbl_summary", "remove_row_type"))
  u <- remove_row_type(tbl, type = "level")
  expect_equal(u$table_body$row_type, c("label", "missing", "label", "label", "missing"))
  expect_snapshot(snap_body(x))
})

test_that("styling survives row removal because selectors are predicates", {
  x <- bold_labels(tbl) |> remove_row_type(type = "missing")
  f <- finalize_styling(x)
  expect_equal(f$text_format$row_numbers[[1]], which(x$table_body$row_type == "label"))
})

test_that("remove_row_type() validates its input", {
  expect_snapshot(remove_row_type(tbl, type = "reference"), error = TRUE)
  expect_snapshot(remove_row_type(tbl, type = "footer"), error = TRUE)
  expect_snapshot(x <- remove_row_type(tbl, type = "missing", level_value = "a"))
  expect_snapshot(remove_row_type(tbl, nope, type = "missing"), error = TRUE)
})

test_that("remove_row_type() uses header_row where the body records it", {
  reg <- tbl_regression(lm(age ~ marker + grade, trial))
  x <- remove_row_type(reg, type = "header")
  expect_false(any(x$table_body$header_row %in% TRUE))
  expect_true(all(c("marker", "grade") %in% x$table_body$variable))
})
