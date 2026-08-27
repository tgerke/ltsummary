tbl <- tbl_summary(trial, include = c(age, marker, grade), missing = "no")

test_that("add_variable_group_header() inserts the header row above the group", {
  x <- add_variable_group_header(tbl, header = "the header", variables = c(age, marker))
  b <- x$table_body
  expect_equal(b$row_type[1], "variable_group")
  expect_equal(b$label[1], "the header")
  expect_true(all(is.na(b[1, setdiff(names(b), c("row_type", "label"))])))
  expect_equal(b$variable[-1], tbl$table_body$variable)
  expect_equal(names(x$call_list), c("tbl_summary", "add_variable_group_header"))
  expect_snapshot(snap_body(x))
})

test_that("the group is indented as a whole, last entry wins", {
  x <- add_variable_group_header(tbl, header = "H", variables = c(age, marker))
  ind <- finalize_styling(x)$indent
  # header row 1, age 2, marker 3, grade label 4, grade levels 5:7;
  # the group's label rows (2, 3) join the grade level rows at 4 spaces
  expect_equal(sort(unique(unlist(ind$row_numbers[ind$n_spaces == 4]))), c(2L, 3L, 5L, 6L, 7L))

  # indent = 0 un-indents the grouped grade levels too
  y <- add_variable_group_header(tbl, header = "H", variables = grade, indent = 0L)
  ind0 <- finalize_styling(y)$indent
  grade_rows <- which(y$table_body$variable %in% "grade")
  expect_false(any(unlist(ind0$row_numbers[ind0$n_spaces > 0]) %in% grade_rows))
})

test_that("the header lands above the first selected variable, once", {
  x <- add_variable_group_header(tbl, header = "H", variables = c(age, grade))
  expect_equal(which(x$table_body$row_type == "variable_group"), 1L)
})

test_that("a mid-table group and stacked headers compose", {
  x <- tbl_summary(trial, include = c(age, marker, stage, grade), missing = "no") |>
    add_variable_group_header("Measures", variables = c(age, marker)) |>
    add_variable_group_header("Tumor Facts", variables = c(stage, grade))
  expect_equal(
    x$table_body$label[x$table_body$row_type == "variable_group"],
    c("Measures", "Tumor Facts")
  )
  i <- which(x$table_body$label == "Tumor Facts")
  expect_equal(x$table_body$variable[i + 1L], "stage")
  expect_snapshot(snap_lt(x))
})

test_that("bold_labels() bolds the group members but not the inserted header", {
  x <- add_variable_group_header(tbl, header = "H", variables = c(age, marker)) |> bold_labels()
  f <- finalize_styling(x)
  expect_equal(f$text_format$row_numbers[[1]], which(x$table_body$row_type == "label"))
})

test_that("an empty selection returns the table unchanged", {
  expect_identical(add_variable_group_header(tbl, "H", variables = starts_with("zzz")), tbl)
})

test_that("add_variable_group_header() validates its input", {
  expect_snapshot(add_variable_group_header(tbl, header = 1, variables = age), error = TRUE)
  expect_snapshot(add_variable_group_header(tbl, header = "H"), error = TRUE)
  expect_snapshot(
    add_variable_group_header(modify_column_hide(tbl, label), header = "H", variables = age),
    error = TRUE
  )
})
