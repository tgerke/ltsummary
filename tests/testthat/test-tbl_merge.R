# Hand-computed answers on df_small (see helper-data.R):
#   num by grp -> a: 2.0 (1.0, 3.0), b: 15.0 (10.0, 20.0); N nonmissing 5
#   cat by grp -> a: x 2 (67%), y 1 (33%); b: x 1 (33%), y 2 (67%); N 6

test_that("tbl_merge() joins tables side by side and renames their columns", {
  t1 <- tbl_summary(df_small, include = c(num, cat), by = grp, missing = "no",
                    type = list(num = "continuous"))
  t2 <- t1 |> add_n()
  m <- tbl_merge(list(t1, t2))

  expect_s3_class(m, c("tbl_merge", "ltsummary"), exact = TRUE)
  expect_equal(names(m), c("table_body", "table_styling", "tbls", "call_list"))
  expect_equal(names(m$table_body)[1:4], c("variable", "row_type", "var_label", "label"))
  expect_true(all(grepl("_[12]$", names(m$table_body)[-(1:4)])))
  expect_equal(m$table_body$stat_1_1, m$table_body$stat_1_2)
  expect_equal(m$table_body$stat_1_1[1], "2.0 (1.0, 3.0)")
  expect_equal(m$table_body$n_2[1:2], c("5", "6"))

  sh <- m$table_styling$spanning_header
  expect_equal(unique(sh$level), 1L)
  expect_equal(unname(vapply(split(sh$spanning_header, sh$column), unique, character(1))["stat_1_1"]),
               "**Table 1**")
  expect_equal(unname(vapply(split(sh$spanning_header, sh$column), unique, character(1))["n_2"]),
               "**Table 2**")
  # header labels keep the unsuffixed text; the spanner is on the stored copies
  h <- m$table_styling$header
  expect_equal(h$label[h$column == "n_2"], "**N**")
  expect_true(nrow(m$tbls[[2]]$table_styling$spanning_header) > 0)
  expect_equal(names(m$call_list), "tbl_merge")
  expect_snapshot(snap_body(m))
})

test_that("tab_spanner accepts FALSE, custom text and header statistics", {
  t1 <- tbl_summary(df_small, include = num, type = list(num = "continuous"))
  expect_equal(nrow(tbl_merge(list(t1, t1), tab_spanner = FALSE)$table_styling$spanning_header), 0L)
  m <- tbl_merge(list(t1, t1), tab_spanner = c("**A, N = {N}**", "**B**"))
  expect_equal(sort(unique(m$table_styling$spanning_header$spanning_header)), c("**A, N = 6**", "**B**"))
})

test_that("merge_vars controls the join columns", {
  t1 <- tbl_summary(df_small, include = c(num, cat), missing = "no", type = list(num = "continuous"))
  m <- tbl_merge(list(t1, t1), merge_vars = c("variable", "label"))
  expect_equal(names(m$table_body)[1:2], c("variable", "label"))
  expect_true(all(c("row_type_1", "row_type_2") %in% names(m$table_body)))
})

test_that("tbl_ids names the stored tables", {
  t1 <- tbl_summary(df_small, include = num, type = list(num = "continuous"))
  m <- tbl_merge(list(t1, t1), tbl_ids = c("a", "b"))
  expect_equal(names(m$tbls), c("a", "b"))
})

test_that("styling follows the renamed columns of a regression merge", {
  r1 <- tbl_regression(lm(num ~ grp, df_small))
  r2 <- tbl_regression(lm(num ~ cat, df_small))
  m <- tbl_merge(list(r1, r2), quiet = TRUE)
  cm <- m$table_styling$cols_merge
  expect_equal(cm$column, c("conf.low_2", "conf.low_1"))
  expect_equal(cm$pattern, c("{conf.low_2}, {conf.high_2}", "{conf.low_1}, {conf.high_1}"))
  expect_snapshot(snap_styling(m, "fmt_missing"))
  df <- as.data.frame(m, col_labels = FALSE, fmt_missing = TRUE)
  # each model's reference row shows the em dash in its own columns
  expect_equal(df$estimate_1[df$label == "a"], "—")
  expect_equal(df$estimate_2[df$label == "x"], "—")
})

test_that("rows found only in a later table are appended", {
  t1 <- tbl_summary(df_small, include = num, missing = "no", type = list(num = "continuous"))
  t2 <- tbl_summary(df_small, include = c(num, cat), missing = "no", type = list(num = "continuous"))
  expect_snapshot(m <- tbl_merge(list(t1, t2)))
  expect_equal(m$table_body$label, c("A number", "cat", "x", "y"))
  expect_true(all(is.na(m$table_body$stat_0_1[2:4])))
  expect_silent(tbl_merge(list(t1, t2), quiet = TRUE))
})

test_that("duplicate merge keys warn and expand to every match", {
  t1 <- tbl_summary(df_small, include = num, type = list(num = "continuous"))
  tt <- tbl_stack(list(t1, t1), quiet = TRUE)
  expect_snapshot(m <- tbl_merge(list(tt, t1)))
  # both copies of each row match the single row of the second table
  expect_equal(nrow(m$table_body), 4L)
})

test_that("a single table can be merged", {
  t1 <- tbl_summary(df_small, include = num, type = list(num = "continuous"))
  m <- tbl_merge(list(t1))
  expect_true("stat_0_1" %in% names(m$table_body))
  expect_equal(unique(m$table_styling$spanning_header$spanning_header), "**Table 1**")
})

test_that("inline_text() reads cells from a merged table", {
  t1 <- tbl_summary(df_small, include = c(num, cat), by = grp, missing = "no",
                    type = list(num = "continuous"))
  m <- tbl_merge(list(t1, t1 |> add_n()))
  expect_equal(as.character(inline_text(m, variable = num, column = "stat_1_1")), "2.0 (1.0, 3.0)")
  expect_equal(as.character(inline_text(m, variable = cat, level = "y", column = "stat_2_2")), "2 (67%)")
  expect_snapshot(inline_text(m, variable = num), error = TRUE)
})

test_that("a merged table renders with one spanner run per table", {
  t1 <- tbl_summary(df_small, include = num, by = grp, type = list(num = "continuous"))
  m <- tbl_merge(list(t1, t1))
  expect_snapshot(snap_lt(m, include = c(lt_label, starts_with("lt_spanner"))))
})

test_that("tbl_merge() validates its input", {
  t1 <- tbl_summary(df_small, include = num, type = list(num = "continuous"))
  expect_snapshot(tbl_merge(t1), error = TRUE)
  expect_snapshot(tbl_merge(list(t1, "a")), error = TRUE)
  expect_snapshot(tbl_merge(list()), error = TRUE)
  expect_snapshot(tbl_merge(list(t1, t1), tab_spanner = TRUE), error = TRUE)
  expect_snapshot(tbl_merge(list(t1, t1), tab_spanner = "one"), error = TRUE)
  expect_snapshot(tbl_merge(list(t1, t1), tbl_ids = "a"), error = TRUE)
  expect_snapshot(tbl_merge(list(t1, t1), tbl_ids = 1:2), error = TRUE)
  expect_snapshot(tbl_merge(list(t1, t1), merge_vars = "nonexistent"), error = TRUE)
})

test_that("merging keeps every table_styling element in place", {
  t1 <- tbl_summary(df_small, include = num, type = list(num = "continuous"))
  expect_equal(names(tbl_merge(list(t1, t1))$table_styling), names(t1$table_styling))
  capped <- tbl_merge(list(modify_caption(t1, "**Cap**"), t1))
  expect_equal(as.character(finalize_styling(capped)$caption), "**Cap**")
})

test_that("tbl_merge() carries the abbreviation format and the horizontal line, and flags duplicate keys", {
  t1 <- tbl_summary(df_small, include = num, by = grp, missing = "no", type = list(num = "continuous")) |>
    modify_abbreviation("SD = Standard Deviation", prefix = c("Key", "Keys"))
  t2 <- tbl_summary(df_small, include = num, by = grp, missing = "no", type = list(num = "continuous")) |> add_n()
  m <- tbl_merge(list(t1, t2))
  expect_equal(m$table_styling$abbreviation_format, t1$table_styling$abbreviation_format)
  fit <- lm(num ~ grp, df_small)
  r <- tbl_regression(fit) |> add_glance_table()
  mr <- tbl_merge(list(r, tbl_regression(fit)))
  expect_false(is.null(mr$table_styling$horizontal_line_above))
  dup <- modify_table_body(t2, function(b) rbind(b, b))
  expect_message(tbl_merge(list(dup, dup)), "uniquely identify")
})
