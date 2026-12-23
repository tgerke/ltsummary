tbl <- tbl_summary(trial, by = trt, include = c(age, grade, stage), missing = "no")

test_that("tbl_split_by_rows() splits after each selected variable", {
  s <- tbl_split_by_rows(tbl, variables = age)
  expect_s3_class(s, c("ltsummary_split", "tbl_split", "list"), exact = TRUE)
  expect_length(s, 2)
  expect_null(names(s))
  expect_equal(unique(s[[1]]$table_body$variable), "age")
  expect_equal(unique(s[[2]]$table_body$variable), c("grade", "stage"))
  expect_s3_class(s[[1]], class(tbl), exact = TRUE)
  expect_equal(names(s[[1]]), names(tbl))
  # splitting by the last variable only yields one table
  expect_length(tbl_split_by_rows(tbl, variables = stage), 1)
})

test_that("tbl_split_by_rows() splits after the given row numbers", {
  s <- tbl_split_by_rows(tbl, row_numbers = 2)
  expect_length(s, 2)
  expect_equal(nrow(s[[1]]$table_body), 2L)
  expect_equal(nrow(s[[2]]$table_body), nrow(tbl$table_body) - 2L)
  # the last row never starts a new table
  expect_length(tbl_split_by_rows(tbl, row_numbers = nrow(tbl$table_body)), 1)
})

test_that("tbl_split_by_rows() splits at each level of a body column", {
  s <- tbl_split_by_rows(tbl, variable_level = var_label)
  expect_length(s, 3)
  expect_equal(
    vapply(s, function(t) attr(t, "variable_level"), character(1)),
    c("Age", "Grade", "T Stage")
  )
})

test_that("tbl_split_by_columns() repeats the keys and appends unlisted columns", {
  visible <- function(t) t$table_styling$header$column[!t$table_styling$header$hide]
  s <- tbl_split_by_columns(tbl, groups = list("stat_1", "stat_2"))
  expect_equal(visible(s[[1]]), c("label", "stat_1"))
  expect_equal(visible(s[[2]]), c("label", "stat_2"))
  expect_message(
    s2 <- tbl_split_by_columns(tbl, groups = list("stat_1")),
    "added to the end of `groups`"
  )
  expect_length(s2, 2)
  expect_equal(visible(s2[[2]]), c("label", "stat_2"))
  # a hidden column named in a group stays hidden
  s3 <- suppressMessages(tbl_split_by_columns(tbl, groups = list(c("stat_1", "variable"))))
  expect_false("variable" %in% visible(s3[[1]]))
})

test_that("footnotes and caption land on the requested tables", {
  tbl_noted <- tbl |>
    modify_abbreviation("Q1 = first quartile") |>
    modify_source_note("a source note") |>
    modify_caption("the caption")
  s <- tbl_split_by_rows(tbl_noted, variables = age, footnotes = "first", caption = "last")
  html_1 <- format(s[[1]], assets = FALSE)
  html_2 <- format(s[[2]], assets = FALSE)
  expect_true(grepl("first quartile", html_1) && grepl("a source note", html_1))
  expect_false(grepl("first quartile", html_2) || grepl("a source note", html_2))
  expect_false(grepl("the caption", html_1))
  expect_true(grepl("the caption", html_2))
  # numbered reference footnotes stay in every table
  expect_true(grepl("Median (Q1, Q3)", html_1, fixed = TRUE))
  expect_true(grepl("Median (Q1, Q3)", html_2, fixed = TRUE))
  # the table_styling elements keep their names
  expect_equal(names(s[[1]]$table_styling), names(tbl_noted$table_styling))
})

test_that("chained splits flatten into a single list", {
  s <- tbl_split_by_rows(tbl, variables = age) |>
    tbl_split_by_columns(groups = list("stat_1", "stat_2"))
  expect_s3_class(s, c("ltsummary_split", "tbl_split", "list"), exact = TRUE)
  expect_length(s, 4)
})

test_that("a list of tables splits again by row number and by level", {
  labels <- function(s) lapply(s, function(t) t$table_body$label)
  levels <- function(s) vapply(s, function(t) attr(t, "variable_level") %||% NA_character_, character(1))
  s <- tbl_split_by_rows(tbl, variables = grade)
  # the row numbers count within each table
  expect_equal(labels(tbl_split_by_rows(s, row_numbers = 2)),
               list(c("Age", "Grade"), c("I", "II", "III"), c("T Stage", "T1"), c("T2", "T3", "T4")))
  by_level <- tbl_split_by_rows(s, variable_level = var_label)
  expect_equal(labels(by_level), list("Age", c("Grade", "I", "II", "III"), c("T Stage", "T1", "T2", "T3", "T4")))
  expect_equal(levels(by_level), c("Age", "Grade", "T Stage"))
  # a later split keeps the level, unless it splits by a level itself
  v <- tbl_split_by_rows(tbl, variable_level = var_label)
  expect_equal(levels(tbl_split_by_rows(v, row_numbers = 1)), c("Age", "Grade", "Grade", "T Stage", "T Stage"))
  expect_equal(levels(tbl_split_by_rows(v, variables = everything())), c("Age", "Grade", "T Stage"))
  expect_equal(levels(tbl_split_by_rows(v, variable_level = row_type)), c("label", "label", "level", "label", "level"))
  expect_snapshot(tbl_split_by_rows(s, row_numbers = 6), error = TRUE)
  expect_snapshot(tbl_split_by_rows(s), error = TRUE)
  expect_snapshot(tbl_split_by_rows(s, variables = grade, row_numbers = 1), error = TRUE)
})

test_that("the split object prints each table under its header", {
  s <- tbl_split_by_rows(tbl, variables = age)
  expect_snapshot(print(s, print_engine = "data.frame"))
  expect_snapshot(print(tbl_split_by_rows(tbl, variables = stage), print_engine = "data.frame"))
  expect_snapshot(
    print(tbl_split_by_rows(tbl, variable_level = var_label), print_engine = "data.frame")
  )
  out <- capture.output(ret <- suppressMessages(print(s, print_engine = "data.frame")))
  expect_identical(ret, s)
  expect_snapshot(snap_lt(s[[1]]))
})

test_that("knit_print renders every piece", {
  skip_if_not_installed("knitr")
  s <- tbl_split_by_rows(tbl, variables = age)
  k <- knitr::knit_print(s)
  expect_s3_class(k, "knit_asis")
  expect_true(grepl("Age", k) && grepl("Grade", k))
})

test_that("tbl_split_by_rows() and tbl_split_by_columns() validate their input", {
  expect_snapshot(tbl_split_by_rows(tbl), error = TRUE)
  expect_snapshot(tbl_split_by_rows(tbl, variables = age, row_numbers = 1), error = TRUE)
  expect_snapshot(tbl_split_by_rows(tbl, row_numbers = 99), error = TRUE)
  expect_snapshot(tbl_split_by_rows(tbl, row_numbers = 1.5), error = TRUE)
  expect_snapshot(tbl_split_by_rows(tbl, variable_level = c(variable, label)), error = TRUE)
  no_var <- modify_table_body(tbl, function(b) {
    b$variable <- NULL
    b
  })
  expect_snapshot(tbl_split_by_rows(no_var, variables = age), error = TRUE)
  expect_snapshot(tbl_split_by_columns(tbl), error = TRUE)
  expect_snapshot(tbl_split_by_columns(tbl, groups = list(1)), error = TRUE)
  expect_snapshot(tbl_split_by_columns(tbl, groups = list("nope")), error = TRUE)
})

test_that("a chained split forwards variables, and keys can be chosen", {
  # rows 1-3 are age and the first two grade rows, so both pieces hold grade
  s <- tbl_split_by_rows(tbl, row_numbers = 3)
  chained <- tbl_split_by_rows(s, variables = grade)
  expect_length(chained, 3)
  expect_equal(lapply(chained, function(t) unique(t$table_body$variable)), list(c("age", "grade"), "grade", "stage"))
  k <- tbl_split_by_columns(tbl, keys = label, groups = list("stat_1", "stat_2"))
  expect_equal(cols_to_show(k[[1]]), c("label", "stat_1"))
  expect_equal(cols_to_show(k[[2]]), c("label", "stat_2"))
})

test_that("the litedown and pkgdown print methods render every piece", {
  s <- tbl_split_by_rows(tbl, variables = age)
  p <- pkgdown_print.ltsummary_split(s)
  expect_s3_class(p, "html")
  expect_length(p, 1L)
  for (piece in s) {
    expect_true(grepl(as.character(pkgdown_print.ltsummary(piece)), p, fixed = TRUE))
  }
  expect_null(pkgdown_print.ltsummary_split(s, visible = FALSE))
  skip_if_not_installed("xfun")
  r <- record_print.ltsummary_split(s)
  expect_equal(r, do.call(c, lapply(s, function(piece) xfun::record_print(as_lt(piece)))))
})
