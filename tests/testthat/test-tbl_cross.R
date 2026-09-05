# df_small: grp a = x, y, x; grp b = y, y, x -> table(cat, grp): x 2/1, y 1/2;
# flag has one NA in group b.

test_that("tbl_cross() counts cells and margins", {
  x <- tbl_cross(df_small, row = cat, col = grp)
  b <- x$table_body
  expect_s3_class(x, c("tbl_cross", "tbl_summary", "ltsummary"))
  expect_equal(b$variable, c("cat", "cat", "cat", "..total.."))
  expect_equal(b$row_type, c("label", "level", "level", "label"))
  expect_equal(b$label, c("cat", "x", "y", "Total"))
  expect_equal(b$stat_1, c(NA, "2", "1", "3"))
  expect_equal(b$stat_2, c(NA, "1", "2", "3"))
  expect_equal(b$stat_0, c(NA, "3", "3", "6"))
  h <- x$table_styling$header
  expect_equal(h$label[h$column %in% c("label", "stat_1", "stat_2", "stat_0")], c("", "a", "b", "Total"))
  sh <- finalize_styling(x)$spanning_header
  expect_equal(sh$column, c("stat_1", "stat_2"))
  expect_equal(unique(sh$spanning_header), "grp")
  expect_equal(nrow(finalize_styling(x)$footnote_header), 0L)
  expect_equal(names(x$call_list), "tbl_cross")
  expect_equal(x$inputs[c("row", "col", "margin", "margin_text")], list(row = "cat", col = "grp", margin = c("column", "row"), margin_text = "Total"))
  expect_snapshot(snap_body(x))
})

test_that("row and col default to the first two columns, and must be given together", {
  x <- tbl_cross(df_small[c("cat", "grp")])
  expect_equal(x$inputs$row, "cat")
  expect_equal(x$inputs$col, "grp")
  expect_equal(x$table_body$stat_1, c(NA, "2", "1", "3"))
  expect_error(tbl_cross(df_small, row = cat), "both `row` and `col`")
  expect_error(tbl_cross(df_small, col = grp), "both `row` and `col`")
})

test_that("percent and statistic arguments control the cells", {
  cells <- function(...) tbl_cross(df_small, row = cat, col = grp, ...)$table_body$stat_1
  expect_equal(cells(percent = "cell")[2:4], c("2 (33%)", "1 (17%)", "3 (50%)"))
  expect_equal(cells(percent = "row")[2:4], c("2 (67%)", "1 (33%)", "3 (50%)"))
  expect_equal(cells(percent = "column")[2:4], c("2 (67%)", "1 (33%)", "3 (100%)"))
  expect_equal(cells(percent = "cell", digits = c(0, 1))[2], "2 (33.3%)")
  expect_equal(cells(statistic = "{n}/{N}")[2:4], c("2/6", "1/6", "3/6"))
  expect_equal(cells(percent = "row", statistic = "{p}%", digits = 2)[2], "66.67%")
})

test_that("margins can be dropped one at a time", {
  none <- tbl_cross(df_small, row = cat, col = grp, margin = NULL)
  expect_equal(names(none$table_body), c("variable", "var_type", "var_label", "row_type", "label", "stat_1", "stat_2"))
  expect_equal(none$table_body$variable, rep("cat", 3))
  col_only <- tbl_cross(df_small, row = cat, col = grp, margin = "column", margin_text = "All")
  expect_equal(col_only$table_body$variable, rep("cat", 3))
  expect_true("stat_0" %in% names(col_only$table_body))
  expect_equal(col_only$table_styling$header$label[col_only$table_styling$header$column == "stat_0"], "All")
  row_only <- tbl_cross(df_small, row = cat, col = grp, margin = "row", margin_text = "All")
  expect_false("stat_0" %in% names(row_only$table_body))
  expect_equal(row_only$table_body$label[4], "All")
  expect_error(tbl_cross(df_small, row = cat, col = grp, margin = "both"), "`margin`")
})

test_that("missing values become a level, or are dropped", {
  x <- tbl_cross(df_small, row = flag, col = grp)
  expect_equal(x$table_body$label, c("flag", "FALSE", "TRUE", "Unknown", "Total"))
  expect_equal(x$table_body$stat_2, c(NA, "1", "1", "1", "3"))
  always <- tbl_cross(df_small, row = cat, col = grp, missing = "always", missing_text = "Missing")
  expect_equal(always$table_body$label, c("cat", "x", "y", "Missing", "Total"))
  expect_equal(always$table_styling$header$label[always$table_styling$header$column == "stat_3"], "Missing")
  expect_equal(always$table_body$stat_3, c(NA, "0", "0", "0", "0"))
  expect_message(no <- tbl_cross(df_small, row = flag, col = grp, missing = "no"), "1 observations with missing data have been removed")
  expect_equal(no$table_body$label, c("flag", "FALSE", "TRUE", "Total"))
  expect_equal(no$table_body$stat_0, c(NA, "2", "3", "5"))
  expect_equal(no$table_styling$header$label[no$table_styling$header$column == "stat_2"], "b")
  by_missing <- tbl_cross(df_small, row = cat, col = flag)
  expect_equal(by_missing$table_styling$header$label[grepl("^stat_[1-3]$", by_missing$table_styling$header$column)], c("FALSE", "TRUE", "Unknown"))
})

test_that("labels come from attributes, the label argument, or the column name", {
  x <- tbl_cross(df_small, row = num, col = grp, label = list(grp = "Group"))
  expect_equal(x$table_body$var_label[1], "A number")
  expect_equal(unique(finalize_styling(x)$spanning_header$spanning_header), "Group")
  y <- tbl_cross(df_small, row = cat, col = grp, label = cat ~ "Category")
  expect_equal(y$table_body$label[1], "Category")
  expect_error(tbl_cross(df_small, row = cat, col = grp, label = cat ~ 1), "`label`")
})

test_that("tbl_cross() validates its arguments", {
  expect_error(tbl_cross(df_small, row = cat, col = c(grp, flag)), "`col` argument must be length 1")
  expect_error(tbl_cross(df_small, row = c(cat, flag), col = grp), "`row` argument must be length 1")
  expect_error(tbl_cross(df_small, row = nope, col = grp), "\"nope\"")
  d <- df_small
  d$..total.. <- 1
  expect_error(tbl_cross(d, row = ..total.., col = grp), "\\.\\.total\\.\\.")
  expect_error(tbl_cross(df_small, row = cat, col = grp, percent = "all"), "`percent`")
  expect_error(tbl_cross(df_small, row = cat, col = grp, missing = "maybe"), "`missing`")
  expect_error(tbl_cross(df_small, row = cat, col = grp, statistic = 1), "`statistic`")
  expect_error(tbl_cross(1), "`data` argument must be a data frame")
})

test_that("add_p() compares the two variables of a cross table", {
  x <- tbl_cross(trial, row = stage, col = trt) |> add_p()
  b <- x$table_body
  expect_s3_class(x, "tbl_cross")
  expect_equal(b$test_name[1], "chisq.test.no.correct")
  expect_equal(b$p.value[1], chisq.test(trial$stage, trial$trt, correct = FALSE)$p.value)
  expect_true(all(is.na(b$p.value[-1])))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "p.value"], "p-value")
  expect_false(h$hide[h$column == "p.value"])
  expect_equal(finalize_styling(x)$footnote_header$footnote, "Pearson's Chi-squared test")
  expect_equal(as.data.frame(x, col_labels = FALSE)$p.value[1], style_pvalue(b$p.value[1]))
  expect_equal(names(x$call_list), c("tbl_cross", "add_p"))

  # the missing level of the column variable takes part in the test
  y <- tbl_cross(trial, row = trt, col = response) |> add_p()
  expect_equal(y$table_body$test_name[1], "fisher.test")
  expect_equal(y$table_body$p.value[1], fisher.test(trial$trt, addNA(factor(trial$response)))$p.value)

  z <- tbl_cross(trial, row = stage, col = trt) |>
    add_p(test = "chisq.test", test.args = list(correct = TRUE), pvalue_fun = label_style_pvalue(digits = 3))
  expect_equal(z$table_body$p.value[1], chisq.test(trial$stage, trial$trt, correct = TRUE)$p.value)
  expect_equal(as.data.frame(z, col_labels = FALSE)$p.value[1], style_pvalue(z$table_body$p.value[1], digits = 3))
  expect_snapshot(snap_body(x))
})

test_that("add_p(source_note = TRUE) moves the p-value below the table", {
  x <- tbl_cross(trial, row = stage, col = trt) |> add_p(source_note = TRUE)
  p <- chisq.test(trial$stage, trial$trt, correct = FALSE)$p.value
  styling <- finalize_styling(x)
  expect_equal(styling$source_note$source_note, paste0("Pearson's Chi-squared test, ", style_pvalue(p, prepend_p = TRUE)))
  expect_true(x$table_styling$header$hide[x$table_styling$header$column == "p.value"])
  expect_equal(nrow(styling$footnote_header), 0L)
  expect_false("p.value" %in% names(as.data.frame(x, col_labels = FALSE)))
  y <- tbl_cross(trial, row = stage, col = trt) |> add_p(source_note = TRUE, pvalue_fun = label_style_pvalue(digits = 2))
  expect_equal(finalize_styling(y)$source_note$source_note, paste0("Pearson's Chi-squared test, ", style_pvalue(p, digits = 2)))
  expect_error(tbl_cross(trial, row = stage, col = trt) |> add_p(source_note = "yes"), "`source_note`")
  expect_error(tbl_cross(trial, row = stage, col = trt) |> add_p(test.args = list(TRUE)), "`test.args`")
  expect_snapshot(snap_lt(x))
})

test_that("inline_text() reports cells of a cross table", {
  x <- tbl_cross(df_small, row = cat, col = grp) |> add_p()
  expect_equal(inline_text(x, row_level = "x", col_level = "a"), "2")
  expect_equal(inline_text(x, row_level = "y", col_level = "b"), "2")
  expect_equal(inline_text(x, row_level = "Total", col_level = "a"), "3")
  expect_equal(inline_text(x, row_level = "x", col_level = "stat_0"), "3")
  expect_equal(inline_text(x, col_level = "p.value"), style_pvalue(x$table_body$p.value[1], prepend_p = TRUE))
  expect_equal(inline_text(x, col_level = p.value, pvalue_fun = label_style_pvalue(digits = 3)), style_pvalue(x$table_body$p.value[1], digits = 3))
  expect_error(inline_text(x), "`col_level` argument cannot be missing")
  expect_error(inline_text(x, col_level = "c"), "`col_level` argument must be one of \"a\", \"b\", \"stat_0\", \"p.value\"")
  expect_error(inline_text(x, row_level = "z", col_level = "a"), "`row_level` argument must be one of")
  expect_error(inline_text(x, col_level = 1), "`col_level` argument must be a string")
})

test_that("the modifier functions work on a cross table", {
  x <- tbl_cross(df_small, row = cat, col = grp) |>
    bold_labels() |>
    modify_header(stat_0 = "**All**") |>
    modify_spanning_header(all_stat_cols(FALSE) ~ "**Group**") |>
    modify_caption("Cross table")
  styling <- finalize_styling(x)
  expect_equal(styling$text_format$row_numbers[[1]], c(1L, 4L))
  expect_equal(styling$header$label[styling$header$column == "stat_0"], "**All**")
  expect_equal(unique(styling$spanning_header$spanning_header), "**Group**")
  expect_equal(as.data.frame(x)[[1]], c("__cat__", "x", "y", "__Total__"))
  expect_snapshot(snap_lt(x))
})

test_that("inline_text() on a cross table takes levels as names, even a function's, or NULL", {
  d <- data.frame(r = c("mean", "sd", "mean"), c = c("u", "v", "u"), stringsAsFactors = FALSE)
  x <- tbl_cross(d, row = r, col = c)
  expect_equal(inline_text(x, row_level = mean, col_level = u), "2")
  nothing <- NULL
  expect_identical(inline_text(x, row_level = nothing, col_level = u), inline_text(x, col_level = u))
})
