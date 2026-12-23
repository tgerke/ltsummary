tbl <- tbl_summary(trial, by = trt, include = c(age, grade))

test_that("modify_footnote_header() replaces or appends header footnotes", {
  x <- modify_footnote_header(tbl, "Stats: {level} (n = {n})", columns = all_stat_cols())
  fh <- finalize_styling(x)$footnote_header
  expect_equal(fh$column, c("stat_1", "stat_2"))
  expect_equal(fh$footnote, c("Stats: Drug A (n = 95)", "Stats: Drug B (n = 105)"))
  y <- modify_footnote_header(tbl, "Also", columns = stat_1, replace = FALSE, text_interpret = "html")
  fh <- finalize_styling(y)$footnote_header
  expect_equal(fh$footnote[fh$column == "stat_1"], c("Median (Q1, Q3); n (%)", "Also"))
  expect_equal(fh$text_interpret[fh$column == "stat_1"], c("md", "html"))
  expect_equal(names(y$call_list), c("tbl_summary", "modify_footnote_header"))
  z <- remove_footnote_header(tbl, columns = stat_2)
  expect_equal(finalize_styling(z)$footnote_header$column, "stat_1")
  expect_equal(nrow(finalize_styling(remove_footnote_header(tbl))$footnote_header), 0L)
})

test_that("modify_footnote_body() attaches footnotes to cells", {
  x <- modify_footnote_body(tbl, "Oldest group", columns = stat_2, rows = variable == "age" & row_type == "label")
  fb <- finalize_styling(x)$footnote_body
  expect_equal(fb$column, "stat_2")
  expect_equal(fb$row_numbers, 1L)
  expect_equal(fb$footnote, "Oldest group")
  y <- modify_footnote_body(x, "Second", columns = stat_2, rows = variable == "age" & row_type == "label", replace = FALSE)
  expect_equal(finalize_styling(y)$footnote_body$footnote, c("Oldest group", "Second"))
  z <- modify_footnote_body(x, "Replacement", columns = stat_2, rows = variable == "age" & row_type == "label")
  expect_equal(finalize_styling(z)$footnote_body$footnote, "Replacement")
  w <- remove_footnote_body(z, columns = stat_2, rows = variable == "age")
  expect_equal(nrow(finalize_styling(w)$footnote_body), 0L)
  none <- modify_footnote_body(tbl, "Nowhere", columns = stat_2, rows = variable == "nope")
  expect_equal(nrow(finalize_styling(none)$footnote_body), 0L)
  calls <- as_lt(x, return_calls = TRUE)
  expect_true(any(grepl("^lt_footnote", names(calls))))
  html <- modify_footnote_body(tbl, "<b>raw</b>", columns = stat_2, rows = row_type == "label", text_interpret = "html")
  expect_equal(finalize_styling(html)$footnote_body$text_interpret, c("html", "html"))
  body_note <- as_lt(html, return_calls = TRUE)$lt_footnote_2
  expect_equal(as.character(body_note[[3]]), "<b>raw</b>")
  expect_equal(body_note$rows, c(1L, 3L))
})

test_that("spanning header footnotes follow the spanner", {
  x <- modify_spanning_header(tbl, all_stat_cols() ~ "**Treatment**") |>
    modify_footnote_spanning_header("Randomized 1:1", columns = stat_1)
  fs <- finalize_styling(x)$footnote_spanning_header
  expect_equal(fs$footnote, "Randomized 1:1")
  expect_equal(fs$level, 1L)
  appended <- modify_footnote_spanning_header(x, "<i>html</i>", columns = stat_1, replace = FALSE, text_interpret = "html")
  fs <- finalize_styling(appended)$footnote_spanning_header
  expect_equal(fs$footnote, c("Randomized 1:1", "<i>html</i>"))
  expect_equal(fs$text_interpret, c("md", "html"))
  replaced <- modify_footnote_spanning_header(x, "Only", columns = stat_1)
  expect_equal(finalize_styling(replaced)$footnote_spanning_header$footnote, "Only")
  # removing at another level leaves the level-1 footnote in place
  expect_equal(nrow(finalize_styling(remove_footnote_spanning_header(x, level = 2))$footnote_spanning_header), 1L)
  expect_equal(nrow(finalize_styling(remove_footnote_spanning_header(x, level = 1))$footnote_spanning_header), 0L)
  calls <- as_lt(x, return_calls = TRUE)
  spanner_fn <- calls[vapply(calls, function(cl) identical(cl[[4]], "spanner"), logical(1))]
  expect_length(spanner_fn, 1L)
  expect_equal(as.character(spanner_fn[[1]]$columns), "<strong>Treatment</strong>")
  # of several columns the first under a spanning header is used
  column <- function(x, ...) {
    x <- modify_footnote_spanning_header(x, "First", columns = all_stat_cols(), ...)
    x$table_styling$footnote_spanning_header$column
  }
  overall <- add_overall(tbl)
  expect_equal(column(overall), "stat_0")
  arm <- modify_spanning_header(overall, c(stat_1, stat_2) ~ "**Arm**")
  expect_equal(column(arm), "stat_1")
  expect_equal(column(arm, level = 2), "stat_0")
  expect_equal(column(modify_column_hide(arm, stat_1)), "stat_2")
  expect_equal(column(remove_spanning_header(arm, columns = stat_1)), "stat_2")
  expect_equal(column(modify_spanning_header(arm, stat_0 ~ "**All**")), "stat_0")
  y <- remove_footnote_spanning_header(x, columns = stat_1)
  expect_equal(nrow(finalize_styling(y)$footnote_spanning_header), 0L)
  z <- modify_footnote_spanning_header(tbl, "Orphan", columns = stat_1)
  expect_false(any(grepl("spanner", vapply(as_lt(z, return_calls = TRUE), deparse1, character(1)))))
})

test_that("footnote functions validate their input", {
  expect_snapshot(modify_footnote_header(tbl, 1, columns = stat_1), error = TRUE)
  expect_snapshot(modify_footnote_header(tbl, "x", columns = nope), error = TRUE)
  expect_snapshot(modify_footnote_body(tbl, "x", columns = stat_1), error = TRUE)
  expect_snapshot(modify_footnote_spanning_header(tbl, "x", columns = stat_1, level = 0), error = TRUE)
  expect_snapshot(modify_footnote_header(tbl, "{nope}", columns = stat_1), error = TRUE)
  expect_snapshot(modify_footnote_header(mtcars, "x", columns = mpg), error = TRUE)
})
