# Hand-computed answers on df_small (see helper-data.R). Summary types and
# digits are decided within each stratum, so num (a: 1, 2, 3; b: 10, 20)
# formats with two decimals in both strata.

test_that("tbl_strata() builds one table per stratum and merges them", {
  x <- tbl_strata(df_small, strata = grp,
                  .tbl_fun = ~ tbl_summary(.x, include = num, missing = "no",
                                           type = list(num = "continuous")))
  expect_s3_class(x, c("tbl_strata", "tbl_merge", "ltsummary"), exact = TRUE)
  expect_equal(names(x), c("table_body", "table_styling", "tbls", "call_list", "df_strata"))
  expect_equal(names(x$tbls), c('grp="a"', 'grp="b"'))
  expect_equal(unique(x$table_styling$spanning_header$spanning_header), c("**b**", "**a**"))
  expect_equal(
    x$df_strata,
    data.frame(strata_1 = c("a", "b"), header = c("**a**", "**b**"), stringsAsFactors = FALSE)
  )
  expect_equal(names(x$call_list), "tbl_merge")
  expect_equal(x$table_body$stat_0_1, "2.00 (1.00, 3.00)")
  expect_equal(x$table_body$stat_0_2, "15.00 (10.00, 20.00)")
  expect_snapshot(snap_body(x))
})

test_that("the header substitutes the stratum and its counts", {
  x <- tbl_strata(df_small, strata = grp, .tbl_fun = ~ tbl_summary(.x, include = cat),
                  .header = "{strata}: n={n} of N={N} ({style_percent(p)}%)")
  expect_equal(x$df_strata$header, c("a: n=3 of N=6 (50%)", "b: n=3 of N=6 (50%)"))
})

test_that(".combine_with = 'tbl_stack' stacks with group rows and stratum labels", {
  x <- tbl_strata(df_small, strata = grp,
                  .tbl_fun = ~ tbl_summary(.x, include = num, missing = "no",
                                           type = list(num = "continuous")),
                  .combine_with = "tbl_stack", .combine_args = list(quiet = TRUE))
  expect_s3_class(x, c("tbl_strata", "tbl_stack", "ltsummary"), exact = TRUE)
  expect_equal(names(x$table_body)[1:3], c("groupname_col", "tbl_id1", "tbl_id1_lbl"))
  expect_equal(x$table_body$groupname_col, c("a", "b"))
  expect_equal(x$table_body$tbl_id1_lbl, c("a", "b"))
  expect_equal(names(x$call_list), "tbl_stack")
  # group_header = NULL drops the group rows but keeps the labels
  x2 <- tbl_strata(df_small, strata = grp, .tbl_fun = ~ tbl_summary(.x, include = cat),
                   .combine_with = "tbl_stack",
                   .combine_args = list(group_header = NULL, quiet = TRUE))
  expect_false("groupname_col" %in% names(x2$table_body))
  expect_equal(names(x2$table_body)[1:2], c("tbl_id1", "tbl_id1_lbl"))
})

test_that("several strata columns are combined in data order with .sep", {
  x <- tbl_strata(df_small, strata = c(cat, grp), .sep = " / ",
                  .tbl_fun = ~ tbl_summary(.x, include = num, type = list(num = "continuous")),
                  .combine_with = "tbl_stack", .combine_args = list(quiet = TRUE))
  # cat is a factor, so its levels are unquoted in the ids; grp is character
  expect_equal(
    names(x$tbls),
    c('cat=x,grp="a"', 'cat=x,grp="b"', 'cat=y,grp="a"', 'cat=y,grp="b"')
  )
  # df_strata columns follow the data order, numbered by selection order
  expect_equal(names(x$df_strata), c("strata_2", "strata_1", "header"))
  expect_equal(as.character(x$df_strata$strata_1), c("x", "x", "y", "y"))
  expect_s3_class(x$df_strata$strata_1, "factor")
  expect_equal(x$df_strata$header, c("x / a", "x / b", "y / a", "y / b"))
})

test_that("strata order follows factor levels and the C locale, NA last", {
  d <- data.frame(s = c("b", "a", "B", "A", NA), x = 1:5, stringsAsFactors = FALSE)
  x <- tbl_strata(d, strata = s, .tbl_fun = ~ tbl_summary(.x, include = x, type = list(x = "continuous")),
                  .combine_with = "tbl_stack", .combine_args = list(quiet = TRUE))
  expect_equal(x$df_strata$strata_1, c("A", "B", "a", "b", NA))
  expect_equal(unique(x$table_body$tbl_id1_lbl), c("A", "B", "a", "b", "NA"))
  d$f <- factor(d$s, levels = c("b", "a", "B", "A"))
  d$s <- NULL
  xf <- tbl_strata(d, strata = f, .tbl_fun = ~ tbl_summary(.x, include = x, type = list(x = "continuous")),
                   .combine_with = "tbl_stack", .combine_args = list(quiet = TRUE))
  expect_equal(as.character(xf$df_strata$strata_1), c("b", "a", "B", "A", NA))
})

test_that(".tbl_fun receives the stratum data without the strata columns", {
  x <- tbl_strata(df_small, strata = grp,
                  .tbl_fun = function(d, extra) {
                    stopifnot(!"grp" %in% names(d), extra == "passed")
                    tbl_summary(d, include = cat)
                  },
                  extra = "passed")
  expect_equal(names(x$tbls), c('grp="a"', 'grp="b"'))
})

test_that("tbl_strata2() passes the evaluated header as .y", {
  x <- tbl_strata2(df_small, strata = grp,
                   .tbl_fun = ~ tbl_summary(.x, include = cat, label = list(cat = .y)),
                   .combine_with = "tbl_stack",
                   .combine_args = list(group_header = NULL, quiet = TRUE))
  expect_equal(x$table_body$label[x$table_body$row_type == "label"], c("a", "b"))
})

test_that("tbl_strata() validates its input", {
  expect_snapshot(tbl_strata(1), error = TRUE)
  expect_snapshot(tbl_strata(df_small), error = TRUE)
  expect_snapshot(tbl_strata(df_small, strata = grp), error = TRUE)
  expect_snapshot(tbl_strata(df_small, strata = grp, .tbl_fun = "no"), error = TRUE)
  expect_snapshot(tbl_strata(df_small, strata = grp, .tbl_fun = ~ tbl_summary(.x), .header = 1), error = TRUE)
  expect_snapshot(
    tbl_strata(df_small, strata = grp, .tbl_fun = ~ tbl_summary(.x), .combine_with = "nope"),
    error = TRUE
  )
  expect_snapshot(
    tbl_strata(df_small, strata = grp, .tbl_fun = ~ tbl_summary(.x), .combine_args = list(1)),
    error = TRUE
  )
  expect_snapshot(tbl_strata(df_small, strata = starts_with("zzz"), .tbl_fun = ~ tbl_summary(.x)), error = TRUE)
})

test_that("tbl_strata() and tbl_strata2() require their arguments", {
  expect_error(tbl_strata(), "`data` argument cannot be missing")
  expect_error(tbl_strata2(), "`data` argument cannot be missing")
  expect_error(tbl_strata2(df_small), "`strata` argument cannot be missing")
  expect_error(tbl_strata2(df_small, strata = grp), "`.tbl_fun` argument cannot be missing")
})
