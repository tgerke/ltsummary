tbl <- tbl_summary(trial, by = trt, include = c(age, grade))

test_that("modify_caption() sets the title and substitutes {N}", {
  x <- modify_caption(tbl, "**Table 1. Characteristics (N = {N})**")
  expect_equal(as.character(x$table_styling$caption), "**Table 1. Characteristics (N = 200)**")
  expect_equal(attr(x$table_styling$caption, "text_interpret"), "md")
  header <- as_lt(x, return_calls = TRUE)$lt_header
  expect_equal(as.character(header$title), "<strong>Table 1. Characteristics (N = 200)</strong>")
  y <- modify_caption(tbl, "<b>raw</b>", text_interpret = "html")
  expect_equal(as.character(as_lt(y, return_calls = TRUE)$lt_header$title), "<b>raw</b>")
  z <- modify_caption(tbl, "**plain**", text_interpret = "none")
  expect_equal(as_lt(z, return_calls = TRUE)$lt_header$title, "**plain**")
  expect_snapshot(modify_caption(tbl, c("a", "b")), error = TRUE)
})

test_that("source notes can be added and removed", {
  x <- modify_source_note(tbl, "Data are simulated.") |>
    modify_source_note("Second note", text_interpret = "html")
  sn <- x$table_styling$source_note
  expect_equal(sn$id, 1:2)
  expect_equal(sn$text_interpret, c("md", "html"))
  notes <- as_lt(x, return_calls = TRUE)
  expect_equal(as.character(notes$lt_note[[3]]), "Data are simulated.")
  expect_equal(as.character(notes$lt_note_2[[3]]), "Second note")
  y <- remove_source_note(x, 1)
  expect_equal(finalize_styling(y)$source_note$source_note, "Second note")
  expect_equal(nrow(finalize_styling(remove_source_note(x))$source_note), 0L)
  expect_snapshot(remove_source_note(x, 5), error = TRUE)
  expect_snapshot(modify_source_note(tbl, NA), error = TRUE)
})
