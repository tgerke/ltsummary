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
  expect_equal(y$table_body$stat_label, c("Median (Q1, Q3)", "n (%)"))
  missing_label <- function(missing_stat) {
    tbl_summary(trial, include = age, missing_stat = missing_stat) |>
      add_stat_label(location = "column") |>
      (\(x) x$table_body$stat_label[2])()
  }
  expect_equal(missing_label("{p_miss}"), "%")
  expect_equal(missing_label("{N_nonmiss} of {N_obs} ({p_nonmiss}%)"), "N - n of N (1 - p)")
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

test_that("a named label updates single lines of a continuous2 variable", {
  cont2 <- tbl_summary(trial, include = c(age, marker), type = all_continuous() ~ "continuous2",
                       statistic = all_continuous() ~ c("{median} ({p25}, {p75})", "{min} - {max}", "{mean} ({sd})"), missing = "no")
  lines <- function(label) {
    body <- add_stat_label(cont2, label = label)$table_body
    split(body$label, body$variable)[c("age", "marker")] |> lapply(function(x) x[-1])
  }
  default <- c("Median (Q1, Q3)", "Min - Max", "Mean (SD)")
  # by the label shown, by the statistic string, and by one of each
  expect_equal(lines(age ~ c("Min - Max" = "Range")), list(age = c("Median (Q1, Q3)", "Range", "Mean (SD)"), marker = default))
  expect_equal(lines(age ~ c("{min} - {max}" = "Range")), list(age = c("Median (Q1, Q3)", "Range", "Mean (SD)"), marker = default))
  expect_equal(lines(age ~ c("Mean (SD)" = "Average", "{median} ({p25}, {p75})" = "IQR"))$age, c("IQR", "Min - Max", "Average"))
  # a full-length vector follows its names, not its order, and a new label
  # that equals another line's old one is not replaced again
  expect_equal(lines(age ~ c("Mean (SD)" = "Min - Max", "Min - Max" = "Median (Q1, Q3)", "Median (Q1, Q3)" = "Mean (SD)"))$age,
               c("Mean (SD)", "Median (Q1, Q3)", "Min - Max"))
  # the statistic string works whatever the language of the labels
  french <- with_ltsummary_theme(
    theme_ltsummary_language("fr", set_theme = FALSE),
    tbl_summary(trial, include = age, type = age ~ "continuous2", statistic = age ~ c("{mean} ({sd})", "{median}"), missing = "no")
  )
  expect_equal(add_stat_label(french, label = age ~ c("{median}" = "Milieu"))$table_body$label[3], "Milieu")
  expect_snapshot(add_stat_label(cont2, label = age ~ c("Range" = "Min - Max")), error = TRUE)
  expect_snapshot(add_stat_label(cont2, label = age ~ c(a = "IQR", b = "Range", c = "Mean")), error = TRUE)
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
