tbl <- tbl_summary(trial, by = trt, include = c(age, grade)) |> add_p()

test_that("bold and italic helpers target the right rows", {
  x <- bold_labels(tbl) |> italicize_levels()
  df <- as.data.frame(x, col_labels = FALSE)
  expect_equal(df$label, c("__Age__", "_Unknown_", "__Grade__", "_I_", "_II_", "_III_"))
  y <- bold_levels(tbl) |> italicize_labels()
  df <- as.data.frame(y, col_labels = FALSE)
  expect_equal(df$label, c("_Age_", "__Unknown__", "_Grade_", "__I__", "__II__", "__III__"))
  expect_equal(names(x$call_list), c("tbl_summary", "add_p", "bold_labels", "italicize_levels"))
  f <- finalize_styling(x)
  expect_equal(f$text_format$column, c("label", "label"))
})

test_that("bold_p() bolds p-values at or below the threshold", {
  x <- bold_p(tbl, t = 0.9)
  expect_equal(as.data.frame(x, col_labels = FALSE)$p.value, c("__0.043__", NA, "__0.3__", NA, NA, NA))
  y <- bold_p(tbl, t = 0.01)
  expect_equal(as.data.frame(y, col_labels = FALSE)$p.value, c("0.043", NA, "0.3", NA, NA, NA))
  # the threshold is inclusive: a p-value equal to `t` is bold
  z <- bold_p(tbl, t = tbl$table_body$p.value[1])
  expect_equal(as.data.frame(z, col_labels = FALSE)$p.value[c(1, 3)], c("__0.043__", "0.3"))
  expect_snapshot(bold_p(tbl, t = 2), error = TRUE)
  expect_snapshot(bold_p(tbl, q = TRUE), error = TRUE)
  expect_snapshot(bold_p(tbl_summary(trial, include = age)), error = TRUE)
})

test_that("modify_bold(), modify_italic(), and the remove_* helpers work on any cells", {
  x <- modify_bold(tbl, columns = all_stat_cols(), rows = variable == "age") |>
    modify_italic(columns = label, rows = TRUE) |>
    remove_italic(columns = label, rows = row_type == "label")
  df <- as.data.frame(x, col_labels = FALSE)
  expect_equal(df$stat_1[1:2], c("__59 (51, 66)__", "__4__"))
  expect_equal(df$label[1:2], c("Age", "_Unknown_"))
  y <- bold_labels(tbl) |> remove_bold()
  expect_equal(nrow(finalize_styling(y)$text_format), 0L)
  partial <- bold_labels(tbl) |> remove_bold(columns = label, rows = variable == "age")
  expect_equal(as.data.frame(partial, col_labels = FALSE)$label[c(1, 3)], c("Age", "__Grade__"))
  expect_snapshot(modify_bold(tbl, columns = label), error = TRUE)
  expect_snapshot(modify_italic(tbl, columns = label), error = TRUE)
  expect_snapshot(modify_italic(tbl, columns = nope, rows = TRUE), error = TRUE)
})

test_that("the row-type helpers leave tables without row types alone", {
  x <- as_ltsummary(data.frame(a = 1:2, b = c("x", "y")))
  expect_snapshot(y <- bold_labels(x))
  expect_identical(y$table_styling, x$table_styling)
})
