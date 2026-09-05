body <- data.frame(
  variable = c("age", "grade", "grade"),
  row_type = c("label", "label", "level"),
  label = c("Age", "Grade", "I"),
  estimate = c(1.2345, NA, 0.5),
  p.value = c(0.03, NA, 0.4),
  stringsAsFactors = FALSE
)
attr(body$estimate, "label") <- "Estimate"

test_that("as_ltsummary() builds the object with default styling", {
  x <- as_ltsummary(body, inputs = list(a = 1))
  expect_s3_class(x, "ltsummary")
  expect_named(x, c("table_body", "table_styling", "inputs"))
  expect_equal(x$table_styling$header$column, names(body))
  expect_false(any(x$table_styling$header$hide))
  expect_equal(x$table_styling$header$label, c("variable", "row_type", "label", "Estimate", "p.value"))
  expect_equal(x$table_styling$header$align, c("center", "center", "left", "center", "center"))
  expect_equal(dim(x), c(3L, 5L))
  expect_equal(nrow(head(x, 2)), 2L)
  expect_equal(tail(x, 1)$table_body$label, "I")
  expect_snapshot(as_ltsummary(1), error = TRUE)
})

test_that("new_ltsummary() hides everything but the label column", {
  x <- new_ltsummary(body, class = "tbl_test")
  expect_s3_class(x, c("tbl_test", "ltsummary"), exact = TRUE)
  expect_equal(cols_to_show(x), "label")
  expect_equal(first_unhidden_column(x), "label")
})

test_that("first_unhidden_column() skips the group column of a stacked table", {
  x <- as_ltsummary(data.frame(groupname_col = "A", label = "Age", stat_0 = "1"))
  expect_equal(first_unhidden_column(x), "label")
})

test_that("update_table_styling() follows table_body changes", {
  x <- new_ltsummary(body)
  x <- .modify_table_styling(x, "estimate", hide = FALSE, footnote = "note")
  x <- modify_table_body(x, function(b) {
    b$estimate <- NULL
    b$new <- 1
    b
  })
  expect_equal(x$table_styling$header$column, c("variable", "row_type", "label", "p.value", "new"))
  expect_true(x$table_styling$header$hide[x$table_styling$header$column == "new"])
  expect_equal(nrow(x$table_styling$footnote_header), 0L)
  expect_snapshot(modify_table_body(x, function(b) 1), error = TRUE)
})

test_that("modify_table_styling() records every kind of instruction", {
  x <- new_ltsummary(body) |>
    modify_table_styling(
      columns = c(estimate, p.value), hide = FALSE, label = c("**Est**", "**p**"),
      align = "right", spanning_header = "**Model**", footnote = "Header note",
      footnote_abbrev = "CI = Confidence Interval", text_interpret = "html"
    ) |>
    modify_table_styling(
      columns = estimate, rows = row_type == "label", footnote = "Body note",
      missing_symbol = "-", fmt_fun = label_style_sigfig(), text_format = "bold",
      indent = 4L
    ) |>
    modify_table_styling(columns = estimate, cols_merge_pattern = "{estimate} ({p.value})")
  h <- x$table_styling$header
  expect_equal(h$label[h$column %in% c("estimate", "p.value")], c("**Est**", "**p**"))
  expect_equal(h$interpret_label[h$column == "estimate"], "html")
  expect_equal(h$align[h$column == "estimate"], "right")
  expect_true(h$hide[h$column == "p.value"])
  expect_equal(x$table_styling$spanning_header$spanning_header, rep("**Model**", 2))
  expect_equal(x$table_styling$footnote_header$footnote, rep("Header note", 2))
  expect_equal(x$table_styling$footnote_body$footnote, "Body note")
  expect_s3_class(x$table_styling$footnote_body$rows[[1]], "formula")
  expect_equal(x$table_styling$abbreviation$abbreviation, rep("CI = Confidence Interval", 2))
  expect_equal(x$table_styling$fmt_missing$symbol, "-")
  expect_type(x$table_styling$fmt_fun$fmt_fun[[1]], "closure")
  expect_equal(x$table_styling$text_format$format_type, "bold")
  expect_equal(x$table_styling$indent$n_spaces, 4L)
  expect_equal(x$table_styling$cols_merge$pattern, "{estimate} ({p.value})")
  expect_snapshot(snap_styling(x, "text_format"))
})

test_that("modify_table_styling() validates its arguments", {
  x <- new_ltsummary(body)
  expect_snapshot(modify_table_styling(x, columns = nope, hide = FALSE), error = TRUE)
  expect_snapshot(modify_table_styling(x, columns = estimate, text_format = "underline"), error = TRUE)
  expect_snapshot(modify_table_styling(x, columns = estimate, align = "middle"), error = TRUE)
  expect_snapshot(modify_table_styling(x, columns = estimate, cols_merge_pattern = "{p.value} ({estimate})"), error = TRUE)
  expect_snapshot(modify_table_styling(x, columns = estimate, cols_merge_pattern = "{estimate} ({nope})"), error = TRUE)
  expect_snapshot(modify_table_styling(x, columns = estimate, text_interpret = "latex"), error = TRUE)
  expect_snapshot(modify_table_styling(mtcars, columns = mpg), error = TRUE)
})

test_that("modify_table_styling(undo_text_format = TRUE) cancels earlier formatting", {
  x <- tbl_summary(trial, include = c(age, grade)) |> bold_labels()
  y <- modify_table_styling(x, columns = label, rows = variable == "grade", text_format = "bold", undo_text_format = TRUE)
  expect_equal(as.data.frame(y, col_labels = FALSE)$label[c(1, 3)], c("__Age__", "Grade"))
  expect_equal(nrow(finalize_styling(y)$text_format), 1L)
})

test_that("finalize_styling() applies last-wins and undo rules", {
  x <- new_ltsummary(body)
  x <- .modify_table_styling(x, "estimate", hide = FALSE)
  x <- .modify_table_styling(x, "label", text_format = "bold")
  x <- .modify_table_styling(x, "label", rows = rows_predicate(quote(row_type == "level")),
                             text_format = "bold", undo_text_format = TRUE)
  x <- .modify_table_styling(x, "label", rows = rows_predicate(quote(row_type == "label")), text_format = "italic")
  x <- .modify_table_styling(x, "estimate", indent = 2L)
  x <- .modify_table_styling(x, "estimate", rows = rows_predicate(quote(row_type == "level")), indent = 0L)
  x <- .modify_table_styling(x, "p.value", text_format = "bold") # hidden column: dropped
  f <- finalize_styling(x)
  expect_equal(f$text_format$column, c("label", "label"))
  expect_equal(f$text_format$format_type, c("bold", "italic"))
  expect_equal(f$text_format$row_numbers[[1]], c(1L, 2L))
  expect_equal(f$text_format$row_numbers[[2]], c(1L, 2L))
  expect_equal(f$indent$row_numbers[[1]], c(1L, 2L))
  expect_equal(f$indent$n_spaces, 2L)
})

test_that("finalize_styling() resolves footnotes, spanners, abbreviations and notes", {
  x <- new_ltsummary(body)
  x <- .modify_table_styling(x, c("estimate", "p.value"), hide = FALSE)
  x <- .modify_table_styling(x, "estimate", footnote = "first")
  x <- .modify_table_styling(x, "estimate", footnote = "second")
  x <- .modify_table_styling(x, "p.value", footnote = "kept")
  x <- .modify_table_styling(x, "p.value", footnote = NA_character_)
  x <- .modify_table_styling(x, "estimate", rows = rows_predicate(quote(row_type == "label")), footnote = "cell")
  x <- .modify_table_styling(x, c("estimate", "p.value"), spanning_header = "Model")
  x <- .modify_table_styling(x, "p.value", spanning_header = NA_character_)
  x <- .modify_table_styling(x, "estimate", footnote_abbrev = "OR = Odds Ratio")
  x <- .modify_table_styling(x, "p.value", footnote_abbrev = "CI = Confidence Interval")
  x <- .modify_table_styling(x, "p.value", footnote_abbrev = "OR = Odds Ratio")
  x <- append_styling(x, "source_note", data.frame(id = 1:2, source_note = c("a", "b"), text_interpret = "md", remove = c(TRUE, FALSE)))
  f <- finalize_styling(x)
  expect_equal(f$footnote_header$column, "estimate")
  expect_equal(f$footnote_header$footnote, "second")
  expect_equal(f$footnote_body$row_numbers, c(1L, 2L))
  expect_equal(f$footnote_body$footnote, c("cell", "cell"))
  expect_equal(f$spanning_header$column, "estimate")
  expect_equal(f$abbreviation$abbreviation, c("CI = Confidence Interval", "OR = Odds Ratio"))
  expect_equal(f$source_note$source_note, "b")
})

test_that("finalize_styling() keeps footnotes appended with replace = FALSE", {
  x <- new_ltsummary(body)
  x <- .modify_table_styling(x, "estimate", hide = FALSE, footnote = "first")
  x <- append_styling(x, "footnote_header", styling_rows(
    "estimate", footnote = "also", text_interpret = "md", replace = FALSE, remove = FALSE
  ))
  f <- finalize_styling(x)
  expect_equal(f$footnote_header$footnote, c("first", "also"))
})

test_that("finalize_styling() checks spanning header levels", {
  x <- new_ltsummary(body)
  x <- .modify_table_styling(x, "estimate", hide = FALSE)
  x <- .modify_table_styling(x, "estimate", spanning_header = "Top", level = 2L)
  expect_snapshot(finalize_styling(x), error = TRUE)
})

test_that(".modify_table_styling() names columns absent from the table", {
  expect_error(.modify_table_styling(tbl_summary(trial, include = age), "nope", label = "x"), "nope")
})
