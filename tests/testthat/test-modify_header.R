tbl <- tbl_summary(trial, by = trt, include = c(age, grade))

test_that("modify_header() sets labels, unhides columns, and substitutes stats", {
  x <- modify_header(tbl, label = "**Variable**", all_stat_cols() ~ "**{level}**, N = {n} ({style_percent(p)}%)")
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "label"], "**Variable**")
  expect_equal(h$label[h$column == "stat_1"], "**Drug A**, N = 95 (48%)")
  expect_equal(h$label[h$column == "stat_2"], "**Drug B**, N = 105 (53%)")
  y <- modify_header(tbl, variable = "**Var**", text_interpret = "html")
  expect_false(y$table_styling$header$hide[y$table_styling$header$column == "variable"])
  expect_equal(y$table_styling$header$interpret_label[y$table_styling$header$column == "variable"], "html")
  expect_equal(names(y$call_list), c("tbl_summary", "modify_header"))
  z <- modify_header(tbl, list(stat_1 = "A", stat_2 ~ "B {N}"))
  expect_equal(z$table_styling$header$label[z$table_styling$header$column %in% c("stat_1", "stat_2")], c("A", "B 200"))
})

test_that("modify_header() validates its input", {
  expect_snapshot(modify_header(tbl, label = 1), error = TRUE)
  # gtsummary 2.5.1 also ignores a header for a column that does not exist:
  # modify_header(tbl, nope = "x") returns the table unchanged, silently
  expect_identical(modify_header(tbl, nope = "x")$table_styling, tbl$table_styling)
  expect_snapshot(modify_header(tbl, label = "{nope}"), error = TRUE)
  expect_snapshot(modify_header(tbl, label = "x", text_interpret = "latex"), error = TRUE)
  expect_snapshot(modify_header(mtcars, label = "x"), error = TRUE)
})

test_that("modify_spanning_header() and remove_spanning_header() record spanners", {
  x <- modify_spanning_header(tbl, all_stat_cols() ~ "**Treatment**")
  sh <- x$table_styling$spanning_header
  expect_equal(sh$column, c("stat_1", "stat_2"))
  expect_equal(sh$spanning_header, rep("**Treatment**", 2))
  expect_equal(sh$level, c(1L, 1L))
  expect_false(any(sh$remove))
  f <- finalize_styling(x)
  expect_equal(nrow(f$spanning_header), 2L)
  y <- remove_spanning_header(x, columns = stat_2)
  f <- finalize_styling(y)
  expect_equal(f$spanning_header$column, "stat_1")
  z <- modify_spanning_header(x, stat_1 ~ NA)
  expect_equal(finalize_styling(z)$spanning_header$column, "stat_2")
  html <- modify_spanning_header(tbl, all_stat_cols() ~ "<u>Arms</u>", text_interpret = "html")
  expect_equal(unique(finalize_styling(html)$spanning_header$text_interpret), "html")
  expect_equal(as.character(as_lt(html, return_calls = TRUE)$lt_spanner$label), "<u>Arms</u>")
  expect_message(
    lvl2 <- modify_spanning_header(x, all_stat_cols() ~ "Top", level = 2L),
    "single row of spanning headers"
  )
  expect_equal(finalize_styling(lvl2)$spanning_header$level, c(1L, 1L, 2L, 2L))
  # lt 0.3 renders one spanner row: only level 1 reaches lt
  spanners <- as_lt(lvl2, return_calls = TRUE)
  spanners <- spanners[grepl("^lt_spanner", names(spanners))]
  expect_length(spanners, 1L)
  expect_equal(as.character(spanners[[1]]$label), "<strong>Treatment</strong>")
  expect_snapshot(modify_spanning_header(tbl, stat_1 ~ "x", level = 0), error = TRUE)
  expect_snapshot(remove_spanning_header(tbl, level = 1.5), error = TRUE)
})

test_that("show_header_names() lists columns and their stats", {
  expect_snapshot(show_header_names(tbl))
  expect_snapshot(show_header_names(tbl, show_hidden = TRUE))
  out <- capture.output(res <- withVisible(show_header_names(tbl)))
  expect_false(res$visible)
  expect_match(out[1], "^ Column Name Header")
  # a line break is listed the way it is typed, so a header can be copied back
  expect_match(out[3], "\"**Drug A**  \\nN = 95\"", fixed = TRUE)
})
