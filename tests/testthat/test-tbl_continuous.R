# num by cat (type-2 quantiles):
#   cat x: 1, 3, NA -> 2.0 (1.0, 3.0); cat y: 2, 10, 20 -> 10.0 (2.0, 20.0)
# num by cat within grp:
#   a/x: 1, 3 -> 2.0 (1.0, 3.0); a/y: 2 -> 2.0 (2.0, 2.0)
#   b/x: NA -> NA (NA, NA);      b/y: 10, 20 -> 15.0 (10.0, 20.0)
test_that("tbl_continuous() computes known answers without a by variable", {
  x <- tbl_continuous(df_small, variable = num, include = cat)
  expect_s3_class(x, c("tbl_continuous", "ltsummary"), exact = TRUE)
  b <- x$table_body
  expect_equal(b$row_type, c("label", "level", "level"))
  expect_equal(b$label, c("cat", "x", "y"))
  expect_equal(b$stat_0, c(NA, "2.0 (1.0, 3.0)", "10.0 (2.0, 20.0)"))
  expect_equal(b$var_type, rep("categorical", 3))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "stat_0"], "**N = 6**")
  fh <- x$table_styling$footnote_header
  expect_equal(fh$footnote[fh$column == "stat_0"], "A number: Median (Q1, Q3)")
  expect_equal(cols_to_show(x), c("label", "stat_0"))
  expect_equal(x$inputs$variable, "num")
  expect_equal(x$inputs$include, "cat")
  expect_equal(names(x$call_list), "tbl_continuous")
})

test_that("tbl_continuous() computes known answers by group", {
  x <- tbl_continuous(df_small, variable = num, by = grp, include = cat)
  b <- x$table_body
  expect_equal(names(b), c("variable", "var_type", "var_label", "row_type", "label", "stat_1", "stat_2"))
  expect_equal(b$stat_1, c(NA, "2.0 (1.0, 3.0)", "2.0 (2.0, 2.0)"))
  expect_equal(b$stat_2, c(NA, "NA (NA, NA)", "15.0 (10.0, 20.0)"))
  h <- x$table_styling$header
  expect_equal(h$label[h$column %in% c("stat_1", "stat_2")], c("**a**  \nN = 3", "**b**  \nN = 3"))
  expect_equal(x$df_by$by_chr, c("a", "b"))
  expect_equal(x$inputs$by, "grp")
})

test_that("statistic, digits, label and value can be set per variable", {
  x <- tbl_continuous(
    df_small,
    variable = num,
    include = c(cat, flag),
    statistic = list(cat = "{mean} ({sd})", flag = "{median}"),
    digits = list(cat = c(2, 3)),
    label = list(num = "NUM", cat = "CAT")
  )
  b <- x$table_body
  # cat x: mean(1, 3) = 2, sd = sqrt(2); cat y: mean(2, 10, 20), sd
  expect_equal(b$label[b$row_type == "label"], c("CAT", "flag"))
  expect_equal(b$stat_0[b$variable == "cat"], c(NA, "2.00 (1.414)", "10.67 (9.018)"))
  # flag FALSE: 2, NA -> median 2.0; flag TRUE: 1, 3, 10 -> median 3.0
  expect_equal(b$stat_0[b$variable == "flag"], c(NA, "2.0", "3.0"))
  fh <- x$table_styling$footnote_header
  expect_equal(fh$footnote[fh$column == "stat_0"], "NUM: Mean (SD); Median")

  # `value` collapses the variable to one row holding that level's statistics
  v <- tbl_continuous(df_small, variable = num, by = grp, include = cat, value = list(cat = "y"))
  expect_equal(v$table_body$row_type, "label")
  expect_equal(v$table_body$var_type, "dichotomous")
  expect_equal(v$table_body$stat_1, "2.0 (2.0, 2.0)")
  expect_equal(v$table_body$stat_2, "15.0 (10.0, 20.0)")
})

test_that("missing statistics count the continuous variable within the cell", {
  x <- tbl_continuous(df_small, variable = num, by = grp, include = cat,
                      statistic = ~"{N_obs}; {N_miss}; {N_nonmiss}")
  b <- x$table_body
  # b/x holds one row whose num is missing; b/y holds two observed nums
  expect_equal(b$stat_2[b$row_type == "level"], c("1; 1; 0", "2; 0; 2"))
  expect_equal(b$stat_1[b$row_type == "level"], c("2; 0; 2", "1; 0; 1"))
})

test_that("unused factor levels keep a row of NA cells", {
  df <- df_small
  df$cat <- factor(df$cat, levels = c("x", "y", "z"))
  x <- suppressMessages(tbl_continuous(df, variable = num, include = cat))
  b <- x$table_body
  expect_equal(b$label, c("cat", "x", "y", "z"))
  expect_equal(b$stat_0[b$label == "z"], "NA (NA, NA)")
})

test_that("missing by rows are dropped with a message", {
  df <- df_small
  df$grp[1] <- NA
  expect_message(
    x <- tbl_continuous(df, variable = num, by = grp, include = cat),
    "1 missing row in the \"grp\" column has been removed."
  )
  expect_equal(x$df_by$n, c(2, 3))
})

test_that("add_p() picks the observed gtsummary defaults", {
  # no by, two observed values of cat -> wilcox.test of num across cat
  x <- suppressWarnings(add_p(tbl_continuous(df_small, variable = num, include = cat)))
  expect_equal(x$table_body$test_name[1], "wilcox.test")
  expected <- suppressWarnings(
    stats::wilcox.test(as.numeric(df_small$num) ~ as.factor(df_small$cat), conf.int = TRUE)
  )
  expect_equal(x$table_body$p.value[1], expected$p.value)

  # flag has values TRUE, FALSE and NA: a missing value counts as a level, so
  # three levels -> kruskal.test (gtsummary counts with unique(), not na.omit())
  y <- add_p(tbl_continuous(df_small, variable = num, include = flag))
  expect_equal(y$table_body$test_name[1], "kruskal.test")
  expect_equal(
    y$table_body$p.value[1],
    stats::kruskal.test(as.numeric(df_small$num), as.factor(df_small$flag))$p.value
  )

  # with by -> the omnibus F-test of lm(num ~ cat + grp)
  z <- add_p(tbl_continuous(df_small, variable = num, by = grp, include = cat))
  expect_equal(z$table_body$test_name[1], "anova_2way")
  f <- summary(stats::lm(num ~ factor(cat) + factor(grp), df_small))$fstatistic
  expect_equal(z$table_body$p.value[1], unname(stats::pf(f[1], f[2], f[3], lower.tail = FALSE)))
  expect_equal(z$table_body$statistic[1], unname(f[1]))
  fh <- z$table_styling$footnote_header
  expect_equal(fh$footnote[fh$column == "p.value"], "Two-way ANOVA")
})

test_that("add_p() swapped tests error with a by variable, keeping the test name", {
  x <- tbl_continuous(df_small, variable = num, by = grp, include = cat)
  expect_snapshot(y <- add_p(x, test = ~"t.test"))
  expect_equal(y$table_body$test_name[1], "t.test")
  expect_equal(y$table_body$p.value[1], NA_real_)
})

test_that("add_p() accepts test.args, base functions and custom functions", {
  x <- tbl_continuous(df_small, variable = num, include = cat)
  eq <- add_p(x, test = ~"t.test", test.args = list(cat = list(var.equal = TRUE)))
  expect_equal(
    eq$table_body$p.value[1],
    stats::t.test(df_small$num ~ as.factor(df_small$cat), var.equal = TRUE)$p.value
  )
  base_fn <- suppressWarnings(add_p(x, test = ~stats::wilcox.test))
  expect_equal(base_fn$table_body$test_name[1], "wilcox.test")

  # custom functions receive the include variable as `variable` and the
  # summarized variable as `continuous_variable`
  roles_ok <- function(data, variable, by, continuous_variable, ...) {
    list(p.value = as.numeric(identical(variable, "cat") && identical(continuous_variable, "num")))
  }
  custom <- add_p(x, test = list(cat = roles_ok))
  expect_equal(custom$table_body$p.value[1], 1)
  expect_equal(custom$table_body$test_name[1], NA_character_)
})

test_that("add_p() has no default with `group`", {
  x <- tbl_continuous(df_small, variable = num, by = grp, include = cat)
  expect_snapshot(add_p(x, group = flag), error = TRUE)
})

test_that("add_overall() adds the unstratified column", {
  x <- tbl_continuous(df_small, variable = num, by = grp, include = cat)
  y <- add_overall(x)
  expect_equal(names(y$table_body), c("variable", "var_type", "var_label", "row_type", "label", "stat_0", "stat_1", "stat_2"))
  expect_equal(y$table_body$stat_0, c(NA, "2.0 (1.0, 3.0)", "10.0 (2.0, 20.0)"))
  h <- y$table_styling$header
  expect_equal(h$label[h$column == "stat_0"], "**Overall**  \nN = 6")

  z <- add_overall(x, last = TRUE, statistic = ~"{mean}", digits = ~1)
  expect_equal(names(z$table_body), c("variable", "var_type", "var_label", "row_type", "label", "stat_1", "stat_2", "stat_0"))
  expect_equal(z$table_body$stat_0, c(NA, "2.0", "10.7"))

  no_by <- tbl_continuous(df_small, variable = num, include = cat)
  expect_message(same <- add_overall(no_by), "not\\s+stratified with `tbl_continuous\\(by\\)`")
  expect_identical(same$table_body, no_by$table_body)
})

test_that("inline_text() selects cells, by levels, patterns and p-values", {
  x <- add_p(tbl_continuous(df_small, variable = num, by = grp, include = cat))
  expect_equal(inline_text(x, variable = cat, level = "y", column = "a"), "2.0 (2.0, 2.0)")
  expect_equal(inline_text(x, variable = cat, level = "y", column = stat_2), "15.0 (10.0, 20.0)")
  expect_equal(
    inline_text(x, variable = cat, level = "y", column = "b", pattern = "{median} [{p25}; {p75}]"),
    "15.0 [10.0; 20.0]"
  )
  p <- x$table_body$p.value[1]
  expect_equal(inline_text(x, variable = cat, column = "p.value"), label_style_pvalue(prepend_p = TRUE)(p))

  overall <- add_overall(x)
  expect_equal(inline_text(overall, variable = cat, level = "x"), "2.0 (1.0, 3.0)")
})

test_that("tbl_summary-only functions have no tbl_continuous method", {
  x <- tbl_continuous(df_small, variable = num, by = grp, include = cat)
  expect_error(add_n(x), "no applicable method")
  expect_error(add_stat_label(x), "no applicable method")
  expect_error(add_ci(x), "no applicable method")
  expect_error(add_difference(x), "available for `tbl_summary` and `tbl_hierarchical` tables")
})

test_that("tbl_continuous() table bodies are stable", {
  expect_snapshot(snap_body(tbl_continuous(df_small, variable = num, include = c(cat, flag))))
  expect_snapshot(snap_body(tbl_continuous(df_small, variable = num, by = grp, include = cat)))
  expect_snapshot(snap_body(tbl_continuous(
    df_small, variable = num, by = grp, include = c(cat, flag),
    value = list(flag = "TRUE"), statistic = list(cat = "{mean} ({sd})")
  )))
  expect_snapshot(snap_body(add_p(tbl_continuous(df_small, variable = num, by = grp, include = cat))))
  expect_snapshot(snap_body(add_overall(tbl_continuous(df_small, variable = num, by = grp, include = cat))))
})

test_that("tbl_continuous() lt specs are stable", {
  expect_snapshot(snap_lt(add_p(tbl_continuous(df_small, variable = num, by = grp, include = cat))))
})

test_that("tbl_continuous() rejects malformed arguments", {
  expect_snapshot(tbl_continuous(df_small), error = TRUE)
  expect_snapshot(tbl_continuous(df_small, variable = c(num, cat)), error = TRUE)
  expect_snapshot(tbl_continuous(df_small, variable = num, by = c(grp, cat), include = flag), error = TRUE)
  expect_snapshot(tbl_continuous(df_small[c("num", "grp")], variable = num, by = grp), error = TRUE)
  expect_snapshot(tbl_continuous(df_small, variable = num, include = cat, statistic = ~c("{mean}", "{sd}")), error = TRUE)
  expect_snapshot(tbl_continuous(df_small, variable = num, include = cat, statistic = ~"{n} ({p}%)"), error = TRUE)
  expect_snapshot(tbl_continuous(df_small, variable = num, include = cat, value = list(cat = "zzz")), error = TRUE)
  expect_snapshot(tbl_continuous(df_small, variable = num, include = cat, label = list(cat = 1)), error = TRUE)
})

test_that("tbl_continuous() and its add_p() validate their input", {
  expect_error(
    tbl_continuous(data.frame(num = numeric(0), cat = character(0)), variable = num, include = cat),
    "at least one row"
  )
  x <- tbl_continuous(df_small, variable = num, include = cat)
  expect_error(add_p(x, test = ~"nope"), "neither a built-in test")
  expect_error(add_p(x, test = ~1), "must be a string or a function")
  half_p <- function(data, variable, by, ...) list(p.value = 0.5)
  expect_equal(add_p(x, test = ~"half_p")$table_body$p.value[1], 0.5)
  expect_error(inline_text(x), "`variable` argument cannot be missing")
})
