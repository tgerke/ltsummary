tbl <- tbl_summary(trial, include = c(age, grade))

test_that("modify_abbreviation() records abbreviations and formats the note", {
  x <- modify_abbreviation(tbl, c("IQR = Interquartile Range", "Q1 = First Quartile"))
  ab <- x$table_styling$abbreviation
  expect_equal(ab$abbreviation, c("IQR = Interquartile Range", "Q1 = First Quartile"))
  expect_true(all(is.na(ab$column)))
  notes <- as_lt(x, return_calls = TRUE)$lt_note
  expect_equal(as.character(notes[[3]]), "Abbreviations: IQR = Interquartile Range, Q1 = First Quartile")
  y <- modify_abbreviation(tbl, "IQR = Interquartile Range")
  expect_equal(as.character(as_lt(y, return_calls = TRUE)$lt_note[[3]]), "Abbreviation: IQR = Interquartile Range")
  z <- modify_abbreviation(tbl, c("B = b", "A = a", "B = b"), prefix = "Abbr.", sep1 = " - ", sep2 = "; ")
  expect_equal(as.character(as_lt(z, return_calls = TRUE)$lt_note[[3]]), "Abbr. - A = a; B = b")
  expect_equal(names(z$call_list), c("tbl_summary", "modify_abbreviation"))
})

test_that("abbreviations tied to hidden columns are not shown", {
  x <- tbl_summary(trial, by = trt, include = age) |> add_p()
  expect_equal(nrow(finalize_styling(x)$abbreviation), 0L)
  y <- modify_column_unhide(x, conf.low)
  expect_equal(finalize_styling(y)$abbreviation$abbreviation, "CI = Confidence Interval")
})

test_that("remove_abbreviation() removes some or all abbreviations", {
  x <- modify_abbreviation(tbl, c("A = a", "B = b"))
  expect_equal(remove_abbreviation(x, "A = a")$table_styling$abbreviation$abbreviation, "B = b")
  expect_equal(nrow(remove_abbreviation(x)$table_styling$abbreviation), 0L)
  expect_snapshot(remove_abbreviation(x, "C = c"), error = TRUE)
  expect_snapshot(remove_abbreviation(tbl, "A = a"), error = TRUE)
  expect_snapshot(modify_abbreviation(tbl, 1), error = TRUE)
  expect_snapshot(modify_abbreviation(tbl, "A = a", sep2 = c(",", ";")), error = TRUE)
})
