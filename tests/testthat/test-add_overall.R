tbl <- tbl_summary(trial, by = trt, include = c(age, grade, response))

test_that("add_overall() adds a stat_0 column matching an unstratified table", {
  x <- add_overall(tbl)
  # the contract: the overall column is exactly the unstratified table's cells
  unstrat <- tbl_summary(trial, include = c(age, grade, response))
  expect_equal(x$table_body$stat_0, unstrat$table_body$stat_0)
  # independent spot anchors: "60 (53, 68)" and "11" for age, "62 (31%)" for
  # grade I, "46 (24%)" and "7" for response (percent of 193 non-missing)
  expect_equal(
    x$table_body$stat_0[1],
    paste0(
      style_number(median(trial$age, na.rm = TRUE)), " (",
      paste(style_number(quantile(trial$age, c(0.25, 0.75), na.rm = TRUE, type = 2)), collapse = ", "), ")"
    )
  )
  expect_equal(x$table_body$stat_0[2], style_number(sum(is.na(trial$age))))
  expect_equal(
    x$table_body$stat_0[4],
    paste0(style_number(sum(trial$grade == "I")), " (", style_percent(mean(trial$grade == "I")), "%)")
  )
  expect_equal(
    x$table_body$stat_0[7],
    paste0(
      style_number(sum(trial$response, na.rm = TRUE)), " (",
      style_percent(mean(trial$response[!is.na(trial$response)])), "%)"
    )
  )
  expect_equal(x$table_body$stat_0[8], style_number(sum(is.na(trial$response))))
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
  expect_equal(x$table_body$stat_0[1], style_number(mean(trial$age, na.rm = TRUE), digits = 2)) # "60.72"
  # the stratified cells keep their own statistic: Drug A's "59 (51, 66)"
  age_a <- trial$age[trial$trt == "Drug A"]
  expect_equal(
    x$table_body$stat_1[1],
    paste0(
      style_number(median(age_a, na.rm = TRUE)), " (",
      paste(style_number(quantile(age_a, c(0.25, 0.75), na.rm = TRUE, type = 2)), collapse = ", "), ")"
    )
  )
  expect_equal(x$table_styling$header$label[x$table_styling$header$column == "stat_0"], "**All**, N = 200")
  y <- add_overall(tbl, statistic = ~"{N_nonmiss}")
  expect_equal(y$table_body$stat_0[1], style_number(sum(!is.na(trial$age)))) # "189"
})

test_that("add_overall() re-uses custom statistics and the sorted levels", {
  half <- function(v) mean(v) / 2
  x <- tbl_summary(trial, by = trt, include = c(age, grade), statistic = age ~ "{half}",
                   sort = grade ~ "frequency") |>
    add_overall()
  expect_equal(x$table_body$stat_0[1], style_number(mean(trial$age, na.rm = TRUE) / 2)) # "30"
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

test_that("add_overall() works on hierarchical tables", {
  ae_small <- data.frame(
    id = c(1L, 1L, 1L, 2L, 2L, 3L, 5L, 5L, 6L),
    trt = c("A", "A", "A", "A", "A", "A", "B", "B", "B"),
    soc = c("Nerv", "Nerv", "GI", "Nerv", "GI", "GI", "Nerv", "GI", "GI"),
    term = c("Head", "Head", "Naus", "Dizz", "Naus", "Vomi", "Head", "Naus", "Naus")
  )
  adsl_small <- data.frame(id = 1:8, trt = rep(c("A", "B"), each = 4))
  tbl <- tbl_hierarchical(ae_small, variables = c(soc, term), by = trt,
                          denominator = adsl_small, id = id, overall_row = TRUE)
  x <- add_overall(tbl)
  b <- x$table_body
  expect_equal(names(b)[names(b) %in% c("stat_0", "stat_1", "stat_2")],
               c("stat_0", "stat_1", "stat_2"))
  # the overall column counts distinct subjects across the whole data:
  # Naus is subjects 1, 2, 5, 6 of 8; Nerv is 1, 2, 5, rounded half away
  expect_equal(b$stat_0[b$label == "Naus"], "4 (50%)")
  expect_equal(b$stat_0[b$label == "Nerv"], "3 (38%)")
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "stat_0"], "**Overall**  \nN = 8")
  y <- add_overall(tbl, last = TRUE)
  expect_equal(names(y$table_body)[ncol(y$table_body)], "stat_0")
  # a statistic override touches only the overall column
  z <- add_overall(tbl, statistic = ~"{n}")
  expect_equal(z$table_body$stat_0[z$table_body$label == "Naus"], "4")
  expect_equal(z$table_body$stat_1, x$table_body$stat_1)
  expect_snapshot(snap_body(x))

  # a count table without a denominator gets the plain Overall header
  cnt <- tbl_hierarchical_count(ae_small, variables = c(soc, term), by = trt)
  xc <- add_overall(cnt)
  hc <- xc$table_styling$header
  expect_equal(hc$label[hc$column == "stat_0"], "**Overall**")
  expect_equal(xc$table_body$stat_0[xc$table_body$label == "Head"], "3")

  # no `by`: informs and returns the table unaltered
  noby <- tbl_hierarchical(ae_small, variables = c(soc, term),
                           denominator = adsl_small, id = id)
  expect_message(same <- add_overall(noby), "Returning table unaltered")
  expect_identical(same, noby)

  # a sorted table no longer matches the rebuilt overall rows
  expect_snapshot(add_overall(sort_hierarchical(tbl)), error = TRUE)
})

test_that("add_overall() forwards digits on hierarchical count tables", {
  ae <- data.frame(
    id = c(1L, 1L, 2L, 3L, 3L), trt = c("A", "A", "A", "B", "B"),
    soc = c("Nerv", "GI", "Nerv", "GI", "GI"), stringsAsFactors = FALSE
  )
  cnt <- tbl_hierarchical_count(ae, variables = soc, by = trt)
  x <- add_overall(cnt, digits = everything() ~ 1)
  b <- x$table_body
  # two Nerv events and three GI events over both arms, shown with one decimal
  expect_equal(b$stat_0[b$label == "Nerv"], "2.0")
  expect_equal(b$stat_0[b$label == "GI"], "3.0")
  expect_equal(b$stat_1[b$label == "Nerv"], "2")
  noby <- tbl_hierarchical_count(ae, variables = soc)
  expect_message(same <- add_overall(noby), "tbl_hierarchical_count\\(by\\)")
  expect_identical(same, noby)
})
