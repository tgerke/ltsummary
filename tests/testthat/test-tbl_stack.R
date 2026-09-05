# Hand-computed answers on df_small (see helper-data.R):
#   num by grp -> a: 2 (1, 3), b: 15 (10, 20), missing 0 / 1
#   cat by grp -> a: x 2 (67%), y 1 (33%); b: x 1 (33%), y 2 (67%)

test_that("tbl_stack() stacks bodies and scopes styling to each table", {
  t1 <- tbl_summary(df_small, include = num, by = grp, type = list(num = "continuous"))
  t2 <- tbl_summary(df_small, include = cat, by = grp)
  x <- tbl_stack(list(t1, t2), group_header = c("A", "B"))

  expect_s3_class(x, c("tbl_stack", "ltsummary"), exact = TRUE)
  expect_equal(names(x), c("table_body", "table_styling", "call_list", "tbls"))
  expect_equal(names(x$table_body)[1:2], c("groupname_col", "tbl_id1"))
  expect_equal(x$table_body$tbl_id1, rep(1:2, c(2L, 3L)))
  expect_equal(x$table_body$groupname_col, rep(c("A", "B"), c(2L, 3L)))
  expect_equal(x$table_body$stat_1, c("2.0 (1.0, 3.0)", "0", NA, "2 (67%)", "1 (33%)"))

  h <- x$table_styling$header
  expect_equal(
    h[h$column == "groupname_col", c("hide", "align", "label")],
    data.frame(hide = FALSE, align = "left", label = "**Group**"),
    ignore_attr = TRUE
  )
  expect_true(h$hide[h$column == "tbl_id1"])

  df <- as.data.frame(x, col_labels = FALSE)
  expect_equal(df$groupname_col, c("A", NA, "B", NA, NA))
  expect_equal(names(x$call_list), "tbl_stack")
  expect_null(names(x$tbls))
  expect_snapshot(snap_body(x))
})

test_that("tbl_stack() without group_header adds no group column", {
  t1 <- tbl_summary(df_small, include = num, by = grp, type = list(num = "continuous"))
  x <- tbl_stack(list(t1, t1), quiet = TRUE)
  expect_false("groupname_col" %in% names(x$table_body))
  expect_equal(names(x$table_body)[1], "tbl_id1")
})

test_that("tbl_ids names the tables and tbl_id_lbls adds a hidden label column", {
  t1 <- tbl_summary(df_small, include = num, type = list(num = "continuous"))
  x <- tbl_stack(list(t1, t1), tbl_ids = c("one", "two"), tbl_id_lbls = c("L1", "L2"), quiet = TRUE)
  expect_equal(names(x$tbls), c("one", "two"))
  expect_equal(names(x$table_body)[1:2], c("tbl_id1", "tbl_id1_lbl"))
  expect_equal(x$table_body$tbl_id1_lbl, rep(c("L1", "L2"), each = 2L))
  expect_true(x$table_styling$header$hide[x$table_styling$header$column == "tbl_id1_lbl"])
})

test_that("stacking stacked tables nests with tbl_id2", {
  t1 <- tbl_summary(df_small, include = num, type = list(num = "continuous"))
  s1 <- tbl_stack(list(t1, t1), quiet = TRUE)
  x <- tbl_stack(list(s1, s1), group_header = c("One", "Two"), quiet = TRUE)
  expect_equal(names(x$table_body)[1:3], c("groupname_col", "tbl_id1", "tbl_id2"))
  expect_equal(x$table_body$tbl_id2, rep(1:2, each = 4L))
  expect_equal(x$table_body$tbl_id1, rep(rep(1:2, each = 2L), 2L))
  expect_snapshot(snap_styling(x, "indent"))
})

test_that("attr_order gives a later table's attributes precedence", {
  tA <- tbl_summary(df_small, include = num, type = list(num = "continuous")) |> modify_header(label = "**Var A**")
  tB <- tbl_summary(df_small, include = num, type = list(num = "continuous")) |> modify_header(label = "**Var B**")
  header_label <- function(x) x$table_styling$header$label[x$table_styling$header$column == "label"]
  expect_equal(header_label(tbl_stack(list(tA, tB), quiet = TRUE)), "**Var A**")
  expect_equal(header_label(tbl_stack(list(tA, tB), quiet = TRUE, attr_order = 2)), "**Var B**")
  expect_equal(header_label(tbl_stack(list(tA, tB), quiet = TRUE, attr_order = c(2, 1))), "**Var B**")
})

test_that("cols_merge entries are combined so merges apply to every table", {
  r1 <- tbl_regression(lm(num ~ grp, df_small))
  r2 <- tbl_regression(lm(num ~ cat, df_small))
  x <- tbl_stack(list(r1, r2), quiet = TRUE)
  cm <- x$table_styling$cols_merge
  expect_equal(nrow(cm), 1L)
  expect_equal(cm$column, "conf.low")
  df <- as.data.frame(x, col_labels = FALSE)
  # the CI column is merged on the level rows of both tables
  expect_false(anyNA(df$conf.low[df$row_type == "level"]))
})

test_that("positional and formula row selectors stay scoped to their table", {
  t1 <- tbl_summary(df_small, include = num, type = list(num = "continuous")) |> modify_bold(columns = label, rows = 2)
  t2 <- tbl_summary(df_small, include = num, type = list(num = "continuous"))
  x <- tbl_stack(list(t1, t2), quiet = TRUE)
  tf <- finalize_styling(x)$text_format
  # row 2 of table 1 only, not row 2 of table 2 (global row 4)
  expect_equal(tf$row_numbers[[1]], 2L)

  x2 <- tbl_stack(list(t2, bold_labels(t2)), quiet = TRUE)
  tf2 <- finalize_styling(x2)$text_format
  expect_equal(tf2$row_numbers[[1]], 3L)
})

test_that("bold_labels() on a grouped stack bolds the label column", {
  t1 <- tbl_summary(df_small, include = num, type = list(num = "continuous"))
  x <- tbl_stack(list(t1, t1), group_header = c("A", "B"), quiet = TRUE) |> bold_labels()
  tf <- x$table_styling$text_format
  expect_equal(tf$column[nrow(tf)], "label")
})

test_that("inline_text() reads cells from a stacked table", {
  t1 <- tbl_summary(df_small, include = num, by = grp, type = list(num = "continuous"))
  t2 <- tbl_summary(df_small, include = cat, by = grp)
  x <- tbl_stack(list(t1, t2), quiet = TRUE)
  expect_equal(as.character(inline_text(x, variable = num, column = "stat_1")), "2.0 (1.0, 3.0)")
  expect_equal(as.character(inline_text(x, variable = cat, level = "x", column = "stat_2")), "1 (33%)")
  expect_equal(
    as.character(inline_text(x, variable = num, pattern = "{stat_1} vs {stat_2}")),
    "2.0 (1.0, 3.0) vs 15.0 (10.0, 20.0)"
  )
  # a duplicated variable reports the first match, with a message
  x2 <- tbl_stack(list(t1, t1), quiet = TRUE)
  expect_message(
    out <- inline_text(x2, variable = num, column = "stat_1"),
    "not unique"
  )
  expect_equal(as.character(out), "2.0 (1.0, 3.0)")
})

test_that("a grouped stack renders with lt row groups", {
  t1 <- tbl_summary(df_small, include = num, type = list(num = "continuous"))
  x <- tbl_stack(list(t1, t1), group_header = c("A", "B"), quiet = TRUE)
  calls <- as_lt(x, return_calls = TRUE)
  expect_true("lt_group" %in% names(calls))
  expect_snapshot(snap_lt(x, include = c(lt_label, lt_group, lt_indent)))
})

test_that("differing headers are reported unless quiet", {
  tA <- tbl_summary(df_small, include = num, type = list(num = "continuous")) |> modify_header(label = "**Var A**")
  tB <- tbl_summary(df_small, include = num, type = list(num = "continuous")) |> modify_header(label = "**Var B**")
  expect_snapshot(x <- tbl_stack(list(tA, tB)))
  expect_silent(tbl_stack(list(tA, tB), quiet = TRUE))
  # identical headers stay silent
  expect_silent(tbl_stack(list(tA, tA)))
})

test_that("tbl_stack() validates its input", {
  t1 <- tbl_summary(df_small, include = num, type = list(num = "continuous"))
  expect_snapshot(tbl_stack(t1), error = TRUE)
  expect_snapshot(tbl_stack(list(t1, "a")), error = TRUE)
  expect_snapshot(tbl_stack(list()), error = TRUE)
  expect_snapshot(tbl_stack(list(t1, t1), group_header = "only one"), error = TRUE)
  expect_snapshot(tbl_stack(list(t1, t1), group_header = 1:2), error = TRUE)
  expect_snapshot(tbl_stack(list(t1, t1), quiet = "yes"), error = TRUE)
  expect_snapshot(tbl_stack(list(t1, t1), attr_order = 3), error = TRUE)
  expect_snapshot(tbl_stack(list(t1, t1), attr_order = 1.5), error = TRUE)
  expect_snapshot(tbl_stack(list(t1, t1), tbl_ids = "a"), error = TRUE)
  expect_snapshot(tbl_stack(list(t1, t1), tbl_ids = 1:2), error = TRUE)
  expect_snapshot(tbl_stack(list(t1, t1), tbl_id_lbls = "a"), error = TRUE)
})

test_that("combining keeps every table_styling element in place", {
  t1 <- tbl_summary(df_small, include = num, type = list(num = "continuous"))
  elements <- names(t1$table_styling)
  # `caption` and `horizontal_line_above` hold a single value that is often
  # NULL; they must stay in the list rather than being dropped from it
  expect_equal(names(tbl_stack(list(t1, t1), quiet = TRUE)$table_styling), elements)
  expect_equal(names(tbl_stack(list(t1, t1), group_header = c("A", "B"), quiet = TRUE)$table_styling), elements)
  capped <- tbl_stack(list(modify_caption(t1, "**Cap**"), t1), quiet = TRUE)
  expect_equal(as.character(finalize_styling(capped)$caption), "**Cap**")
})

test_that("tbl_stack() combines the merge selectors of the stacked tables", {
  t1 <- tbl_summary(df_small, include = num, by = grp, missing = "no", type = list(num = "continuous"))
  d1 <- suppressMessages(add_difference(t1))
  cut <- 1
  u1 <- modify_column_merge(t1, pattern = "{stat_1} / {stat_2}", rows = row_type == "label" & cut == 1)
  u2 <- modify_column_merge(t1, pattern = "{stat_1} / {stat_2}", rows = row_type == "label")
  merged <- paste(t1$table_body$stat_1[1], "/", t1$table_body$stat_2[1])
  # selectors of different patterns stay separate
  s1 <- tbl_stack(list(d1, u2), quiet = TRUE)
  df1 <- as.data.frame(s1, col_labels = FALSE)
  expect_equal(df1$conf.low[1], as.data.frame(d1, col_labels = FALSE)$conf.low[1])
  expect_equal(df1$stat_1[2], merged)
  # selectors of the same pattern are combined, keeping the user's environment
  s2 <- tbl_stack(list(u1, u2), quiet = TRUE)
  expect_equal(as.data.frame(s2, col_labels = FALSE)$stat_1, rep(merged, 2))
})
