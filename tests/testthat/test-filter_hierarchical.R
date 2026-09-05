ae_small <- data.frame(
  id = c(1L, 1L, 1L, 2L, 2L, 3L, 5L, 5L, 6L),
  trt = c("A", "A", "A", "A", "A", "A", "B", "B", "B"),
  soc = c("Nerv", "Nerv", "GI", "Nerv", "GI", "GI", "Nerv", "GI", "GI"),
  term = c("Head", "Head", "Naus", "Dizz", "Naus", "Vomi", "Head", "Naus", "Naus")
)
adsl_small <- data.frame(id = 1:8, trt = rep(c("A", "B"), each = 4))
tbl <- tbl_hierarchical(ae_small, variables = c(soc, term), by = trt,
                        denominator = adsl_small, id = id, overall_row = TRUE)

test_that("rows are kept when any column satisfies the expression", {
  x <- filter_hierarchical(tbl, n > 1)
  b <- x$table_body
  # only Naus reaches n > 1 (2 and 2); the emptied Nerv section vanishes,
  # its summary row included, and the overall row always stays
  expect_equal(b$label, c("Number of patients with event", "GI", "Naus"))
  y <- filter_hierarchical(tbl, n > 1, keep_empty = TRUE)
  expect_equal(y$table_body$label,
               c("Number of patients with event", "GI", "Naus", "Nerv"))
  expect_snapshot(snap_body(x))
})

test_that("the by values and the overall aggregates are available", {
  # Head has n = 1 in column B; the by value scopes the comparison
  x <- filter_hierarchical(tbl, n >= 1 & trt == "B")
  expect_true("Head" %in% x$table_body$label)
  expect_false("Dizz" %in% x$table_body$label)
  # p_overall sums subjects over columns: Naus is 4 of 8
  y <- filter_hierarchical(tbl, p_overall > 0.4)
  expect_equal(y$table_body$label[y$table_body$variable == "term"], "Naus")
  # a caller-environment variable is visible in the expression
  cutoff <- 1
  z <- filter_hierarchical(tbl, n > cutoff)
  expect_equal(z$table_body$label[z$table_body$variable == "term"], "Naus")
})

test_that("indexed statistics address one column and say which", {
  expect_snapshot(x <- filter_hierarchical(tbl, n_2 > 1))
  expect_equal(x$table_body$label[x$table_body$variable == "term"], "Naus")
  expect_message(filter_hierarchical(tbl, n_1 > 2), "xx_1")
  expect_no_message(filter_hierarchical(tbl, n_1 > 2, quiet = TRUE))
})

test_that("filtering an outer variable removes whole sections", {
  x <- filter_hierarchical(tbl, n > 2, var = soc)
  # GI passes in column A (3 subjects); Nerv (2, 1) goes with its terms
  expect_equal(x$table_body$label,
               c("Number of patients with event", "GI", "Naus", "Vomi"))
  # keep_empty does not rescue a failing outer section
  y <- filter_hierarchical(tbl, n > 2, var = soc, keep_empty = TRUE)
  expect_equal(y$table_body$label, x$table_body$label)
})

test_that("filter_hierarchical() validates its input", {
  expect_snapshot(filter_hierarchical(tbl), error = TRUE)
  expect_snapshot(filter_hierarchical(tbl, "n > 1"), error = TRUE)
  expect_snapshot(filter_hierarchical(tbl, n > 1, var = c(soc, term)), error = TRUE)
  t2 <- tbl_hierarchical(ae_small, variables = c(soc, term), by = trt,
                         denominator = adsl_small, id = id, include = term)
  expect_snapshot(filter_hierarchical(t2, n > 1, var = soc), error = TRUE)
  cnt <- tbl_hierarchical_count(ae_small, variables = c(soc, term), by = trt)
  expect_snapshot(filter_hierarchical(cnt, p > 0.5), error = TRUE)
  expect_snapshot(filter_hierarchical(trial, n > 1), error = TRUE)
})

test_that("filter_hierarchical() validates its input", {
  cnt <- tbl_hierarchical_count(ae_small, variables = c(soc, term), by = trt)
  expect_error(filter_hierarchical(cnt), "`filter` argument cannot be missing")
  expect_error(filter_hierarchical(tbl_summary(df_small, include = num), n > 1), "available for `tbl_hierarchical`", fixed = TRUE)
  expect_error(filter_hierarchical(tbl, nope > 1), "could not be evaluated")
})
