tbl <- tbl_summary(trial, by = trt, include = c(age, grade, response))
n_age <- sum(!is.na(trial$age)) # 189
n_grade <- sum(!is.na(trial$grade)) # 200
n_response <- sum(!is.na(trial$response)) # 193

test_that("add_n() adds the number of non-missing observations", {
  x <- add_n(tbl)
  expect_equal(names(x$table_body), c("variable", "var_type", "var_label", "row_type", "label", "n", "stat_1", "stat_2"))
  expect_equal(x$table_body$n, c(style_number(n_age), NA, style_number(n_grade), NA, NA, NA, style_number(n_response), NA))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "n"], "**N**")
  expect_false(h$hide[h$column == "n"])
  expect_equal(h$modify_stat_N[h$column == "n"], 200)
  expect_equal(nrow(x$table_styling$footnote_header), 2L)
  expect_equal(names(x$stats), c("tbl_summary", "add_n"))
  expect_equal(names(x$call_list), c("tbl_summary", "add_n"))
  expect_snapshot(snap_body(x))
})

test_that("add_n() supports custom statistics, aliases, footnotes and placement", {
  x <- add_n(tbl, statistic = "{N_nonmiss} / {N_obs} ({p_miss}%)", col_label = "**Obs**", footnote = TRUE, last = TRUE)
  expect_equal(names(x$table_body)[8], "n")
  # "189 / 200 (5.5%)"
  expect_equal(
    x$table_body$n[1],
    paste0(style_number(n_age), " / ", style_number(nrow(trial)), " (", style_percent(mean(is.na(trial$age))), "%)")
  )
  expect_equal(x$table_styling$header$label[x$table_styling$header$column == "n"], "**Obs**")
  expect_equal(x$table_styling$footnote_header$footnote[3], "N Non-missing / No. obs. (% Missing%)")
  y <- add_n(tbl, statistic = "{n} of {N} ({p}%); {n_miss} missing")
  # "189 of 200 (95%); 11 missing"
  expect_equal(
    y$table_body$n[1],
    paste0(
      style_number(n_age), " of ", style_number(nrow(trial)), " (",
      style_percent(mean(!is.na(trial$age))), "%); ", style_number(sum(is.na(trial$age))), " missing"
    )
  )
  z <- add_n(add_overall(tbl))
  expect_equal(z$table_body$n[1], style_number(n_age))
})

test_that("add_n() validates its input", {
  expect_snapshot(add_n(tbl, statistic = "N_nonmiss"), error = TRUE)
  expect_snapshot(add_n(tbl, statistic = "{mean}"), error = TRUE)
  expect_snapshot(add_n(tbl, footnote = NA), error = TRUE)
  expect_snapshot(add_n(mtcars), error = TRUE)
})
