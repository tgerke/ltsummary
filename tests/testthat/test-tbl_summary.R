test_that("tbl_summary() computes known answers without a by variable", {
  x <- tbl_summary(df_small, include = c(num, cat, flag), type = num ~ "continuous")
  expect_s3_class(x, c("tbl_summary", "ltsummary"), exact = TRUE)
  b <- x$table_body
  expect_equal(b$row_type, c("label", "missing", "label", "level", "level", "label", "missing"))
  expect_equal(b$label, c("A number", "Unknown", "cat", "x", "y", "flag", "Unknown"))
  expect_equal(b$stat_0, c("3.0 (2.0, 10.0)", "1", NA, "3 (50%)", "3 (50%)", "3 (60%)", "1"))
  expect_equal(b$var_type, c("continuous", "continuous", rep("categorical", 3), "dichotomous", "dichotomous"))
  expect_equal(x$table_styling$header$label[x$table_styling$header$column == "stat_0"], "**N = 6**")
  expect_equal(cols_to_show(x), c("label", "stat_0"))
})

test_that("tbl_summary() computes known answers by group", {
  x <- tbl_summary(df_small, by = grp, include = c(num, cat, flag), type = num ~ "continuous")
  b <- x$table_body
  expect_equal(names(b), c("variable", "var_type", "var_label", "row_type", "label", "stat_1", "stat_2"))
  expect_equal(b$stat_1, c("2.0 (1.0, 3.0)", "0", NA, "2 (67%)", "1 (33%)", "2 (67%)", "0"))
  expect_equal(b$stat_2, c("15.0 (10.0, 20.0)", "1", NA, "1 (33%)", "2 (67%)", "1 (50%)", "1"))
  h <- x$table_styling$header
  expect_equal(h$label[h$column %in% c("stat_1", "stat_2")], c("**a**  \nN = 3", "**b**  \nN = 3"))
  expect_equal(h$modify_stat_level[h$column %in% c("stat_1", "stat_2")], c("a", "b"))
  expect_equal(h$modify_stat_n[h$column %in% c("stat_1", "stat_2")], c(3, 3))
  expect_equal(unique(h$modify_stat_N), 6)
  expect_equal(x$df_by$by_chr, c("a", "b"))
  expect_equal(x$inputs$by, "grp")
  expect_equal(x$inputs$include, c("num", "cat", "flag"))
  expect_equal(names(x$call_list), "tbl_summary")
})

test_that("percent = 'row' and 'cell' change the denominator", {
  row <- tbl_summary(df_small, by = grp, include = cat, percent = "row")$table_body
  expect_equal(row$stat_1[row$row_type == "level"], c("2 (67%)", "1 (33%)"))
  expect_equal(row$stat_2[row$row_type == "level"], c("1 (33%)", "2 (67%)"))
  cell <- tbl_summary(df_small, by = grp, include = cat, percent = "cell")$table_body
  expect_equal(cell$stat_1[cell$row_type == "level"], c("2 (33%)", "1 (17%)"))
  expect_equal(cell$stat_2[cell$row_type == "level"], c("1 (17%)", "2 (33%)"))
})

test_that("missing rows follow the missing argument", {
  expect_equal(tbl_summary(df_small, include = c(num, cat), missing = "no", type = num ~ "continuous")$table_body$row_type, c("label", "label", "level", "level"))
  always <- tbl_summary(df_small, include = c(num, cat), missing = "always", missing_text = "Missing",
                        missing_stat = "{N_miss} ({p_miss}%)", type = num ~ "continuous")$table_body
  expect_equal(always$label[always$row_type == "missing"], c("Missing", "Missing"))
  expect_equal(always$stat_0[always$row_type == "missing"], c("1 (17%)", "0 (0%)"))
  per_var <- tbl_summary(df_small, include = c(num, flag), missing = list(num ~ "no", flag ~ "always"),
                         type = num ~ "continuous")$table_body
  expect_equal(per_var$row_type, c("label", "label", "missing"))
})

test_that("statistics, digits, labels, and sort can be set per variable", {
  x <- tbl_summary(
    df_small,
    include = c(num, cat),
    statistic = list(num ~ "{mean} ({sd}) [{min}, {max}] n={N_nonmiss}", cat ~ "{n} / {N}"),
    digits = list(num ~ c(2, 1, 0, 0)),
    label = list(num ~ "Number", cat = "Category"),
    sort = cat ~ "frequency",
    type = num ~ "continuous"
  )
  b <- x$table_body
  expect_equal(b$stat_0[1], "7.20 (8.0) [1, 20] n=5.00")
  expect_equal(b$label, c("Number", "Unknown", "Category", "x", "y"))
  expect_equal(b$stat_0[b$row_type == "level"], c("3 / 6", "3 / 6"))
  expect_equal(x$table_styling$footnote_header$footnote[1], "Mean (SD) [Min, Max] n=N Non-missing; n / N")
  y <- tbl_summary(trial, include = c(grade, stage), sort = all_categorical() ~ "frequency")$table_body
  expect_equal(y$label[y$variable == "grade" & y$row_type == "level"], c("II", "I", "III"))
})

test_that("type and value overrides work", {
  x <- tbl_summary(trial, include = c(age, grade, response),
                   type = list(age ~ "categorical", response ~ "categorical"), value = list(grade ~ "III"))
  b <- x$table_body
  expect_equal(b$var_type[b$variable == "age"][1], "categorical")
  expect_equal(b$row_type[b$variable == "grade"], "label")
  expect_equal(b$stat_0[b$variable == "grade"], "55 (28%)")
  expect_equal(b$label[b$variable == "response"], c("Tumor Response", "0", "1", "Unknown"))
  z <- tbl_summary(trial, include = death, value = list(death ~ 0))$table_body
  expect_equal(z$stat_0, "107 (54%)")
})

test_that("continuous2 variables get one row per statistic", {
  x <- tbl_summary(df_small, include = num, type = num ~ "continuous2",
                   statistic = num ~ c("{median} ({p25}, {p75})", "{min}, {max}"), missing = "no")
  b <- x$table_body
  expect_equal(b$row_type, c("label", "level", "level"))
  expect_equal(b$label, c("A number", "Median (Q1, Q3)", "Min, Max"))
  expect_equal(b$stat_0, c(NA, "3.0 (2.0, 10.0)", "1.0, 20.0"))
  expect_equal(nrow(x$table_styling$footnote_header), 0L)
  expect_equal(x$table_styling$indent$n_spaces, 4L)
})

test_that("custom functions and percentiles are available as statistics", {
  range_fn <- function(v) max(v) - min(v)
  x <- tbl_summary(df_small, include = num, statistic = num ~ "{range_fn} | {p10} | {sum} | {stats::mad}",
                   digits = num ~ 1, missing = "no", type = num ~ "continuous")
  expect_equal(x$table_body$stat_0, "19.0 | 1.0 | 36.0 | 3.0")
  expect_equal(x$table_styling$footnote_header$footnote[1], "range_fn | 10% Centile | Sum | stats::mad")
  # var(1, 2, 3, 10, 20) = 254.8 / 4 = 63.7
  y <- tbl_summary(df_small, include = num, statistic = num ~ "{var}", digits = num ~ 1, missing = "no", type = num ~ "continuous")
  expect_equal(y$table_body$stat_0, "63.7")
  expect_equal(y$table_styling$footnote_header$footnote[1], "Variance")
})

test_that("by levels keep factor order, unused levels, and handle NA", {
  d <- df_small
  d$grp <- factor(d$grp, levels = c("b", "a", "z"))
  x <- tbl_summary(d, by = grp, include = num, missing = "no", type = num ~ "continuous")
  expect_equal(x$df_by$by_chr, c("b", "a", "z"))
  expect_equal(x$table_body$stat_3, "NA (NA, NA)")
  expect_equal(x$table_styling$header$label[x$table_styling$header$column == "stat_3"], "**z**  \nN = 0")
  d$grp[1] <- NA
  expect_snapshot(y <- tbl_summary(d, by = grp, include = num, missing = "no", type = num ~ "continuous"))
  expect_equal(y$df_by$n, c(3L, 2L, 0L))
  expect_equal(y$inputs$data$grp, factor(c("a", "a", "b", "b", "b"), levels = c("b", "a", "z")))
  expect_equal(attr(y$inputs$data$num, "label"), "A number")
  z <- tbl_summary(data.frame(g = c(2, 10, 2), v = c(1, 2, 3)), by = g, include = v)
  expect_equal(z$df_by$by_chr, c("2", "10"))
})

test_that("variables of unusual classes are handled", {
  d <- data.frame(
    dt = as.Date("2024-01-01") + c(1, 5, 9, 30), k = c(1L, 5L, 9L, 30L), one_level = factor("a"),
    ch = c("a", "null", "a", "b"), stringsAsFactors = FALSE
  )
  # type-2 quantiles are not defined for dates; the failure is reported, as in gtsummary
  expect_snapshot(x <- tbl_summary(d, type = list(k ~ "continuous", dt ~ "continuous")))
  b <- x$table_body
  expect_equal(b$stat_0[b$variable == "dt"], "2024-01-08 (NA, NA)")
  expect_equal(b$stat_0[b$variable == "k"], "7 (3, 20)")
  expect_equal(b$stat_0[b$variable == "one_level"], c(NA, "4 (100%)"))
  expect_equal(b$label[b$variable == "ch"], c("ch", "a", "b", "null"))
  y <- tbl_summary(d, include = dt, type = dt ~ "continuous", statistic = dt ~ "{min} to {max}")
  expect_equal(y$table_body$stat_0, "2024-01-02 to 2024-01-31")
  all_na <- tbl_summary(data.frame(x = NA_real_, y = c(NA, NA)), include = c(x, y))$table_body
  expect_equal(all_na$stat_0, c("NA (NA, NA)", "2", "0 (NA%)", "2"))
  all_na_cont <- tbl_summary(data.frame(x = c(NA_real_, NA_real_)), type = x ~ "continuous", missing = "no")
  expect_equal(all_na_cont$table_body$stat_0, "NA (NA, NA)")
  # a class with no summary rule of its own is tabulated
  cplx <- tbl_summary(data.frame(z = complex(real = 1:3, imaginary = 0)), include = z)$table_body
  expect_equal(cplx$label, c("z", "1+0i", "2+0i", "3+0i"))
  expect_equal(cplx$stat_0[-1], rep("1 (33%)", 3))
  expect_snapshot(w <- tbl_summary(data.frame(x = NA_real_), statistic = x ~ "{min}"))
})

test_that("tbl_summary() accepts strings, external vectors and negative selections", {
  vars <- c("age", "grade")
  expect_equal(unique(tbl_summary(trial, include = all_of(vars))$table_body$variable), vars)
  expect_equal(unique(tbl_summary(trial, include = vars)$table_body$variable), vars)
  expect_equal(unique(tbl_summary(trial, by = "trt", include = -c(death, ttdeath, marker, stage, response))$table_body$variable), c("age", "grade"))
  expect_equal(tbl_summary(trial, by = trt, include = c(trt, age))$inputs$include, "age")
  expect_s3_class(tbl_summary(trial, include = c(age, grade), by = NULL), "tbl_summary")
})

test_that("non-syntactic column names work throughout", {
  d <- data.frame(
    `my var` = c(1, 2, 3, 10, NA), `2020` = c("a", "a", "b", "b", "b"), `x&y` = c("p", "p", "q", "q", "q"),
    check.names = FALSE
  )
  x <- tbl_summary(d, by = `2020`, include = c(`my var`, `x&y`), type = `my var` ~ "continuous",
                   label = list(`my var` ~ "My variable"), statistic = list(`x&y` ~ "{n}/{N}"))
  b <- x$table_body
  expect_equal(unique(b$variable), c("my var", "x&y"))
  expect_equal(b$label, c("My variable", "Unknown", "x&y", "p", "q"))
  expect_equal(b$stat_1, c("1.50 (1.00, 2.00)", "0", NA, "2/2", "0/2"))
  expect_equal(b$stat_2, c("6.50 (3.00, 10.00)", "1", NA, "0/3", "3/3"))
  expect_equal(x$table_styling$header$label[x$table_styling$header$column == "stat_1"], "**a**  \nN = 2")
  y <- tbl_summary(d, include = "my var", by = "2020", type = list("my var" = "continuous"))
  expect_equal(y$table_body$stat_1[1], "1.50 (1.00, 2.00)")
  merged <- modify_column_merge(x, pattern = "{stat_1} / {stat_2}", rows = row_type != "label") |>
    modify_header(stat_1 = "**{level} & b**")
  expect_equal(as.data.frame(merged, col_labels = FALSE)$stat_1, c("1.50 (1.00, 2.00)", "0 / 1", NA, "2/2 / 0/3", "0/2 / 3/3"))
  expect_equal(names(as.data.frame(merged))[2], "**a & b**")
  expect_equal(add_n(x)$table_body$n[1], "4")
})

test_that("a by variable with a single level gives one column and no test", {
  d <- data.frame(g = rep("only", 5), v = c(1, 2, 3, 4, 5), f = c("u", "u", "v", "v", "v"))
  x <- tbl_summary(d, by = g, type = v ~ "continuous")
  expect_equal(cols_to_show(x), c("label", "stat_1"))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "stat_1"], "**only**  \nN = 5")
  expect_equal(h$modify_stat_p[h$column == "stat_1"], 1)
  expect_equal(x$table_body$stat_1, c("3.00 (2.00, 4.00)", NA, "2 (40%)", "3 (60%)"))
  expect_snapshot(y <- add_p(x))
  expect_true(all(is.na(y$table_body$p.value)))
})

test_that("tbl_summary() styling defaults match gtsummary", {
  x <- tbl_summary(trial, by = trt, include = c(age, grade))
  expect_equal(x$table_styling$header$label[x$table_styling$header$column == "label"], "**Characteristic**")
  expect_equal(x$table_styling$header$align[x$table_styling$header$column == "label"], "left")
  expect_equal(x$table_styling$footnote_header$footnote, rep("Median (Q1, Q3); n (%)", 2))
  f <- finalize_styling(x)
  expect_equal(f$indent$row_numbers[[1]], which(x$table_body$row_type != "label"))
  expect_snapshot(snap_body(x))
  expect_snapshot(snap_body(tbl_summary(trial, by = grade, include = c(marker, response, ttdeath), missing = "no")))
})

test_that("tbl_summary() validates its arguments", {
  expect_snapshot(tbl_summary(1), error = TRUE)
  expect_snapshot(tbl_summary(trial[0, ]), error = TRUE)
  expect_snapshot(tbl_summary(trial, by = c(trt, grade)), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = nope), error = TRUE)
  expect_snapshot(tbl_summary(trial, by = trt, include = trt), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = age, statistic = age ~ "{N} ({mean})"), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = grade, statistic = grade ~ "{mean}"), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = age, statistic = age ~ c("{mean}", "{sd}")), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = age, type = age ~ "count"), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = grade, type = grade ~ "continuous"), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = age, label = age ~ 1), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = grade, sort = grade ~ "descending"), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = grade, missing = grade ~ "sometimes"), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = grade, missing = "sometimes"), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = age, missing_stat = "{n}"), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = age, percent = "all"), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = age, percent = data.frame()), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = grade, value = grade ~ "IV"), error = TRUE)
  expect_snapshot(tbl_summary(trial, include = age, digits = age ~ "two"), error = TRUE)
  d <- trial
  d$grade <- addNA(d$grade)
  expect_snapshot(tbl_summary(d, include = grade), error = TRUE)
  d <- trial
  d$lst <- replicate(nrow(d), list(1), simplify = FALSE)
  expect_snapshot(tbl_summary(d, include = lst), error = TRUE)
  d <- trial
  d$hv <- structure(d$response, class = c("haven_labelled", "vctrs_vctr", "integer"))
  expect_snapshot(tbl_summary(d, include = hv), error = TRUE)
})
