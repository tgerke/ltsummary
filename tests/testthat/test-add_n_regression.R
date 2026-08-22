used <- trial[complete.cases(trial[c("age", "marker", "grade")]), ]
m <- lm(age ~ marker + grade, used)

test_that("add_n() on a regression table reports observations on label and level rows", {
  x <- add_n(tbl_regression(m))
  b <- x$table_body
  expect_equal(names(b)[match("stat_n", names(b)) - 1], "label")
  expect_equal(b$stat_n, c(nrow(used), nrow(used), NA, NA, NA))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "stat_n"], "**N**")
  expect_false(h$hide[h$column == "stat_n"])
  expect_equal(cols_to_show(x), c("label", "stat_n", "estimate", "conf.low", "p.value"))
  expect_equal(names(x$call_list), c("tbl_regression", "add_n"))
  by_level <- add_n(tbl_regression(m), location = "level")
  expect_equal(by_level$table_body$stat_n, c(nrow(used), NA, unname(table(used$grade))))
  both <- add_n(tbl_regression(m), location = c("label", "level"))
  expect_equal(both$table_body$stat_n, c(nrow(used), nrow(used), unname(table(used$grade))))
  expect_snapshot(snap_body(both))
  expect_snapshot(add_n(tbl_regression(m), location = "column"), error = TRUE)
})
