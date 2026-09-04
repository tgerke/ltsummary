tbl <- tbl_summary(trial, include = c(age, grade))
note_text <- function(x) as.character(as_lt(x, return_calls = TRUE)$lt_note[[3]])

test_that("modify_abbreviation() records abbreviations and formats the note", {
  x <- modify_abbreviation(tbl, c("IQR = Interquartile Range", "Q1 = First Quartile"))
  ab <- x$table_styling$abbreviation
  expect_equal(ab$abbreviation, c("IQR = Interquartile Range", "Q1 = First Quartile"))
  expect_true(all(is.na(ab$column)))
  expect_equal(note_text(x), "Abbreviations: IQR = Interquartile Range, Q1 = First Quartile")
  y <- modify_abbreviation(tbl, "IQR = Interquartile Range")
  expect_equal(note_text(y), "Abbreviation: IQR = Interquartile Range")
  z <- modify_abbreviation(tbl, c("B = b", "A = a", "B = b"), prefix = c("Abbr.", "Abbrs."), sep1 = " - ", sep2 = "; ")
  expect_equal(note_text(z), "Abbrs. - A = a; B = b")
  expect_equal(names(z$call_list), c("tbl_summary", "modify_abbreviation"))
})

test_that("the prefix is singular or plural, and an empty prefix drops its separator", {
  # gtsummary 2.6.1 gives "Key: A = a", "Keys: A = a; B = b", and with
  # prefix = c("", "") the bare "A = a, B = b" whatever sep1 is
  expect_equal(note_text(modify_abbreviation(tbl, "A = a", prefix = c("Key", "Keys"))), "Key: A = a")
  expect_equal(
    note_text(modify_abbreviation(tbl, c("A = a", "B = b"), prefix = c("Key", "Keys"), sep2 = "; ")),
    "Keys: A = a; B = b"
  )
  expect_equal(note_text(modify_abbreviation(tbl, c("A = a", "B = b"), prefix = c("", ""))), "A = a, B = b")
  expect_equal(
    note_text(modify_abbreviation(tbl, c("A = a", "B = b"), prefix = c("", ""), sep1 = " - ")),
    "A = a, B = b"
  )
})

test_that("the theme supplies the prefix and separators, and an argument wins", {
  theme <- list(
    "modify_abbreviation-arg:prefix" = c("Abbr.", "Abbrs."),
    "modify_abbreviation-arg:sep1" = " - ",
    "modify_abbreviation-arg:sep2" = " | "
  )
  expect_equal(
    with_ltsummary_theme(theme, note_text(modify_abbreviation(tbl, c("A = a", "B = b")))),
    "Abbrs. - A = a | B = b"
  )
  expect_equal(
    with_ltsummary_theme(theme, note_text(modify_abbreviation(tbl, c("A = a", "B = b"), sep2 = "; "))),
    "Abbrs. - A = a; B = b"
  )
  expect_equal(with_ltsummary_theme(theme, note_text(modify_abbreviation(tbl, "A = a"))), "Abbr. - A = a")
  expect_equal(note_text(modify_abbreviation(tbl, "A = a")), "Abbreviation: A = a")
})

test_that("the prefix and separators persist across calls and removals", {
  x <- modify_abbreviation(tbl, "A = a", prefix = c("Key", "Keys"), sep2 = "; ")
  x <- modify_abbreviation(x, "B = b")
  expect_equal(note_text(x), "Keys: A = a; B = b")
  y <- modify_abbreviation(x, "C = c", prefix = c("Note", "Notes"))
  expect_equal(note_text(y), "Notes: A = a; B = b; C = c")
  expect_equal(note_text(remove_abbreviation(y, "A = a")), "Notes: B = b; C = c")
})

test_that("only the default prefix is translated", {
  fr <- theme_ltsummary_language("fr", set_theme = FALSE)
  expect_equal(
    with_ltsummary_theme(fr, note_text(modify_abbreviation(tbl, c("A = a", "B = b")))),
    "Abréviations: A = a, B = b"
  )
  expect_equal(with_ltsummary_theme(fr, note_text(modify_abbreviation(tbl, "A = a"))), "Abréviation: A = a")
  expect_equal(
    with_ltsummary_theme(fr, note_text(modify_abbreviation(tbl, "A = a", prefix = c("Key", "Keys")))),
    "Key: A = a"
  )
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
  expect_snapshot(modify_abbreviation(tbl, "A = a", prefix = "Key"), error = TRUE)
})
