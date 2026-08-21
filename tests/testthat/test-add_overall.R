tbl <- tbl_summary(trial, by = trt, include = c(age, grade, response))

test_that("add_overall() adds a stat_0 column matching an unstratified table", {
  x <- add_overall(tbl)
  expect_equal(x$table_body$stat_0, c("60 (53, 68)", "11", NA, "62 (31%)", "83 (42%)", "55 (28%)", "46 (24%)", "7"))
  expect_equal(names(x$table_body), c("variable", "var_type", "var_label", "row_type", "label", "stat_0", "stat_1", "stat_2"))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "stat_0"], "**Overall**  \nN = 200")
  expect_false(h$hide[h$column == "stat_0"])
  expect_equal(h$modify_stat_level[h$column == "stat_0"], "Overall")
  expect_equal(h$modify_stat_n[h$column == "stat_0"], 200)
  expect_equal(x$table_styling$footnote_header$column, c("stat_1", "stat_2", "stat_0"))
  expect_equal(names(x$stats), c("tbl_summary", "add_overall"))
  expect_equal(names(x$call_list), c("tbl_summary", "add_overall"))
  expect_equal(cols_to_show(x), c("label", "stat_0", "stat_1", "stat_2"))
  expect_snapshot(snap_body(x))
})

test_that("add_overall() supports last, col_label, statistic and digits", {
  x <- add_overall(tbl, last = TRUE, col_label = "**All**, N = {N}",
                   statistic = list(all_continuous() ~ "{mean}"), digits = list(age ~ 2))
  expect_equal(names(x$table_body)[6:8], c("stat_1", "stat_2", "stat_0"))
  expect_equal(x$table_body$stat_0[1], "60.72")
  expect_equal(x$table_body$stat_1[1], "59 (51, 66)")
  expect_equal(x$table_styling$header$label[x$table_styling$header$column == "stat_0"], "**All**, N = 200")
  y <- add_overall(tbl, statistic = ~"{N_nonmiss}")
  expect_equal(y$table_body$stat_0[1], "189")
})

test_that("add_overall() re-uses custom statistics and the sorted levels", {
  half <- function(v) mean(v) / 2
  x <- tbl_summary(trial, by = trt, include = c(age, grade), statistic = age ~ "{half}",
                   sort = grade ~ "frequency") |>
    add_overall()
  expect_equal(x$table_body$stat_0[1], "30")
  expect_equal(x$table_body$label[x$table_body$variable == "grade" & x$table_body$row_type == "level"], c("II", "I", "III"))
})

test_that("add_overall() leaves an unstratified table alone and validates input", {
  x <- tbl_summary(trial, include = age)
  expect_snapshot(y <- add_overall(x))
  expect_identical(y, x)
  expect_snapshot(add_overall(tbl, last = "yes"), error = TRUE)
  expect_snapshot(add_overall(mtcars), error = TRUE)
  # the overall column is computed from x$inputs, so labels changed since
  # tbl_summary() cannot be matched
  relabelled <- modify_table_body(tbl, function(body) {
    body$var_label[body$variable == "age"] <- "Years"
    body$variable[body$variable == "age"] <- "years"
    body
  })
  expect_snapshot(add_overall(relabelled), error = TRUE)
})
