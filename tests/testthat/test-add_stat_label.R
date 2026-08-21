tbl <- tbl_summary(trial, by = trt, include = c(age, grade, response))

test_that("add_stat_label() appends labels to the variable label by default", {
  x <- add_stat_label(tbl)
  expect_equal(
    x$table_body$stat_label,
    c("Median (Q1, Q3)", NA, "n (%)", NA, NA, NA, "n (%)", NA)
  )
  expect_true(x$table_styling$header$hide[x$table_styling$header$column == "stat_label"])
  df <- as.data.frame(x, col_labels = FALSE)
  expect_equal(names(df), c("label", "stat_1", "stat_2"))
  expect_equal(df$label, c("Age, Median (Q1, Q3)", "Unknown", "Grade, n (%)", "I", "II", "III", "Tumor Response, n (%)", "Unknown"))
  expect_equal(nrow(finalize_styling(x)$footnote_header), 0L)
  expect_equal(names(x$call_list), c("tbl_summary", "add_stat_label"))
  expect_snapshot(snap_body(x))
})

test_that("add_stat_label(location = 'column') adds a visible column", {
  x <- add_stat_label(tbl, location = "column", label = list(age ~ "Med (IQR)"))
  df <- as.data.frame(x, col_labels = FALSE)
  expect_equal(names(df), c("label", "stat_label", "stat_1", "stat_2"))
  expect_equal(df$stat_label, c("Med (IQR)", "n", NA, "n (%)", "n (%)", "n (%)", "n (%)", "n"))
  expect_equal(x$table_styling$header$label[x$table_styling$header$column == "stat_label"], "**Statistic**")
  y <- tbl_summary(trial, include = age, missing_stat = "{N_miss} ({p_miss}%)") |>
    add_stat_label(location = "column")
  expect_equal(y$table_body$stat_label, c("Median (Q1, Q3)", "n (p%)"))
})

test_that("add_stat_label() blanks a label given as NA_character_, as gtsummary does", {
  # gtsummary 2.5.1: tbl_summary(trial, include = c(age, grade)) |> add_stat_label(label = grade ~ NA_character_)
  # gives labels "Age, Median (Q1, Q3)", "Unknown", "Grade", "I", "II", "III"
  x <- tbl_summary(trial, include = c(age, grade)) |> add_stat_label(label = grade ~ NA_character_)
  expect_equal(
    as.data.frame(x, col_labels = FALSE)$label,
    c("Age, Median (Q1, Q3)", "Unknown", "Grade", "I", "II", "III")
  )
  y <- tbl_summary(trial, include = c(age, grade)) |>
    add_stat_label(location = "column", label = grade ~ NA_character_)
  expect_equal(y$table_body$stat_label, c("Median (Q1, Q3)", "n", NA, NA, NA, NA))
})

test_that("add_stat_label() handles continuous2 variables and custom statistics", {
  x <- tbl_summary(trial, include = c(age, marker), type = all_continuous() ~ "continuous2",
                   statistic = all_continuous() ~ c("{median} ({p25}, {p75})", "{min}, {max}"), missing = "no") |>
    add_stat_label(label = list(age ~ c("Med (IQR)", "Range")))
  expect_equal(x$table_body$label, c("Age", "Med (IQR)", "Range", "Marker Level (ng/mL)", "Median (Q1, Q3)", "Min, Max"))
  expect_true(all(is.na(x$table_body$stat_label)))
  half <- function(v) mean(v) / 2
  y <- tbl_summary(trial, include = age, statistic = age ~ "{half} ({p10}%)") |> add_stat_label()
  expect_equal(y$table_body$stat_label[1], "half (10% Centile%)")
})

test_that("add_stat_label() is applied once and validates labels", {
  x <- add_stat_label(tbl)
  expect_snapshot(y <- add_stat_label(x))
  expect_identical(y, x)
  expect_snapshot(add_stat_label(tbl, label = list(age ~ 1)), error = TRUE)
  expect_snapshot(add_stat_label(tbl, location = "footnote"), error = TRUE)
  cont2 <- tbl_summary(trial, include = age, type = age ~ "continuous2",
                       statistic = age ~ c("{median}", "{mean}"))
  expect_snapshot(add_stat_label(cont2, label = list(age ~ "one label")), error = TRUE)
})
