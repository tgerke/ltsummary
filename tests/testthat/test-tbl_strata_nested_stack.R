# Hand-computed answers on df_small (see helper-data.R): grp a and b have 3
# rows each; within grp, cat is x,y,x (a) and y,y,x (b).

test_that("tbl_strata_nested_stack() nests the strata as row headers", {
  x <- tbl_strata_nested_stack(
    df_small, strata = grp,
    .tbl_fun = ~ tbl_summary(.x, include = num, missing = "no", type = list(num = "continuous")),
    quiet = TRUE
  )
  expect_s3_class(x, c("tbl_strata_nested_stack", "tbl_stack", "ltsummary"), exact = TRUE)
  expect_equal(names(x), c("table_body", "table_styling", "call_list", "tbls", "inputs"))
  expect_equal(names(x$tbls), c('grp="a"', 'grp="b"'))
  expect_equal(names(x$table_body)[1:3], c("tbl_id1", "tbl_indent_id1", "label"))
  expect_equal(x$table_body$tbl_indent_id1, c(1L, 0L, 1L, 0L))
  expect_equal(x$table_body$label, c("a", "A number", "b", "A number"))
  expect_true(all(is.na(x$table_body$variable[x$table_body$tbl_indent_id1 == 1L])))
  expect_equal(names(x$call_list), "tbl_row_split")
  expect_equal(names(x$inputs$tbl_row_split), c("data", "strata", ".tbl_fun", "row_header", "quiet"))
  # header rows sit at indent 0, the stratum's own rows one level in
  ind <- finalize_styling(x)$indent
  expect_equal(sort(unlist(ind$row_numbers[ind$n_spaces == 4L])), c(2L, 4L))
  expect_snapshot(snap_body(x))
})

test_that("row_header substitutes the level and its counts at each depth", {
  x <- tbl_strata_nested_stack(
    df_small, strata = c(grp, cat),
    .tbl_fun = ~ tbl_summary(.x, include = num, missing = "no"),
    row_header = "{strata} (n={n}, N={N})", quiet = TRUE
  )
  headers <- x$table_body$label[x$table_body$tbl_indent_id1 > 0L]
  expect_equal(
    headers,
    c("a (n=3, N=6)", "x (n=2, N=3)", "y (n=1, N=3)", "b (n=3, N=6)", "x (n=1, N=3)", "y (n=2, N=3)")
  )
  # the outer header appears only on the first table of its group
  expect_equal(sum(x$table_body$tbl_indent_id1 == 1L), 2L)
  expect_equal(x$table_body$tbl_indent_id1[1:2], c(1L, 2L))
  # indents: outer header 0, inner header 4, body rows 8, level rows 12
  ind <- finalize_styling(x)$indent
  expect_equal(sort(unique(ind$n_spaces)), c(4L, 8L, 12L))
  expect_snapshot(snap_styling(x, "indent"))
})

test_that("rows with missing strata are dropped with a message", {
  d <- df_small
  d$grp[1] <- NA
  expect_snapshot(
    x <- tbl_strata_nested_stack(d, strata = grp, .tbl_fun = ~ tbl_summary(.x, include = cat),
                                 row_header = "{strata}, n={n}", quiet = TRUE)
  )
  # the dropped row is out of the tables, but the header counts keep the
  # rows complete at their own depth
  expect_equal(x$table_body$label[x$table_body$tbl_indent_id1 == 1L], c("a, n=2", "b, n=3"))
})

test_that("row headers can be styled through tbl_indent_id1", {
  x <- tbl_strata_nested_stack(
    df_small, strata = grp,
    .tbl_fun = ~ tbl_summary(.x, include = cat), quiet = TRUE
  ) |>
    modify_bold(columns = label, rows = tbl_indent_id1 > 0)
  tf <- finalize_styling(x)$text_format
  expect_equal(tf$row_numbers[[nrow(tf)]], c(1L, 5L))
  # bold_labels() styles the variable labels, not the header rows
  xb <- bold_labels(x)
  tfb <- finalize_styling(xb)$text_format
  expect_equal(tfb$row_numbers[[nrow(tfb)]], c(2L, 6L))
})

test_that("tbl_strata_nested_stack() validates its input", {
  expect_snapshot(tbl_strata_nested_stack(), error = TRUE)
  expect_snapshot(tbl_strata_nested_stack(df_small), error = TRUE)
  expect_snapshot(tbl_strata_nested_stack(df_small, strata = grp), error = TRUE)
  d <- df_small
  d$stat <- d$grp
  expect_snapshot(
    tbl_strata_nested_stack(d, strata = stat, .tbl_fun = ~ tbl_summary(.x)),
    error = TRUE
  )
  expect_snapshot(
    tbl_strata_nested_stack(df_small, strata = grp, .tbl_fun = ~ tbl_summary(.x), row_header = 1),
    error = TRUE
  )
  expect_snapshot(
    tbl_strata_nested_stack(df_small, strata = grp, .tbl_fun = ~ stop("boom")),
    error = TRUE
  )
  x <- tbl_strata_nested_stack(df_small, strata = grp, .tbl_fun = ~ tbl_summary(.x, include = cat),
                               quiet = TRUE)
  expect_snapshot(
    tbl_strata_nested_stack(df_small, strata = grp, .tbl_fun = ~ x, quiet = TRUE),
    error = TRUE
  )
})

test_that("the strata tables must share their first shown column", {
  expect_error(
    tbl_strata_nested_stack(
      df_small, strata = grp,
      .tbl_fun = function(x, ...) {
        t <- tbl_summary(x, include = num, missing = "no", type = list(num = "continuous"))
        # stratum a holds 1, 2, 3 and stratum b holds 10, 20
        if (max(x$num, na.rm = TRUE) < 5) t else modify_column_hide(t, columns = label)
      },
      quiet = TRUE
    ),
    "first column shown in each table must be the same"
  )
})
