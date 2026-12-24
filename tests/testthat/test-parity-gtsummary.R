# Oracle tests: the formatted cells must match gtsummary 2.7.0 on its own
# trial data. See decisions/0004-testing-policy.md for what is and is not
# compared. gtsummary's selectors are namespaced because ltsummary's mask
# them while the package is attached.

# Not on CRAN: a gtsummary release that changes its output must not fail the
# checks there.
skip_on_cran()
skip_if_not_installed("gtsummary", "2.7.0")
# gtsummary's add_p() computes through cardx, which needs broom
skip_if_not_installed("broom", "1.0.8")
gtrial <- gtsummary::trial

expect_parity <- function(lt_tbl, gt_tbl) {
  lt_df <- as.data.frame(lt_tbl, col_labels = FALSE)
  gt_df <- as.data.frame(gt_tbl, col_labels = FALSE)
  expect_equal(lt_df, gt_df, ignore_attr = TRUE)
}
g_summary <- function(...) suppressMessages(gtsummary::tbl_summary(...))
l_summary <- function(...) suppressMessages(tbl_summary(...))
half <- function(x) mean(x) / 2

test_that("tbl_summary() defaults match gtsummary", {
  expect_parity(l_summary(gtrial), g_summary(gtrial))
  expect_parity(l_summary(gtrial, by = trt), g_summary(gtrial, by = trt))
  expect_parity(l_summary(gtrial, by = grade), g_summary(gtrial, by = grade))
})

test_that("statistic, digits, label, type, value, and sort options match gtsummary", {
  expect_parity(
    l_summary(gtrial, by = trt, statistic = list(all_continuous() ~ "{mean} ({sd})", all_categorical() ~ "{n} / {N}")),
    g_summary(gtrial, by = trt, statistic = list(gtsummary::all_continuous() ~ "{mean} ({sd})", gtsummary::all_categorical() ~ "{n} / {N}"))
  )
  expect_parity(
    l_summary(gtrial, include = c(age, marker, grade), digits = list(age ~ c(1, 2), marker ~ list(median = 3), grade ~ c(0, 1))),
    g_summary(gtrial, include = c(age, marker, grade), digits = list(age ~ c(1, 2), marker ~ list(median = 3), grade ~ c(0, 1)))
  )
  expect_parity(
    l_summary(gtrial, include = c(age, grade), digits = list(age ~ label_style_sigfig(), grade ~ list(p = label_style_percent(digits = 1)))),
    g_summary(gtrial, include = c(age, grade), digits = list(age ~ gtsummary::label_style_sigfig(), grade ~ list(p = gtsummary::label_style_percent(digits = 1))))
  )
  # unnamed and named values in one list (gtsummary 2.7.0)
  mixed <- list(age ~ list(2, p75 = 3, p_miss = 1), grade ~ list(1, p = 2))
  expect_parity(
    l_summary(gtrial, by = trt, include = c(age, grade), digits = mixed, missing_stat = "{N_miss} ({p_miss}%)"),
    g_summary(gtrial, by = trt, include = c(age, grade), digits = mixed, missing_stat = "{N_miss} ({p_miss}%)")
  )
  expect_parity(
    l_summary(gtrial, include = c(age, marker), statistic = all_continuous() ~ "{half} | {p10} | {p90} | {N_miss} | {sum}"),
    g_summary(gtrial, include = c(age, marker), statistic = gtsummary::all_continuous() ~ "{half} | {p10} | {p90} | {N_miss} | {sum}")
  )
  expect_parity(
    l_summary(gtrial, include = c(age, grade, response), type = list(age ~ "categorical"), value = list(grade ~ "III", response ~ 0), label = list(age ~ "AGE", grade = "G")),
    g_summary(gtrial, include = c(age, grade, response), type = list(age ~ "categorical"), value = list(grade ~ "III", response ~ 0), label = list(age ~ "AGE", grade = "G"))
  )
  expect_parity(
    l_summary(gtrial, include = c(grade, stage), sort = all_categorical() ~ "frequency"),
    g_summary(gtrial, include = c(grade, stage), sort = gtsummary::all_categorical() ~ "frequency")
  )
  expect_parity(
    l_summary(gtrial, include = c(age, marker), type = all_continuous() ~ "continuous2",
              statistic = all_continuous() ~ c("{median} ({p25}, {p75})", "{min}, {max}", "{mean} ({sd})")),
    g_summary(gtrial, include = c(age, marker), type = gtsummary::all_continuous() ~ "continuous2",
              statistic = gtsummary::all_continuous() ~ c("{median} ({p25}, {p75})", "{min}, {max}", "{mean} ({sd})"))
  )
})

test_that("assign_summary_type() matches gtsummary", {
  expect_equal(names(formals(assign_summary_type)), names(formals(gtsummary::assign_summary_type)))
  d <- data.frame(l = c(TRUE, FALSE), y = c("Yes", "No"), f = factor(c("no", "yes")), z = c(0, 1), n = c(1.5, 2))
  expect_type_parity <- function(...) {
    expect_identical(assign_summary_type(...), gtsummary::assign_summary_type(...))
  }
  expect_type_parity(d, names(d), value = NULL)
  expect_type_parity(d, names(d), value = NULL, dichotomous_values = list())
  expect_type_parity(d, names(d), value = NULL, dichotomous_values = list(y = "Yes", n = 2))
  expect_type_parity(d, names(d), value = list(l = FALSE), type = list(y = "categorical"),
                     dichotomous_values = list(y = "Yes"))
  expect_type_parity(trial, names(trial), value = NULL, dichotomous_values = list(grade = "III"))
})

test_that("percent and missing options match gtsummary", {
  for (pct in c("column", "row", "cell")) {
    expect_parity(
      l_summary(gtrial, by = trt, percent = pct, include = c(grade, stage, response)),
      g_summary(gtrial, by = trt, percent = pct, include = c(grade, stage, response))
    )
  }
  for (miss in c("ifany", "no", "always")) {
    expect_parity(
      l_summary(gtrial, by = trt, missing = miss, missing_text = "Missing", missing_stat = "{N_miss} ({p_miss}%)"),
      g_summary(gtrial, by = trt, missing = miss, missing_text = "Missing", missing_stat = "{N_miss} ({p_miss}%)")
    )
  }
})

test_that("unusual data match gtsummary", {
  d <- gtrial
  d$trt[1:3] <- NA
  expect_parity(l_summary(d, by = trt, include = age), g_summary(d, by = trt, include = age))
  d <- gtrial
  d$grade <- factor(d$grade, levels = c("I", "II", "III", "IV"))
  d$by3 <- ifelse(d$trt == "Drug A", 10, 2)
  expect_parity(l_summary(d, by = by3, include = c(grade, age)), g_summary(d, by = by3, include = c(grade, age)))
  d <- gtrial
  d$allna <- NA_real_
  d$lgl <- d$response == 1
  expect_parity(l_summary(d, include = c(allna, lgl), by = trt), g_summary(d, include = c(allna, lgl), by = trt))
  d <- data.frame(
    flag = c(TRUE, FALSE, TRUE, NA), dt = as.Date("2024-01-01") + c(1, 5, 9, 30),
    k = c(1L, 5L, 9L, 30L), ch = c("a", "null", "a", "b"), stringsAsFactors = FALSE
  )
  expect_parity(l_summary(d, type = list(k ~ "continuous")), g_summary(d, type = list(k ~ "continuous")))
  expect_parity(l_summary(data.frame(x = c("yes", "No", "YES", "no")), include = x),
                g_summary(data.frame(x = c("yes", "No", "YES", "no")), include = x))
})

test_that("add_overall(), add_n(), and add_stat_label() match gtsummary", {
  lt_tbl <- l_summary(gtrial, by = trt, include = c(age, grade, response))
  gt_tbl <- g_summary(gtrial, by = trt, include = c(age, grade, response))
  expect_parity(add_overall(lt_tbl), gtsummary::add_overall(gt_tbl))
  expect_parity(
    add_overall(lt_tbl, last = TRUE, statistic = all_continuous() ~ "{mean}", digits = all_continuous() ~ 2),
    gtsummary::add_overall(gt_tbl, last = TRUE, statistic = gtsummary::all_continuous() ~ "{mean}", digits = gtsummary::all_continuous() ~ 2)
  )
  expect_parity(add_n(lt_tbl), gtsummary::add_n(gt_tbl))
  expect_parity(
    add_n(lt_tbl, statistic = "{N_nonmiss} / {N_obs} ({p_miss}%)", last = TRUE),
    gtsummary::add_n(gt_tbl, statistic = "{N_nonmiss} / {N_obs} ({p_miss}%)", last = TRUE)
  )
  expect_parity(add_stat_label(lt_tbl), gtsummary::add_stat_label(gt_tbl))
  expect_parity(
    add_stat_label(lt_tbl, location = "column", label = list(age ~ "Med (IQR)")),
    gtsummary::add_stat_label(gt_tbl, location = "column", label = list(age ~ "Med (IQR)"))
  )
  expect_parity(
    add_overall(lt_tbl) |> add_n() |> add_stat_label(),
    gtsummary::add_overall(gt_tbl) |> gtsummary::add_n() |> gtsummary::add_stat_label()
  )
  expect_parity(
    add_stat_label(lt_tbl, label = list(grade ~ NA_character_)),
    gtsummary::add_stat_label(gt_tbl, label = list(grade ~ NA_character_))
  )
  # a name picks one line of a continuous2 variable, and the missing row's
  # label has a single percent sign (gtsummary 2.7.0)
  lines <- c("{median} ({p25}, {p75})", "{min} - {max}")
  lt_lines <- l_summary(gtrial, by = trt, include = c(age, marker), type = all_continuous() ~ "continuous2", statistic = all_continuous() ~ lines)
  gt_lines <- g_summary(gtrial, by = trt, include = c(age, marker), type = gtsummary::all_continuous() ~ "continuous2", statistic = gtsummary::all_continuous() ~ lines)
  for (new in list(c("Min - Max" = "Range"), c("{min} - {max}" = "Range"), c("Min - Max" = "Range", "Median (Q1, Q3)" = "IQR"))) {
    expect_parity(add_stat_label(lt_lines, label = age ~ new), gtsummary::add_stat_label(gt_lines, label = age ~ new))
  }
  expect_parity(
    l_summary(gtrial, include = c(age, response), missing_stat = "{N_miss} ({p_miss}%)") |> add_stat_label(location = "column"),
    g_summary(gtrial, include = c(age, response), missing_stat = "{N_miss} ({p_miss}%)") |> gtsummary::add_stat_label(location = "column")
  )
  sorted_lt <- l_summary(gtrial, by = trt, include = c(grade, stage), sort = all_categorical() ~ "frequency")
  sorted_gt <- g_summary(gtrial, by = trt, include = c(grade, stage), sort = gtsummary::all_categorical() ~ "frequency")
  expect_parity(add_overall(sorted_lt), gtsummary::add_overall(sorted_gt))
})

test_that("add_p() p-values and footnotes match gtsummary", {
  pvals <- function(tbl) {
    b <- as.data.frame(tbl$table_body)
    b$p.value[b$row_type == "label"]
  }
  last_footnote <- function(tbl) {
    f <- tbl$table_styling$footnote_header$footnote
    f[length(f)]
  }
  expect_p_parity <- function(lt_tbl, gt_tbl) {
    expect_equal(pvals(lt_tbl), pvals(gt_tbl), tolerance = 1e-12)
    expect_equal(last_footnote(lt_tbl), last_footnote(gt_tbl))
    expect_parity(lt_tbl, gt_tbl)
  }
  lt_tbl <- l_summary(gtrial, by = trt, include = c(age, marker, grade, response))
  gt_tbl <- g_summary(gtrial, by = trt, include = c(age, marker, grade, response))
  expect_p_parity(suppressMessages(add_p(lt_tbl)), suppressMessages(gtsummary::add_p(gt_tbl)))
  expect_p_parity(
    suppressMessages(add_p(l_summary(gtrial, by = grade))),
    suppressMessages(gtsummary::add_p(g_summary(gtrial, by = grade)))
  )
  expect_p_parity(
    add_p(lt_tbl, test = list(age ~ "t.test", marker ~ "mood.test", grade ~ "fisher.test", response ~ "prop.test"),
          test.args = age ~ list(var.equal = TRUE), pvalue_fun = label_style_pvalue(digits = 2)),
    gtsummary::add_p(gt_tbl, test = list(age ~ "t.test", marker ~ "mood.test", grade ~ "fisher.test", response ~ "prop.test"),
                     test.args = age ~ list(var.equal = TRUE), pvalue_fun = gtsummary::label_style_pvalue(digits = 2))
  )
  expect_p_parity(
    add_p(lt_tbl, test = list(all_continuous() ~ "oneway.test", all_categorical() ~ "chisq.test")),
    gtsummary::add_p(gt_tbl, test = list(gtsummary::all_continuous() ~ "oneway.test", gtsummary::all_categorical() ~ "chisq.test"))
  )
  my_test <- function(data, variable, by, ...) {
    res <- stats::t.test(data[[variable]] ~ as.factor(data[[by]]))
    data.frame(p.value = res$p.value, method = "My t-test")
  }
  expect_p_parity(
    add_p(lt_tbl, include = c(age, marker), test = all_continuous() ~ my_test),
    gtsummary::add_p(gt_tbl, include = c(age, marker), test = gtsummary::all_continuous() ~ my_test)
  )
  expect_p_parity(
    add_p(lt_tbl, include = c(grade, response)),
    suppressMessages(gtsummary::add_p(gt_tbl, include = c(grade, response)))
  )
  expect_p_parity(
    add_p(lt_tbl, test = all_categorical() ~ "chisq.test", test.args = all_tests("chisq.test") ~ list(correct = FALSE)),
    suppressMessages(gtsummary::add_p(gt_tbl, test = gtsummary::all_categorical() ~ "chisq.test",
                                      test.args = gtsummary::all_tests("chisq.test") ~ list(correct = FALSE)))
  )
  set.seed(3)
  paired <- data.frame(
    id = rep(1:40, 2), time = rep(c("pre", "post"), each = 40),
    score = c(rnorm(40, 10), rnorm(40, 11)), resp = rbinom(80, 1, 0.4)
  )
  expect_p_parity(
    add_p(l_summary(paired, by = time, include = c(score, resp)), group = id,
          test = list(score ~ "paired.t.test", resp ~ "mcnemar.test")),
    gtsummary::add_p(g_summary(paired, by = time, include = c(score, resp)), group = id,
                     test = list(score ~ "paired.t.test", resp ~ "mcnemar.test"))
  )
  expect_p_parity(
    add_p(l_summary(paired, by = time, include = score), group = id, test = score ~ "paired.wilcox.test"),
    gtsummary::add_p(g_summary(paired, by = time, include = score), group = id, test = score ~ "paired.wilcox.test")
  )
})

test_that("formatting helpers and inline_text() match gtsummary", {
  lt_tbl <- l_summary(gtrial, by = trt, include = c(age, grade, response)) |> add_p() |> add_overall() |>
    bold_labels() |> italicize_levels() |> bold_p(t = 0.8)
  gt_tbl <- g_summary(gtrial, by = trt, include = c(age, grade, response)) |> gtsummary::add_p() |>
    gtsummary::add_overall() |> gtsummary::bold_labels() |> gtsummary::italicize_levels() |> gtsummary::bold_p(t = 0.8)
  expect_parity(lt_tbl, gt_tbl)
  expect_equal(as.data.frame(lt_tbl), as.data.frame(gt_tbl), ignore_attr = TRUE)
  expect_parity(
    modify_column_hide(lt_tbl, stat_0) |> modify_fmt_fun(p.value = label_style_pvalue(digits = 3)),
    gtsummary::modify_column_hide(gt_tbl, stat_0) |> gtsummary::modify_fmt_fun(p.value = gtsummary::label_style_pvalue(digits = 3))
  )
  expect_parity(remove_row_type(lt_tbl, type = "missing"), gtsummary::remove_row_type(gt_tbl, type = "missing"))

  cases <- list(
    list(variable = "age", column = "Drug A"),
    list(variable = "grade", level = "II", column = "Drug B"),
    list(variable = "grade", column = "p.value"),
    list(variable = "age", column = "p.value", pvalue_fun = label_style_pvalue(digits = 3)),
    list(variable = "age"),
    list(variable = "age", column = "stat_0", pattern = "{median} [{p25}-{p75}]; n={N_nonmiss}"),
    list(variable = "grade", level = "II", column = "Drug A", pattern = "{n} of {N} ({p}%)"),
    list(variable = "response", column = "Drug A")
  )
  for (args in cases) {
    expect_equal(
      as.character(do.call(inline_text, c(list(lt_tbl), args))),
      as.character(do.call(gtsummary::inline_text, c(list(gt_tbl), args)))
    )
  }
  two_col <- l_summary(gtrial, by = trt, include = c(age, grade)) |> add_p()
  two_col_gt <- g_summary(gtrial, by = trt, include = c(age, grade)) |> gtsummary::add_p()
  expect_equal(
    as.character(inline_text(two_col, variable = "age", pattern = "{stat_1} vs {stat_2}; {p.value}")),
    as.character(gtsummary::inline_text(two_col_gt, variable = "age", pattern = "{stat_1} vs {stat_2}; {p.value}"))
  )
})

test_that("style_*() functions match gtsummary", {
  # the union of the reference vectors in test-style.R; the unit file anchors
  # these to the documented rules (decisions/0016), this block carries the
  # convention claim
  x_number <- c(0.5, 1.5, 2.5, -0.5, -1234.567, 1234.5678, 999.5, 1e6, 0.005, 0.05, 0.15, 0.015, NA)
  expect_equal(style_number(x_number), gtsummary::style_number(x_number))
  expect_equal(style_number(x_number, digits = 2), gtsummary::style_number(x_number, digits = 2))
  x_pct <- c(0, 0.0001, 0.0005, 0.001, 0.004, 0.0095, 0.0149, 0.099, 0.0999, 0.1, 0.105, 0.125, 0.995, 1, NA)
  expect_equal(style_percent(x_pct), gtsummary::style_percent(x_pct))
  expect_equal(style_percent(x_pct, digits = 1), gtsummary::style_percent(x_pct, digits = 1))
  x_p <- c(0, 1e-4, 0.0009, 0.0011, 0.0099, 0.049, 0.051, 0.099, 0.123, 0.1499, 0.15, 0.2, 0.85, 0.94, 0.95, 0.994, 0.999, 0.9994, 1, NA)
  for (d in 1:3) {
    expect_equal(style_pvalue(x_p, digits = d), gtsummary::style_pvalue(x_p, digits = d))
  }
  expect_equal(style_pvalue(x_p, prepend_p = TRUE), gtsummary::style_pvalue(x_p, prepend_p = TRUE))
  x_sig <- c(0.00012345, 0.0049, 0.12345, 0.9949, 0.995, 1.005, 1.2345, 9.95, 9.995, 12.345, 99.5, 123.456, 1234.5, -0.12345, -2.345, NA)
  expect_equal(style_sigfig(x_sig), gtsummary::style_sigfig(x_sig))
  expect_equal(style_sigfig(x_sig, digits = 3), gtsummary::style_sigfig(x_sig, digits = 3))
  expect_equal(style_ratio(x_sig), gtsummary::style_ratio(x_sig))
  expect_equal(style_ratio(x_sig, digits = 3), gtsummary::style_ratio(x_sig, digits = 3))
})

test_that("tbl_cross() matches gtsummary", {
  g_cross <- function(...) suppressMessages(gtsummary::tbl_cross(...))
  l_cross <- function(...) suppressMessages(tbl_cross(...))
  expect_header_parity <- function(lt_tbl, gt_tbl) {
    lh <- lt_tbl$table_styling$header
    gh <- gt_tbl$table_styling$header
    expect_equal(lh[!lh$hide, c("column", "label")], gh[!gh$hide, c("column", "label")], ignore_attr = TRUE)
  }
  cases <- list(
    list(row = "trt", col = "response"),
    list(row = "stage", col = "trt", percent = "cell"),
    list(row = "stage", col = "trt", percent = "row", margin = "row"),
    list(row = "stage", col = "trt", percent = "column", margin = "column"),
    list(row = "stage", col = "response", margin = NULL, missing = "no"),
    list(row = "stage", col = "trt", missing = "always", missing_text = "Missing", margin_text = "All"),
    list(row = "grade", col = "trt", percent = "cell", digits = c(0, 2)),
    list(row = "grade", col = "trt", statistic = "{n} / {N}", label = list(grade = "G", trt = "T"))
  )
  for (args in cases) {
    lt_tbl <- do.call(l_cross, c(list(gtrial), args))
    gt_tbl <- do.call(g_cross, c(list(gtrial), args))
    expect_parity(lt_tbl, gt_tbl)
    expect_header_parity(lt_tbl, gt_tbl)
    expect_equal(lt_tbl$table_styling$spanning_header$spanning_header, gt_tbl$table_styling$spanning_header$spanning_header)
  }
  expect_parity(l_cross(gtrial), g_cross(gtrial))

  lt_p <- l_cross(gtrial, row = stage, col = trt) |> add_p()
  gt_p <- g_cross(gtrial, row = stage, col = trt) |> gtsummary::add_p()
  expect_parity(lt_p, gt_p)
  expect_header_parity(lt_p, gt_p)
  expect_equal(lt_p$table_body$p.value[1], unname(gt_p$table_body$p.value[1]))
  # the missing level of the column variable is part of the test
  lt_na <- l_cross(gtrial, row = trt, col = response) |> add_p()
  gt_na <- g_cross(gtrial, row = trt, col = response) |> gtsummary::add_p()
  expect_parity(lt_na, gt_na)
  expect_equal(lt_na$table_body$p.value[1], unname(gt_na$table_body$p.value[1]))
  expect_parity(
    l_cross(gtrial, row = stage, col = trt) |> add_p(test = "chisq.test", test.args = list(correct = TRUE), pvalue_fun = label_style_pvalue(digits = 3)),
    g_cross(gtrial, row = stage, col = trt) |> gtsummary::add_p(test = "chisq.test", test.args = list(correct = TRUE), pvalue_fun = gtsummary::label_style_pvalue(digits = 3))
  )
  lt_sn <- l_cross(gtrial, row = trt, col = response) |> add_p(source_note = TRUE)
  gt_sn <- g_cross(gtrial, row = trt, col = response) |> gtsummary::add_p(source_note = TRUE)
  expect_parity(lt_sn, gt_sn)
  expect_equal(finalize_styling(lt_sn)$source_note$source_note, gt_sn$table_styling$source_note$source_note)
  for (args in list(
    list(row_level = "Drug A", col_level = "1"),
    list(row_level = "Total", col_level = "Unknown"),
    list(col_level = "p.value"),
    list(row_level = "Drug B", col_level = "stat_0")
  )) {
    expect_equal(
      as.character(do.call(inline_text, c(list(lt_sn), args))),
      as.character(do.call(gtsummary::inline_text, c(list(gt_sn), args)))
    )
  }
})

test_that("tbl_survfit() matches gtsummary", {
  skip_if_not_installed("survival")
  # gtsummary reads the variable labels by evaluating the call's `data` from
  # its own namespace, so the data frame is referenced by a global name
  f_trt <- survival::survfit(survival::Surv(ttdeath, death) ~ trt, gtsummary::trial)
  f_1 <- survival::survfit(survival::Surv(ttdeath, death) ~ 1, gtsummary::trial)
  f_grade <- survival::survfit(survival::Surv(ttdeath, death) ~ grade, gtsummary::trial)
  f_fct <- survival::survfit(survival::Surv(ttdeath, death) ~ factor(grade), gtsummary::trial)
  expect_header_parity <- function(lt_tbl, gt_tbl) {
    lh <- lt_tbl$table_styling$header
    gh <- gt_tbl$table_styling$header
    expect_equal(lh[!lh$hide, c("column", "label")], gh[!gh$hide, c("column", "label")], ignore_attr = TRUE)
  }
  cases <- list(
    list(f_trt, times = c(12, 24), label_header = "**{time} Month**"),
    list(list(f_1, f_trt), times = c(12, 24)),
    list(f_grade, times = c(12, 24, 60), type = "risk"),
    list(f_grade, times = c(12, 24), type = "cumhaz"),
    list(f_grade, probs = c(0.25, 0.5, 0.75)),
    list(f_grade, probs = 0.5, missing = "NR"),
    list(f_trt, times = c(12, 24), statistic = "{estimate} [{n.risk} at risk]"),
    list(f_trt, times = c(12, 24), statistic = "{estimate} ({std.error})"),
    list(list(f_1, f_trt), times = 12, label = ~ "Everything"),
    list(f_trt, times = 12, label = "Treatment", missing = "NR"),
    list(f_fct, times = 12)
  )
  for (args in cases) {
    lt_tbl <- do.call(tbl_survfit, args)
    gt_tbl <- do.call(gtsummary::tbl_survfit, args)
    expect_parity(lt_tbl, gt_tbl)
    expect_header_parity(lt_tbl, gt_tbl)
  }
  expect_parity(
    tbl_survfit(f_trt, times = c(12, 24), label = list(trt = "TRT"), estimate_fun = label_style_sigfig(digits = 3)),
    gtsummary::tbl_survfit(f_trt, times = c(12, 24), label = list(trt = "TRT"), estimate_fun = gtsummary::label_style_sigfig(digits = 3))
  )
  expect_parity(
    tbl_survfit(gtrial, y = "Surv(ttdeath, death)", include = c(trt, grade), probs = 0.5, label_header = "**Median Survival**"),
    gtsummary::tbl_survfit(gtrial, y = "Surv(ttdeath, death)", include = c(trt, grade), probs = 0.5, label_header = "**Median Survival**")
  )
  expect_parity(
    tbl_survfit(gtrial, y = survival::Surv(ttdeath, death), include = c(trt, grade), times = 12, conf.level = 0.9),
    gtsummary::tbl_survfit(gtrial, y = survival::Surv(ttdeath, death), include = c(trt, grade), times = 12, conf.level = 0.9)
  )

  # a competing-risks model
  set.seed(1123)
  trial2 <- gtrial
  trial2$death_cr <- factor(ifelse(trial2$death == 0, "censor", ifelse(stats::runif(nrow(trial2)) < 0.5, "death from cancer", "death other causes")))
  f_ms <- survival::survfit(survival::Surv(ttdeath, death_cr) ~ grade, data = trial2)
  expect_parity(
    suppressMessages(tbl_survfit(f_ms, times = c(12, 24), label = "Tumor Grade")),
    suppressMessages(gtsummary::tbl_survfit(f_ms, times = c(12, 24), label = "Tumor Grade"))
  )

  # add_p(), add_n(), add_nevent()
  lt_tbl <- tbl_survfit(list(f_1, f_trt), times = c(12, 24)) |> add_p() |> add_n() |> add_nevent()
  gt_tbl <- gtsummary::tbl_survfit(list(f_1, f_trt), times = c(12, 24)) |> gtsummary::add_p() |> gtsummary::add_n() |> gtsummary::add_nevent()
  expect_parity(lt_tbl, gt_tbl)
  expect_header_parity(lt_tbl, gt_tbl)
  expect_equal(lt_tbl$table_body$p.value, unname(gt_tbl$table_body$p.value))
  for (test in c("logrank", "survdiff", "petopeto_gehanwilcoxon", "coxph_lrt", "coxph_wald", "coxph_score")) {
    lt_p <- tbl_survfit(f_trt, times = 12) |> add_p(test = test)
    gt_p <- gtsummary::tbl_survfit(f_trt, times = 12) |> gtsummary::add_p(test = test)
    expect_parity(lt_p, gt_p)
    expect_equal(lt_p$table_body$p.value[1], unname(gt_p$table_body$p.value[1]))
    expect_equal(lt_p$table_body$statistic[1], unname(gt_p$table_body$statistic[1]))
    gt_fh <- gt_p$table_styling$footnote_header
    expect_equal(
      finalize_styling(lt_p)$footnote_header$footnote[1],
      gt_fh$footnote[gt_fh$column == "p.value" & !gt_fh$remove][1]
    )
  }
  lt_rho <- tbl_survfit(f_trt, times = 12) |> add_p(test = "survdiff", test.args = list(rho = 0.5))
  gt_rho <- gtsummary::tbl_survfit(f_trt, times = 12) |> gtsummary::add_p(test = "survdiff", test.args = list(rho = 0.5))
  expect_parity(lt_rho, gt_rho)
  expect_equal(lt_rho$table_body$p.value[1], unname(gt_rho$table_body$p.value[1]))
  expect_parity(
    tbl_survfit(list(f_grade, f_trt), times = 12) |> add_p(test = list(trt ~ "logrank", grade ~ "coxph_lrt"), pvalue_fun = label_style_pvalue(digits = 3)),
    gtsummary::tbl_survfit(list(f_grade, f_trt), times = 12) |> gtsummary::add_p(test = list(trt ~ "logrank", grade ~ "coxph_lrt"), pvalue_fun = gtsummary::label_style_pvalue(digits = 3))
  )
  expect_parity(
    tbl_survfit(list(f_grade, f_trt), times = 12) |> add_p(include = grade),
    gtsummary::tbl_survfit(list(f_grade, f_trt), times = 12) |> gtsummary::add_p(include = grade)
  )

  # inline_text()
  lt_in <- tbl_survfit(f_trt, times = c(12, 24), label = ~ "Treatment", label_header = "**{time} Month**") |> add_p()
  gt_in <- gtsummary::tbl_survfit(f_trt, times = c(12, 24), label = ~ "Treatment", label_header = "**{time} Month**") |> gtsummary::add_p()
  for (args in list(
    list(time = 24, level = "Drug B"),
    list(time = 24, level = "Drug B", pattern = "{estimate} [95% CI {conf.low}, {conf.high}]"),
    list(time = 12, level = "Drug A", pattern = "{estimate} / {n.risk}"),
    list(column = "p.value")
  )) {
    expect_equal(
      as.character(do.call(inline_text, c(list(lt_in), args))),
      as.character(do.call(gtsummary::inline_text, c(list(gt_in), args)))
    )
  }
  expect_equal(
    inline_text(lt_in, time = 12, level = "Drug A", estimate_fun = label_style_sigfig(digits = 3), pattern = "{estimate}"),
    as.character(gtsummary::inline_text(gt_in, time = 12, level = "Drug A", estimate_fun = gtsummary::label_style_sigfig(digits = 3), pattern = "{estimate}"))
  )
  lt_med <- tbl_survfit(f_1, probs = 0.5, label_header = "**Median Survival**")
  gt_med <- gtsummary::tbl_survfit(f_1, probs = 0.5, label_header = "**Median Survival**")
  expect_equal(inline_text(lt_med, prob = 0.5), gtsummary::inline_text(gt_med, prob = 0.5))

  # the modifier functions
  expect_parity(
    lt_in |> bold_labels() |> bold_p(t = 0.5) |> modify_header(stat_1 = "**{time} months**") |> add_q(),
    gt_in |> gtsummary::bold_labels() |> gtsummary::bold_p(t = 0.5) |> gtsummary::modify_header(stat_1 = "**{time} months**") |> gtsummary::add_q()
  )
})

test_that("add_difference() matches gtsummary", {
  expect_difference_parity <- function(lt_tbl, gt_tbl, tolerance = 1e-8) {
    expect_parity(lt_tbl, gt_tbl)
    lh <- lt_tbl$table_styling$header
    gh <- gt_tbl$table_styling$header
    expect_equal(lh[!lh$hide, c("column", "label")], gh[!gh$hide, c("column", "label")], ignore_attr = TRUE)
    num <- intersect(c("estimate", "std.error", "statistic", "parameter", "conf.low", "conf.high", "p.value"), names(lt_tbl$table_body))
    expect_equal(as.data.frame(lt_tbl$table_body[num]), as.data.frame(gt_tbl$table_body[num]), ignore_attr = TRUE, tolerance = tolerance)
    # the method footnote, read from a column both tables show
    col <- if ("p.value" %in% names(lt_tbl$table_body)) "p.value" else "estimate"
    gt_fh <- gt_tbl$table_styling$footnote_header
    lt_fh <- finalize_styling(lt_tbl)$footnote_header
    expect_equal(lt_fh$footnote[lt_fh$column == col], gt_fh$footnote[gt_fh$column == col & !gt_fh$remove])
  }
  g_diff <- function(...) suppressMessages(gtsummary::add_difference(...))
  l_diff <- function(...) suppressMessages(add_difference(...))

  expect_difference_parity(
    l_summary(gtrial, by = trt, include = c(age, marker, response, death), statistic = list(all_continuous() ~ "{mean} ({sd})", all_dichotomous() ~ "{p}%"), missing = "no") |> add_n() |> l_diff(),
    g_summary(gtrial, by = trt, include = c(age, marker, response, death), statistic = list(gtsummary::all_continuous() ~ "{mean} ({sd})", gtsummary::all_dichotomous() ~ "{p}%"), missing = "no") |> gtsummary::add_n() |> g_diff()
  )
  expect_difference_parity(
    l_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> l_diff(test = everything() ~ "wilcox.test", estimate_fun = age ~ label_style_number(digits = 2), conf.level = 0.9),
    g_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> g_diff(test = gtsummary::everything() ~ "wilcox.test", estimate_fun = age ~ gtsummary::label_style_number(digits = 2), conf.level = 0.9)
  )
  expect_difference_parity(
    l_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> l_diff(test = everything() ~ "t.test", test.args = everything() ~ list(var.equal = TRUE), pvalue_fun = label_style_pvalue(digits = 3)),
    g_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> g_diff(test = gtsummary::everything() ~ "t.test", test.args = gtsummary::everything() ~ list(var.equal = TRUE), pvalue_fun = gtsummary::label_style_pvalue(digits = 3))
  )
  expect_difference_parity(
    l_summary(gtrial, by = trt, include = c(age, response, grade), missing = "no") |> l_diff(include = c(age, response)),
    g_summary(gtrial, by = trt, include = c(age, response, grade), missing = "no") |> g_diff(include = c(age, response))
  )
  paired <- gtrial[c("trt", "marker", "response")]
  paired$id <- stats::ave(seq_len(nrow(paired)), paired$trt, FUN = seq_along)
  paired <- paired[stats::complete.cases(paired), ]
  paired <- paired[paired$id %in% names(which(table(paired$id) == 2)), ]
  expect_difference_parity(
    l_summary(paired, by = trt, include = marker, missing = "no") |> l_diff(test = marker ~ "paired.t.test", group = id),
    g_summary(paired, by = trt, include = marker, missing = "no") |> g_diff(test = marker ~ "paired.t.test", group = id)
  )
  lt_d <- l_summary(gtrial, by = trt, include = c(age, response), missing = "no") |> l_diff()
  gt_d <- g_summary(gtrial, by = trt, include = c(age, response), missing = "no") |> g_diff()
  for (args in list(
    list(variable = "age", column = "estimate"),
    list(variable = "age", column = "conf.low"),
    list(variable = "age", pattern = "{estimate} ({conf.low}, {conf.high}); {p.value}"),
    list(variable = "response", column = "estimate")
  )) {
    expect_equal(
      as.character(do.call(inline_text, c(list(lt_d), args))),
      as.character(do.call(gtsummary::inline_text, c(list(gt_d), args)))
    )
  }
  expect_parity(
    lt_d |> add_q() |> bold_p() |> sort_p(),
    gt_d |> gtsummary::add_q() |> gtsummary::bold_p() |> gtsummary::sort_p()
  )

  # the standardized mean difference comes from smd in gtsummary; ltsummary
  # honours conf.level where gtsummary's smd interval is always 95%
  skip_if_not_installed("smd")
  d <- gtrial
  d$resp_f <- factor(ifelse(d$response == 1, "yes", "no"))
  d$resp_l <- d$response == 1
  expect_difference_parity(
    l_summary(gtrial, by = trt, include = c(age, grade, stage), missing = "no") |> l_diff(),
    g_summary(gtrial, by = trt, include = c(age, grade, stage), missing = "no") |> g_diff()
  )
  expect_difference_parity(
    l_summary(d, by = trt, include = c(resp_f, resp_l, response, grade), missing = "no") |> l_diff(test = everything() ~ "smd"),
    g_summary(d, by = trt, include = c(resp_f, resp_l, response, grade), missing = "no") |> g_diff(test = gtsummary::everything() ~ "smd")
  )
  expect_difference_parity(
    l_summary(gtrial, by = trt, include = c(age, grade), missing = "no") |> l_diff(estimate_fun = everything() ~ label_style_number(digits = 3)),
    g_summary(gtrial, by = trt, include = c(age, grade), missing = "no") |> g_diff(estimate_fun = gtsummary::everything() ~ gtsummary::label_style_number(digits = 3))
  )

  # the effect sizes come from effectsize in gtsummary, which approximates the
  # noncentral t roots with optim(); ltsummary solves them exactly, so the
  # limits agree to about 1e-7 and the formatted cells match (decisions/0012)
  skip_if_not_installed("effectsize", "0.8.8")
  skip_if_not_installed("parameters")
  expect_difference_parity(
    l_summary(gtrial, by = trt, include = c(age, marker, response), missing = "no") |> l_diff(test = everything() ~ "cohens_d"),
    g_summary(gtrial, by = trt, include = c(age, marker, response), missing = "no") |> g_diff(test = gtsummary::everything() ~ "cohens_d"),
    tolerance = 1e-6
  )
  expect_difference_parity(
    l_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> l_diff(test = everything() ~ "hedges_g", test.args = age ~ list(alternative = "greater"), levels = c("Drug B", "Drug A")),
    g_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> g_diff(test = gtsummary::everything() ~ "hedges_g", test.args = age ~ list(alternative = "greater"), levels = c("Drug B", "Drug A")),
    tolerance = 1e-6
  )
  expect_difference_parity(
    l_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> l_diff(test = everything() ~ "cohens_d", test.args = everything() ~ list(pooled_sd = FALSE, mu = 0.5), conf.level = 0.9),
    g_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> g_diff(test = gtsummary::everything() ~ "cohens_d", test.args = gtsummary::everything() ~ list(pooled_sd = FALSE, mu = 0.5), conf.level = 0.9),
    tolerance = 1e-6
  )
  expect_difference_parity(
    l_summary(paired, by = trt, include = marker, missing = "no") |> l_diff(test = marker ~ "paired_cohens_d", group = id),
    g_summary(paired, by = trt, include = marker, missing = "no") |> g_diff(test = marker ~ "paired_cohens_d", group = id),
    tolerance = 1e-6
  )
  expect_difference_parity(
    l_summary(paired, by = trt, include = marker, missing = "no") |> l_diff(test = marker ~ "paired_hedges_g", group = id, test.args = marker ~ list(mu = 0.1)),
    g_summary(paired, by = trt, include = marker, missing = "no") |> g_diff(test = marker ~ "paired_hedges_g", group = id, test.args = marker ~ list(mu = 0.1)),
    tolerance = 1e-6
  )
  expect_parity(
    l_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> add_difference_row(reference = "Drug A", test = everything() ~ "cohens_d", statistic = everything() ~ c("{estimate}", "{conf.low}", "{conf.high}")),
    g_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> gtsummary::add_difference_row(reference = "Drug A", test = gtsummary::everything() ~ "cohens_d", statistic = gtsummary::everything() ~ c("{estimate}", "{conf.low}", "{conf.high}"))
  )

  # ANCOVA goes through broom.helpers in gtsummary
  skip_if_not_installed("broom.helpers", "1.20.0")
  expect_difference_parity(
    l_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> l_diff(adj.vars = c(grade, stage)),
    g_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> g_diff(adj.vars = c(grade, stage))
  )
  expect_difference_parity(
    l_summary(gtrial, by = trt, include = c(age, response), missing = "no") |> l_diff(test = everything() ~ "ancova"),
    g_summary(gtrial, by = trt, include = c(age, response), missing = "no") |> g_diff(test = gtsummary::everything() ~ "ancova")
  )
  expect_difference_parity(
    l_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> add_p(adj.vars = grade),
    g_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> gtsummary::add_p(adj.vars = grade)
  )
  expect_difference_parity(
    l_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> add_p(adj.vars = c(grade, stage), test = age ~ "ancova"),
    g_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> gtsummary::add_p(adj.vars = c(grade, stage), test = age ~ "ancova")
  )
  # levels: two of three groups, and a flipped pair (gtsummary 2.6.0)
  expect_difference_parity(
    l_summary(gtrial, by = grade, include = c(age, marker, response), statistic = all_continuous() ~ "{mean} ({sd})", missing = "no") |> l_diff(levels = c("I", "III")),
    g_summary(gtrial, by = grade, include = c(age, marker, response), statistic = gtsummary::all_continuous() ~ "{mean} ({sd})", missing = "no") |> g_diff(levels = c("I", "III"))
  )
  expect_difference_parity(
    l_summary(gtrial, by = trt, include = age, missing = "no") |> l_diff(levels = c("Drug B", "Drug A")),
    g_summary(gtrial, by = trt, include = age, missing = "no") |> g_diff(levels = c("Drug B", "Drug A"))
  )
})

test_that("add_difference_row() matches gtsummary", {
  g_row <- function(...) suppressMessages(gtsummary::add_difference_row(...))
  l_row <- function(...) suppressMessages(add_difference_row(...))
  expect_row_parity <- function(lt_tbl, gt_tbl) {
    expect_parity(lt_tbl, gt_tbl)
    expect_equal(
      as.data.frame(lt_tbl$table_body[c("variable", "row_type", "label", "test_name")]),
      as.data.frame(gt_tbl$table_body[c("variable", "row_type", "label", "test_name")]),
      ignore_attr = TRUE
    )
  }
  expect_row_parity(
    l_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> l_row(reference = "Drug A"),
    g_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |> g_row(reference = "Drug A")
  )
  expect_row_parity(
    l_summary(gtrial, by = trt, include = c(age, response), missing = "no") |> l_row(reference = "Drug B"),
    g_summary(gtrial, by = trt, include = c(age, response), missing = "no") |> g_row(reference = "Drug B")
  )
  expect_row_parity(
    l_summary(gtrial, by = grade, include = age, missing = "no") |>
      l_row(reference = "I", statistic = everything() ~ c("{estimate}", "{conf.low}, {conf.high}", "{p.value}"), header = "Difference vs. Grade I"),
    g_summary(gtrial, by = grade, include = age, missing = "no") |>
      g_row(reference = "I", statistic = gtsummary::everything() ~ c("{estimate}", "{conf.low}, {conf.high}", "{p.value}"), header = "Difference vs. Grade I")
  )
  expect_row_parity(
    l_summary(gtrial, by = trt, include = age, missing = "no") |>
      l_row(reference = "Drug A", test = ~"wilcox.test", conf.level = 0.9, statistic = ~ c("{estimate}", "{conf.low}, {conf.high}", "{statistic}")),
    g_summary(gtrial, by = trt, include = age, missing = "no") |>
      g_row(reference = "Drug A", test = ~"wilcox.test", conf.level = 0.9, statistic = ~ c("{estimate}", "{conf.low}, {conf.high}", "{statistic}"))
  )
  expect_row_parity(
    l_summary(gtrial, by = trt, include = age, missing = "no") |>
      l_row(reference = "Drug A", estimate_fun = ~ label_style_number(digits = 2), pvalue_fun = label_style_pvalue(digits = 3), statistic = ~ c("{estimate}", "{p.value}")),
    g_summary(gtrial, by = trt, include = age, missing = "no") |>
      g_row(reference = "Drug A", estimate_fun = ~ gtsummary::label_style_number(digits = 2), pvalue_fun = gtsummary::label_style_pvalue(digits = 3), statistic = ~ c("{estimate}", "{p.value}"))
  )
  skip_if_not_installed("smd")
  expect_row_parity(
    l_summary(gtrial, by = trt, include = c(age, response, grade)) |> l_row(reference = "Drug A"),
    g_summary(gtrial, by = trt, include = c(age, response, grade)) |> g_row(reference = "Drug A")
  )
  skip_if_not_installed("broom.helpers", "1.20.0")
  expect_row_parity(
    l_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |>
      l_row(reference = "Drug A", adj.vars = "grade", statistic = ~ c("{estimate}", "{std.error}", "{p.value}")),
    g_summary(gtrial, by = trt, include = c(age, marker), missing = "no") |>
      g_row(reference = "Drug A", adj.vars = "grade", statistic = ~ c("{estimate}", "{std.error}", "{p.value}"))
  )
})

test_that("add_ci() and add_stat() match gtsummary", {
  g_ci <- function(...) suppressMessages(gtsummary::add_ci(...))
  l_ci <- function(...) suppressMessages(add_ci(...))
  expect_ci_parity <- function(lt_tbl, gt_tbl) {
    expect_parity(lt_tbl, gt_tbl)
    lh <- lt_tbl$table_styling$header
    gh <- gt_tbl$table_styling$header
    expect_equal(lh[!lh$hide, c("column", "label")], gh[!gh$hide, c("column", "label")], ignore_attr = TRUE)
  }
  expect_ci_parity(
    l_summary(gtrial, missing = "no", statistic = all_continuous() ~ "{mean} ({sd})", include = c(marker, response, trt, grade)) |> l_ci(),
    g_summary(gtrial, missing = "no", statistic = gtsummary::all_continuous() ~ "{mean} ({sd})", include = c(marker, response, trt, grade)) |> g_ci()
  )
  expect_ci_parity(
    l_summary(gtrial, by = trt, missing = "no", include = c(age, response, grade), statistic = all_continuous() ~ "{mean} ({sd})") |> add_overall() |> l_ci(pattern = "{stat} ({ci})"),
    g_summary(gtrial, by = trt, missing = "no", include = c(age, response, grade), statistic = gtsummary::all_continuous() ~ "{mean} ({sd})") |> gtsummary::add_overall() |> g_ci(pattern = "{stat} ({ci})")
  )
  expect_ci_parity(
    l_summary(gtrial, by = trt, missing = "no", include = c(age, marker, response, grade)) |>
      l_ci(method = list(all_continuous() ~ "wilcox.test", response ~ "exact", grade ~ "jeffreys"), statistic = list(all_continuous() ~ "{conf.low} to {conf.high}"), conf.level = 0.9, style_fun = list(all_continuous() ~ label_style_number(digits = 1))),
    g_summary(gtrial, by = trt, missing = "no", include = c(age, marker, response, grade)) |>
      g_ci(method = list(gtsummary::all_continuous() ~ "wilcox.test", response ~ "exact", grade ~ "jeffreys"), statistic = list(gtsummary::all_continuous() ~ "{conf.low} to {conf.high}"), conf.level = 0.9, style_fun = list(gtsummary::all_continuous() ~ gtsummary::label_style_number(digits = 1)))
  )
  for (pct in c("column", "row", "cell")) {
    expect_ci_parity(
      l_summary(gtrial, by = trt, missing = "no", include = c(age, marker, grade, response), percent = pct) |> l_ci(),
      g_summary(gtrial, by = trt, missing = "no", include = c(age, marker, grade, response), percent = pct) |> g_ci()
    )
    expect_ci_parity(
      l_summary(gtrial, missing = "no", include = c(grade, response), percent = pct) |> l_ci(),
      g_summary(gtrial, missing = "no", include = c(grade, response), percent = pct) |> g_ci()
    )
    expect_ci_parity(
      l_summary(gtrial, by = trt, missing = "no", include = c(grade, response), percent = pct) |> add_overall() |> l_ci(),
      g_summary(gtrial, by = trt, missing = "no", include = c(grade, response), percent = pct) |> gtsummary::add_overall() |> g_ci()
    )
  }
  for (method in c("wilson", "wilson.no.correct", "exact", "wald", "wald.no.correct", "agresti.coull", "jeffreys")) {
    lt_tbl <- l_summary(gtrial, include = c(response, grade), missing = "no") |> l_ci(method = ~ method)
    gt_tbl <- g_summary(gtrial, include = c(response, grade), missing = "no") |> g_ci(method = ~ method)
    expect_ci_parity(lt_tbl, gt_tbl)
    lt_stats <- lt_tbl$stats$add_ci
    gt_card <- gt_tbl$cards$add_ci
    expect_equal(
      sort(unlist(lt_stats$stat[lt_stats$stat_name %in% c("conf.low", "conf.high")])),
      sort(unlist(gt_card$stat[gt_card$stat_name %in% c("conf.low", "conf.high")])),
      tolerance = 1e-10
    )
  }
  expect_ci_parity(
    l_summary(gtrial, include = c(age, grade), type = age ~ "continuous2", statistic = age ~ c("{mean} ({sd})", "{median}"), value = grade ~ "III", missing = "no") |> l_ci(),
    g_summary(gtrial, include = c(age, grade), type = age ~ "continuous2", statistic = age ~ c("{mean} ({sd})", "{median}"), value = grade ~ "III", missing = "no") |> g_ci()
  )
  expect_ci_parity(
    l_summary(gtrial, by = trt, include = c(age, grade), sort = grade ~ "frequency", missing = "no") |> l_ci(include = grade),
    g_summary(gtrial, by = trt, include = c(age, grade), sort = gtsummary::all_categorical() ~ "frequency", missing = "no") |> g_ci(include = grade)
  )
  lt_tbl <- l_summary(gtrial, by = trt, include = c(age, grade), missing = "no") |> l_ci() |> add_p()
  gt_tbl <- g_summary(gtrial, by = trt, include = c(age, grade), missing = "no") |> g_ci() |> gtsummary::add_p()
  expect_ci_parity(lt_tbl, gt_tbl)
  expect_equal(inline_text(lt_tbl, variable = "age", column = "ci_stat_1"), as.character(gtsummary::inline_text(gt_tbl, variable = "age", column = "ci_stat_1")))

  my_stat <- function(data, variable, by, ...) stats::kruskal.test(data[[variable]] ~ as.factor(data[[by]]))$p.value
  two <- function(data, variable, by, ...) data.frame(p.value = 0.5, zz = 3)
  lev <- function(data, variable, by, ...) seq_along(levels(data[[variable]]))
  lt_base <- l_summary(gtrial, by = trt, include = c(age, grade, response), missing = "no")
  gt_base <- g_summary(gtrial, by = trt, include = c(age, grade, response), missing = "no")
  expect_ci_parity(add_stat(lt_base, fns = all_continuous() ~ my_stat), gtsummary::add_stat(gt_base, fns = gtsummary::all_continuous() ~ my_stat))
  expect_ci_parity(add_stat(lt_base, fns = everything() ~ two), gtsummary::add_stat(gt_base, fns = gtsummary::everything() ~ two))
  expect_ci_parity(
    add_stat(lt_base, fns = grade ~ lev, location = grade ~ "level") |> add_stat(fns = age ~ my_stat),
    gtsummary::add_stat(gt_base, fns = grade ~ lev, location = grade ~ "level") |> gtsummary::add_stat(fns = age ~ my_stat)
  )
})

test_that("regression tables match gtsummary", {
  # gtsummary's tbl_regression() tidies through broom.helpers
  skip_if_not_installed("broom.helpers", "1.20.0")
  skip_if_not_installed("survival")
  m_lm <- lm(age ~ marker + grade + trt, gtrial)
  m_glm <- glm(response ~ age + grade + trt, gtrial, family = binomial)
  m_int <- lm(marker ~ age * trt + grade, gtrial)
  m_cox <- survival::coxph(survival::Surv(ttdeath, death) ~ age + grade + trt, gtrial)
  m_poisson <- glm(count ~ age + trt, transform(gtrial, count = seq_len(200) %% 10), family = poisson)
  m_terms <- lm(marker ~ age + I(age^2) + log(ttdeath) + splines::ns(age, 3), gtrial)
  d_contr <- gtrial
  d_contr$grade <- C(d_contr$grade, contr.sum)
  d_contr$stage <- C(d_contr$stage, contr.SAS)
  m_contr <- lm(age ~ grade + stage + marker, d_contr)
  reg <- function(x, ...) list(tbl_regression(x, ...), gtsummary::tbl_regression(x, ...))
  cases <- list(
    reg(m_lm), reg(m_lm, intercept = TRUE), reg(m_lm, conf.int = FALSE), reg(m_lm, conf.level = 0.8),
    reg(m_lm, show_single_row = "trt", label = list(grade = "Tumor grade")),
    reg(m_glm), reg(m_glm, exponentiate = TRUE), reg(m_glm, exponentiate = TRUE, add_estimate_to_reference_rows = TRUE),
    reg(m_glm, exponentiate = TRUE, estimate_fun = label_style_ratio(digits = 3), pvalue_fun = label_style_pvalue(digits = 3)),
    reg(m_int), reg(m_cox, exponentiate = TRUE), reg(m_poisson), reg(m_poisson, exponentiate = TRUE),
    reg(m_terms), reg(m_contr)
  )
  for (pair in cases) {
    expect_parity(pair[[1]], pair[[2]])
    # the hidden columns carry the same values too
    expect_equal(
      as.data.frame(pair[[1]]$table_body[c("variable", "var_type", "reference_row", "row_type", "label", "n_obs")]),
      as.data.frame(pair[[2]]$table_body[c("variable", "var_type", "reference_row", "row_type", "label", "n_obs")]),
      ignore_attr = TRUE
    )
  }
  expect_equal(tbl_regression(m_glm)$N_event, gtsummary::tbl_regression(m_glm)$N_event)
  expect_equal(tbl_regression(m_cox)$table_body$n_event, unname(gtsummary::tbl_regression(m_cox)$table_body$n_event))

  lt_tbl <- tbl_regression(m_glm, exponentiate = TRUE)
  gt_tbl <- gtsummary::tbl_regression(m_glm, exponentiate = TRUE)
  expect_parity(add_n(lt_tbl), gtsummary::add_n(gt_tbl))
  expect_parity(add_n(lt_tbl, location = c("label", "level")), gtsummary::add_n(gt_tbl, location = c("label", "level")))
  expect_parity(add_nevent(lt_tbl, location = "level"), gtsummary::add_nevent(gt_tbl, location = "level"))
  expect_parity(add_q(lt_tbl), gtsummary::add_q(gt_tbl))
  expect_parity(sort_p(lt_tbl), gtsummary::sort_p(gt_tbl))
  expect_parity(filter_p(lt_tbl, t = 0.5), gtsummary::filter_p(gt_tbl, t = 0.5))
  expect_parity(bold_labels(lt_tbl) |> italicize_levels() |> bold_p(t = 0.5), gtsummary::bold_labels(gt_tbl) |> gtsummary::italicize_levels() |> gtsummary::bold_p(t = 0.5))
  expect_parity(remove_row_type(lt_tbl, type = "reference"), gtsummary::remove_row_type(gt_tbl, type = "reference"))
  expect_parity(add_glance_table(tbl_regression(m_lm)), gtsummary::add_glance_table(gtsummary::tbl_regression(m_lm)))
  expect_parity(add_glance_table(lt_tbl, include = c(nobs, AIC)), gtsummary::add_glance_table(gt_tbl, include = c(nobs, AIC)))
  expect_parity(add_glance_table(tbl_regression(m_cox)), gtsummary::add_glance_table(gtsummary::tbl_regression(m_cox)))
  expect_equal(
    add_glance_source_note(lt_tbl)$table_styling$source_note$source_note,
    gtsummary::add_glance_source_note(gt_tbl)$table_styling$source_note$source_note
  )
  for (args in list(list(variable = "age"), list(variable = "grade", level = "II"),
                    list(variable = "age", pattern = "{estimate} [{conf.low}-{conf.high}]"),
                    list(variable = "trt", level = "Drug B", estimate_fun = label_style_sigfig(digits = 4)))) {
    expect_equal(
      as.character(do.call(inline_text, c(list(lt_tbl), args))),
      as.character(do.call(gtsummary::inline_text, c(list(gt_tbl), args)))
    )
  }

  # gtsummary captures method.args with rlang, so the calls are spelled out
  uv_cases <- list(
    list(
      tbl_uvregression(gtrial, y = age, include = c(marker, grade, trt), method = lm),
      gtsummary::tbl_uvregression(gtrial, y = age, include = c(marker, grade, trt), method = lm)
    ),
    list(
      tbl_uvregression(gtrial, y = age, include = c(marker, grade), method = lm, hide_n = TRUE, formula = "{y} ~ {x} + trt"),
      gtsummary::tbl_uvregression(gtrial, y = age, include = c(marker, grade), method = lm, hide_n = TRUE, formula = "{y} ~ {x} + trt")
    ),
    list(
      tbl_uvregression(gtrial, x = trt, include = c(marker, age), show_single_row = trt, method = lm),
      gtsummary::tbl_uvregression(gtrial, x = trt, include = c(marker, age), show_single_row = trt, method = lm)
    ),
    list(
      tbl_uvregression(gtrial, y = response, include = c(age, grade), method = glm, method.args = list(family = binomial), exponentiate = TRUE),
      gtsummary::tbl_uvregression(gtrial, y = response, include = c(age, grade), method = glm, method.args = list(family = binomial), exponentiate = TRUE)
    ),
    list(
      tbl_uvregression(gtrial, y = "survival::Surv(ttdeath, death)", include = c(age, grade), method = survival::coxph, exponentiate = TRUE),
      gtsummary::tbl_uvregression(gtrial, y = "survival::Surv(ttdeath, death)", include = c(age, grade), method = survival::coxph, exponentiate = TRUE)
    )
  )
  for (pair in uv_cases) expect_parity(pair[[1]], pair[[2]])
  lt_uv <- uv_cases[[4]][[1]]
  gt_uv <- uv_cases[[4]][[2]]
  expect_parity(add_nevent(lt_uv), gtsummary::add_nevent(gt_uv))
  expect_equal(inline_text(lt_uv, variable = grade, level = "III"), gtsummary::inline_text(gt_uv, variable = grade, level = "III"))

  # add_global_p() needs car (through cardx) in gtsummary
  skip_if_not_installed("car")
  skip_if_not_installed("parameters")
  for (m in list(m_lm, m_glm, m_int, m_cox)) {
    expect_parity(add_global_p(tbl_regression(m)), gtsummary::add_global_p(gtsummary::tbl_regression(m)))
    expect_equal(
      add_global_p(tbl_regression(m))$table_body$p.value,
      unname(gtsummary::add_global_p(gtsummary::tbl_regression(m))$table_body$p.value),
      tolerance = 1e-10
    )
  }
  expect_parity(add_global_p(tbl_regression(m_glm), keep = TRUE), gtsummary::add_global_p(gtsummary::tbl_regression(m_glm), keep = TRUE))
  expect_parity(add_global_p(uv_cases[[1]][[1]]), gtsummary::add_global_p(uv_cases[[1]][[2]]))
})

test_that("tbl_stack() matches gtsummary", {
  skip_if_not_installed("broom.helpers", "1.20.0")
  expect_stack_parity <- function(lt_tbl, gt_tbl) {
    expect_parity(lt_tbl, gt_tbl)
    expect_equal(class(lt_tbl)[1], class(gt_tbl)[1])
    expect_equal(names(lt_tbl$tbls), names(gt_tbl$tbls))
    lh <- lt_tbl$table_styling$header
    gh <- gt_tbl$table_styling$header
    expect_equal(lh[!lh$hide, c("column", "label")], gh[!gh$hide, c("column", "label")], ignore_attr = TRUE)
  }

  # ?tbl_stack example 1: an unadjusted and an adjusted model
  l_r1 <- glm(response ~ trt, gtrial, family = binomial) |>
    tbl_regression(exponentiate = TRUE, label = list(trt ~ "Treatment (unadjusted)"))
  g_r1 <- glm(response ~ trt, gtrial, family = binomial) |>
    gtsummary::tbl_regression(exponentiate = TRUE, label = list(trt ~ "Treatment (unadjusted)"))
  l_r2 <- glm(response ~ trt + grade + stage + marker, gtrial, family = binomial) |>
    tbl_regression(include = "trt", exponentiate = TRUE, label = list(trt ~ "Treatment (adjusted)"))
  g_r2 <- glm(response ~ trt + grade + stage + marker, gtrial, family = binomial) |>
    gtsummary::tbl_regression(include = "trt", exponentiate = TRUE, label = list(trt ~ "Treatment (adjusted)"))
  l_stack <- tbl_stack(list(l_r1, l_r2))
  g_stack <- suppressMessages(gtsummary::tbl_stack(list(g_r1, g_r2)))
  expect_stack_parity(l_stack, g_stack)
  expect_equal(names(l_stack$table_body)[1], names(g_stack$table_body)[1])
  expect_equal(l_stack$table_body$tbl_id1, g_stack$table_body$tbl_id1)
  expect_equal(
    as.character(suppressMessages(inline_text(l_stack, variable = trt, column = "estimate"))),
    as.character(suppressMessages(gtsummary::inline_text(g_stack, variable = trt, column = estimate)))
  )

  # summary tables with group headers, ids and labels
  l_s1 <- l_summary(gtrial, include = c(age, grade), by = trt)
  g_s1 <- g_summary(gtrial, include = c(age, grade), by = trt)
  args_cases <- list(
    list(group_header = c("A", "B")),
    list(group_header = c("A", "B"), tbl_ids = c("one", "two"), tbl_id_lbls = c("L1", "L2")),
    list(attr_order = 2L),
    list()
  )
  for (args in args_cases) {
    l_st <- do.call(tbl_stack, c(list(list(l_s1, add_overall(l_s1))), args, list(quiet = TRUE)))
    g_st <- do.call(gtsummary::tbl_stack, c(list(list(g_s1, gtsummary::add_overall(g_s1))), args, list(quiet = TRUE)))
    expect_stack_parity(l_st, g_st)
    expect_equal(
      grep("^(groupname_col|tbl_id)", names(l_st$table_body), value = TRUE),
      grep("^(groupname_col|tbl_id)", names(g_st$table_body), value = TRUE)
    )
  }

  # stacking stacked tables nests the id columns
  l_nest <- tbl_stack(list(tbl_stack(list(l_s1, l_s1), quiet = TRUE), l_s1), quiet = TRUE)
  g_nest <- gtsummary::tbl_stack(list(gtsummary::tbl_stack(list(g_s1, g_s1), quiet = TRUE), g_s1), quiet = TRUE)
  expect_stack_parity(l_nest, g_nest)
  expect_equal(l_nest$table_body$tbl_id2, g_nest$table_body$tbl_id2)
})

test_that("tbl_merge() matches gtsummary", {
  skip_if_not_installed("broom.helpers", "1.20.0")
  skip_if_not_installed("survival")
  expect_merge_parity <- function(lt_tbl, gt_tbl) {
    expect_parity(lt_tbl, gt_tbl)
    expect_equal(class(lt_tbl)[1], class(gt_tbl)[1])
    expect_equal(names(lt_tbl$tbls), names(gt_tbl$tbls))
    lh <- lt_tbl$table_styling$header
    gh <- gt_tbl$table_styling$header
    expect_equal(lh[!lh$hide, c("column", "label")], gh[!gh$hide, c("column", "label")], ignore_attr = TRUE)
    # the hidden body columns differ by design (decisions/0010), so spanners
    # are compared on the visible columns only
    visible <- lh$column[!lh$hide]
    lsh <- lt_tbl$table_styling$spanning_header
    gsh <- gt_tbl$table_styling$spanning_header
    lsh <- lsh[lsh$column %in% visible, c("column", "spanning_header")]
    gsh <- gsh[gsh$column %in% visible, c("column", "spanning_header")]
    expect_equal(
      lsh[order(lsh$column), ],
      as.data.frame(gsh[order(gsh$column), ]),
      ignore_attr = TRUE
    )
  }

  # ?tbl_merge example 1: a logistic and a Cox model side by side
  m_glm <- glm(response ~ trt + grade + age, gtrial, family = binomial)
  m_cox <- survival::coxph(survival::Surv(ttdeath, death) ~ trt + grade + age, gtrial)
  l_r1 <- tbl_regression(m_glm, exponentiate = TRUE)
  g_r1 <- gtsummary::tbl_regression(m_glm, exponentiate = TRUE)
  l_r2 <- tbl_regression(m_cox, exponentiate = TRUE)
  g_r2 <- gtsummary::tbl_regression(m_cox, exponentiate = TRUE)
  l_m <- tbl_merge(list(l_r1, l_r2), tab_spanner = c("**Tumor Response**", "**Time to Death**"))
  g_m <- gtsummary::tbl_merge(list(g_r1, g_r2), tab_spanner = c("**Tumor Response**", "**Time to Death**"))
  expect_merge_parity(l_m, g_m)
  expect_equal(
    as.character(inline_text(l_m, variable = age, column = "estimate_1")),
    as.character(gtsummary::inline_text(g_m, variable = age, column = estimate_1))
  )

  # default and disabled spanners, merge_vars, tbl_ids
  l_s <- l_summary(gtrial, include = c(age, grade), by = trt)
  g_s <- g_summary(gtrial, include = c(age, grade), by = trt)
  expect_merge_parity(suppressMessages(tbl_merge(list(l_s, l_r1))), suppressMessages(gtsummary::tbl_merge(list(g_s, g_r1))))
  expect_merge_parity(
    tbl_merge(list(l_s, l_s), tab_spanner = FALSE, tbl_ids = c("a", "b")),
    gtsummary::tbl_merge(list(g_s, g_s), tab_spanner = FALSE, tbl_ids = c("a", "b"))
  )
  l_mv <- tbl_merge(list(l_s, l_s), merge_vars = c("variable", "label"))
  g_mv <- gtsummary::tbl_merge(list(g_s, g_s), merge_vars = c("variable", "label"))
  expect_merge_parity(l_mv, g_mv)
  expect_equal(names(l_mv$table_body)[1:2], names(g_mv$table_body)[1:2])

  # ?tbl_merge example 2: summary statistics beside univariable models
  l_t3 <- l_summary(gtrial[c("age", "grade", "response")], missing = "no") |>
    add_n() |>
    modify_header(stat_0 = "**Summary Statistics**")
  g_t3 <- g_summary(gtrial[c("age", "grade", "response")], missing = "no") |>
    gtsummary::add_n() |>
    gtsummary::modify_header(stat_0 = "**Summary Statistics**")
  l_t4 <- tbl_uvregression(gtrial[c("ttdeath", "death", "age", "grade", "response")],
                           method = survival::coxph, y = "survival::Surv(ttdeath, death)",
                           exponentiate = TRUE, hide_n = TRUE)
  g_t4 <- gtsummary::tbl_uvregression(gtrial[c("ttdeath", "death", "age", "grade", "response")],
                                      method = survival::coxph, y = "survival::Surv(ttdeath, death)",
                                      exponentiate = TRUE, hide_n = TRUE)
  l_m2 <- suppressMessages(tbl_merge(list(l_t3, l_t4)) |> modify_spanning_header(everything() ~ NA_character_))
  g_m2 <- suppressMessages(gtsummary::tbl_merge(list(g_t3, g_t4)) |> gtsummary::modify_spanning_header(gtsummary::everything() ~ NA_character_))
  expect_parity(l_m2, g_m2)

  # unequal row counts: unmatched rows are appended in the later table's order
  l_u <- suppressMessages(tbl_merge(list(l_summary(gtrial, include = age), l_summary(gtrial, include = c(age, stage)))))
  g_u <- suppressMessages(gtsummary::tbl_merge(list(g_summary(gtrial, include = age), g_summary(gtrial, include = c(age, stage)))))
  expect_merge_parity(l_u, g_u)
  expect_equal(l_u$table_body$label, unname(g_u$table_body$label))

  # a single table is legal
  expect_merge_parity(tbl_merge(list(l_s)), gtsummary::tbl_merge(list(g_s)))
})

test_that("tbl_strata() and tbl_strata2() match gtsummary", {
  expect_strata_parity <- function(lt_tbl, gt_tbl) {
    expect_parity(lt_tbl, gt_tbl)
    expect_equal(class(lt_tbl)[1:2], class(gt_tbl)[1:2])
    expect_equal(names(lt_tbl$tbls), names(gt_tbl$tbls))
    expect_equal(
      as.data.frame(lt_tbl$df_strata),
      as.data.frame(gt_tbl$df_strata),
      ignore_attr = TRUE
    )
  }

  # ?tbl_strata example 1
  d <- gtrial
  d$grade <- paste("Grade", d$grade)
  l_st <- tbl_strata(d[c("age", "grade", "stage", "trt")], strata = grade,
                     .tbl_fun = ~ .x |> tbl_summary(by = trt, missing = "no") |> add_n(),
                     .header = "**{strata}**, N = {n}")
  g_st <- gtsummary::tbl_strata(d[c("age", "grade", "stage", "trt")], strata = grade,
                                .tbl_fun = ~ .x |> gtsummary::tbl_summary(by = trt, missing = "no") |> gtsummary::add_n(),
                                .header = "**{strata}**, N = {n}")
  expect_strata_parity(l_st, g_st)
  lsh <- l_st$table_styling$spanning_header
  gsh <- g_st$table_styling$spanning_header
  visible <- l_st$table_styling$header$column[!l_st$table_styling$header$hide]
  expect_equal(
    lsh[lsh$column %in% visible, ][order(lsh$column[lsh$column %in% visible]), c("column", "spanning_header")],
    as.data.frame(gsh[gsh$column %in% visible, ][order(gsh$column[gsh$column %in% visible]), c("column", "spanning_header")]),
    ignore_attr = TRUE
  )

  # stacked, with several strata columns and .sep
  l_sk <- suppressMessages(tbl_strata(gtrial, strata = c(grade, trt), .sep = " / ",
                                      .tbl_fun = ~ tbl_summary(.x, include = age, missing = "no"),
                                      .combine_with = "tbl_stack", .combine_args = list(quiet = TRUE)))
  g_sk <- suppressMessages(gtsummary::tbl_strata(gtrial, strata = c(grade, trt), .sep = " / ",
                                                 .tbl_fun = ~ gtsummary::tbl_summary(.x, include = age, missing = "no"),
                                                 .combine_with = "tbl_stack", .combine_args = list(quiet = TRUE)))
  expect_strata_parity(l_sk, g_sk)
  expect_equal(l_sk$table_body$tbl_id1_lbl, g_sk$table_body$tbl_id1_lbl)

  # .combine_args overrides, NA strata, character strata in the C locale
  l_ca <- tbl_strata(gtrial, strata = response, .tbl_fun = ~ tbl_summary(.x, include = age),
                     .combine_with = "tbl_stack", .combine_args = list(group_header = NULL, quiet = TRUE))
  g_ca <- gtsummary::tbl_strata(gtrial, strata = response, .tbl_fun = ~ gtsummary::tbl_summary(.x, include = age),
                                .combine_with = "tbl_stack", .combine_args = list(group_header = NULL, quiet = TRUE))
  expect_strata_parity(l_ca, g_ca)
  d2 <- data.frame(s = c("b", "a", "B", "A"), x = c(1.5, 2.5, 3.5, 4.5), stringsAsFactors = FALSE)
  l_ch <- tbl_strata(d2, strata = s, .tbl_fun = ~ tbl_summary(.x, include = x),
                     .combine_with = "tbl_stack", .combine_args = list(quiet = TRUE))
  g_ch <- gtsummary::tbl_strata(d2, strata = s, .tbl_fun = ~ gtsummary::tbl_summary(.x, include = x),
                                .combine_with = "tbl_stack", .combine_args = list(quiet = TRUE))
  expect_strata_parity(l_ch, g_ch)

  # ?tbl_strata example 2 for tbl_strata2(): .y is the evaluated header
  skip_if_not_installed("broom.helpers", "1.20.0")
  d3 <- gtrial
  d3$grade <- paste("Grade", d3$grade)
  l_s2 <- suppressMessages(tbl_strata2(d3[c("grade", "response")], strata = grade,
                      .tbl_fun = ~ .x |>
                        tbl_summary(label = list(response = .y), missing = "no",
                                    statistic = list(response = "{p}%")) |>
                        add_ci(pattern = "{stat} ({ci})") |>
                        modify_header(stat_0 = "**Rate (95% CI)**") |>
                        remove_footnote_header(stat_0),
                      .combine_with = "tbl_stack",
                      .combine_args = list(group_header = NULL))) |>
    modify_caption("**Response Rate by Grade**")
  g_s2 <- suppressMessages(gtsummary::tbl_strata2(d3[c("grade", "response")], strata = grade,
                                 .tbl_fun = ~ .x |>
                                   gtsummary::tbl_summary(label = list(response = .y), missing = "no",
                                                          statistic = list(response = "{p}%")) |>
                                   gtsummary::add_ci(pattern = "{stat} ({ci})") |>
                                   gtsummary::modify_header(stat_0 = "**Rate (95% CI)**") |>
                                   gtsummary::remove_footnote_header(stat_0),
                                 .combine_with = "tbl_stack",
                                 .combine_args = list(group_header = NULL))) |>
    gtsummary::modify_caption("**Response Rate by Grade**")
  expect_strata_parity(l_s2, g_s2)
  expect_equal(as.character(finalize_styling(l_s2)$caption), as.character(g_s2$table_styling$caption))
})

test_that("tbl_strata_nested_stack() matches gtsummary", {
  expect_nested_parity <- function(lt_tbl, gt_tbl) {
    expect_parity(lt_tbl, gt_tbl)
    expect_equal(names(lt_tbl$tbls), names(gt_tbl$tbls))
    expect_equal(
      as.data.frame(lt_tbl$table_body[c("tbl_id1", "tbl_indent_id1", "label")]),
      as.data.frame(gt_tbl$table_body[c("tbl_id1", "tbl_indent_id1", "label")]),
      ignore_attr = TRUE
    )
    expect_equal(names(lt_tbl$call_list), names(gt_tbl$call_list))
  }

  # ?tbl_strata_nested_stack examples 1 and 2
  l_n1 <- tbl_strata_nested_stack(gtrial, strata = trt,
    .tbl_fun = ~ .x |> tbl_summary(include = c(age, grade), missing = "no") |>
      modify_header(all_stat_cols() ~ "**Summary Statistics**"))
  g_n1 <- gtsummary::tbl_strata_nested_stack(gtrial, strata = trt,
    .tbl_fun = ~ .x |> gtsummary::tbl_summary(include = c(age, grade), missing = "no") |>
      gtsummary::modify_header(gtsummary::all_stat_cols() ~ "**Summary Statistics**"))
  expect_nested_parity(l_n1, g_n1)

  l_n2 <- tbl_strata_nested_stack(gtrial, strata = trt,
    .tbl_fun = ~ .x |> tbl_summary(include = c(age, grade), missing = "no") |>
      modify_header(all_stat_cols() ~ "**Summary Statistics**"),
    row_header = "{strata}, n={n}") |>
    modify_bold(columns = "label", rows = tbl_indent_id1 > 0)
  g_n2 <- gtsummary::tbl_strata_nested_stack(gtrial, strata = trt,
    .tbl_fun = ~ .x |> gtsummary::tbl_summary(include = c(age, grade), missing = "no") |>
      gtsummary::modify_header(gtsummary::all_stat_cols() ~ "**Summary Statistics**"),
    row_header = "{strata}, n={n}") |>
    gtsummary::modify_bold(columns = "label", rows = tbl_indent_id1 > 0)
  expect_nested_parity(l_n2, g_n2)

  # two strata with missing values dropped, and the full count set
  d <- gtrial
  d$grade[1:3] <- NA
  l_n3 <- suppressMessages(tbl_strata_nested_stack(d, strata = c(trt, grade),
    .tbl_fun = ~ tbl_summary(.x, include = age, missing = "no"),
    row_header = "{strata} (n={n}, N={N}, p={p})", quiet = TRUE))
  g_n3 <- suppressMessages(gtsummary::tbl_strata_nested_stack(d, strata = c(trt, grade),
    .tbl_fun = ~ gtsummary::tbl_summary(.x, include = age, missing = "no"),
    row_header = "{strata} (n={n}, N={N}, p={p})", quiet = TRUE))
  expect_nested_parity(l_n3, g_n3)
})

test_that("tbl_continuous() matches gtsummary", {
  l_cont <- function(...) suppressMessages(suppressWarnings(tbl_continuous(...)))
  g_cont <- function(...) suppressMessages(suppressWarnings(gtsummary::tbl_continuous(...)))

  expect_parity(l_cont(gtrial, variable = age, include = grade),
                g_cont(gtrial, variable = age, include = grade))
  expect_parity(l_cont(gtrial, variable = age, by = trt, include = c(grade, stage)),
                g_cont(gtrial, variable = age, by = trt, include = c(grade, stage)))
  expect_parity(l_cont(gtrial, variable = marker, by = trt, include = grade),
                g_cont(gtrial, variable = marker, by = trt, include = grade))
  expect_parity(l_cont(gtrial, variable = age, include = response),
                g_cont(gtrial, variable = age, include = response))

  expect_parity(
    l_cont(gtrial, variable = age, by = trt, include = grade, statistic = ~"{mean} ({sd})", digits = ~1),
    g_cont(gtrial, variable = age, by = trt, include = grade, statistic = ~"{mean} ({sd})", digits = ~1)
  )
  expect_parity(
    l_cont(gtrial, variable = age, include = c(grade, response),
           statistic = list(grade ~ "{median} | {N_obs} | {N_miss} | {p95}", response ~ "{mean} ({sd})"),
           digits = list(grade = c(0, 0, 0, 1), response = c(2, 3)),
           label = list(age = "Patient Age", grade = "G"), value = list(response = 1)),
    g_cont(gtrial, variable = age, include = c(grade, response),
           statistic = list(grade ~ "{median} | {N_obs} | {N_miss} | {p95}", response ~ "{mean} ({sd})"),
           digits = list(grade = c(0, 0, 0, 1), response = c(2, 3)),
           label = list(age = "Patient Age", grade = "G"), value = list(response = 1))
  )

  # header footnote: "<variable label>: <stat labels joined by '; '>"
  lt_fn <- l_cont(gtrial, variable = age, by = trt, include = c(grade, stage),
                  statistic = list(grade = "{mean} ({sd})", stage = "{median} ({p25}, {p75})"))
  gt_fn <- g_cont(gtrial, variable = age, by = trt, include = c(grade, stage),
                  statistic = list(grade = "{mean} ({sd})", stage = "{median} ({p25}, {p75})"))
  expect_equal(lt_fn$table_styling$footnote_header$footnote,
               gt_fn$table_styling$footnote_header$footnote)

  expect_parity(
    suppressMessages(add_overall(l_cont(gtrial, variable = age, by = trt, include = grade))),
    suppressMessages(gtsummary::add_overall(g_cont(gtrial, variable = age, by = trt, include = grade)))
  )
  expect_parity(
    add_overall(l_cont(gtrial, variable = age, by = trt, include = grade),
                last = TRUE, statistic = ~"{mean}", digits = ~1),
    gtsummary::add_overall(g_cont(gtrial, variable = age, by = trt, include = grade),
                           last = TRUE, statistic = ~"{mean}", digits = ~1)
  )

  pvals <- function(tbl) {
    b <- as.data.frame(tbl$table_body)
    b$p.value[b$row_type == "label"]
  }
  last_footnote <- function(tbl) {
    f <- tbl$table_styling$footnote_header$footnote
    f[length(f)]
  }
  expect_p_parity <- function(lt_tbl, gt_tbl) {
    expect_equal(pvals(lt_tbl), unname(pvals(gt_tbl)), tolerance = 1e-12)
    expect_equal(last_footnote(lt_tbl), last_footnote(gt_tbl))
    expect_parity(lt_tbl, gt_tbl)
  }
  # by present -> anova_2way for every include variable
  expect_p_parity(
    suppressMessages(add_p(l_cont(gtrial, variable = age, by = trt, include = c(grade, stage)))),
    suppressMessages(gtsummary::add_p(g_cont(gtrial, variable = age, by = trt, include = c(grade, stage))))
  )
  # no by: kruskal.test (three levels), wilcox.test (two), and the NA-counted
  # rule (response has values 0, 1 and NA -> three levels -> kruskal.test)
  expect_p_parity(
    suppressMessages(add_p(l_cont(gtrial, variable = age, include = grade))),
    suppressMessages(gtsummary::add_p(g_cont(gtrial, variable = age, include = grade)))
  )
  expect_p_parity(
    suppressMessages(add_p(l_cont(gtrial, variable = age, include = trt))),
    suppressMessages(gtsummary::add_p(g_cont(gtrial, variable = age, include = trt)))
  )
  expect_p_parity(
    suppressMessages(add_p(l_cont(gtrial, variable = age, include = response))),
    suppressMessages(gtsummary::add_p(g_cont(gtrial, variable = age, include = response)))
  )
  expect_p_parity(
    add_p(l_cont(gtrial, variable = age, include = trt), test = ~"t.test",
          test.args = all_tests("t.test") ~ list(var.equal = TRUE)),
    gtsummary::add_p(g_cont(gtrial, variable = age, include = trt), test = ~"t.test",
                     test.args = gtsummary::all_tests("t.test") ~ list(var.equal = TRUE))
  )
  # custom functions receive the include variable as `variable` and the
  # summarized variable as `continuous_variable`, in both packages
  my_cont_test <- function(data, variable, by, continuous_variable, ...) {
    res <- stats::kruskal.test(data[[continuous_variable]], as.factor(data[[variable]]))
    data.frame(p.value = res$p.value, method = "My Kruskal")
  }
  expect_p_parity(
    add_p(l_cont(gtrial, variable = age, include = grade), test = ~my_cont_test),
    gtsummary::add_p(g_cont(gtrial, variable = age, include = grade), test = ~my_cont_test)
  )

  lt_it <- suppressMessages(add_p(l_cont(gtrial, variable = age, by = trt, include = grade)))
  gt_it <- suppressMessages(gtsummary::add_p(g_cont(gtrial, variable = age, by = trt, include = grade)))
  cases <- list(
    list(variable = "grade", level = "I", column = "Drug A"),
    list(variable = "grade", level = "I", column = "Drug B", pattern = "{median} ({p25}, {p75})"),
    list(variable = "grade", column = "p.value")
  )
  for (args in cases) {
    expect_equal(
      as.character(do.call(inline_text, c(list(lt_it), args))),
      as.character(do.call(gtsummary::inline_text, c(list(gt_it), args)))
    )
  }
})

test_that("themes match gtsummary", {
  expect_theme_parity <- function(lt_theme, gt_theme, lt_build, gt_build) {
    lt_tbl <- with_ltsummary_theme(lt_theme, suppressMessages(suppressWarnings(lt_build())))
    gt_tbl <- gtsummary::with_gtsummary_theme(gt_theme, suppressMessages(suppressWarnings(gt_build())))
    expect_parity(lt_tbl, gt_tbl)
    lt_tbl
  }

  # mean_sd changes the statistics and the default tests
  expect_theme_parity(
    theme_ltsummary_mean_sd(set_theme = FALSE),
    gtsummary::theme_gtsummary_mean_sd(set_theme = FALSE),
    function() add_p(tbl_summary(gtrial, by = trt, include = c(age, marker, grade))),
    function() gtsummary::add_p(gtsummary::tbl_summary(gtrial, by = trt, include = c(age, marker, grade)))
  )
  expect_theme_parity(
    theme_ltsummary_mean_sd(set_theme = FALSE),
    gtsummary::theme_gtsummary_mean_sd(set_theme = FALSE),
    function() add_p(tbl_summary(gtrial, by = grade, include = age, missing = "no")),
    function() gtsummary::add_p(gtsummary::tbl_summary(gtrial, by = grade, include = age, missing = "no"))
  )

  # continuous2 and eda change the default type and the percent digits
  expect_theme_parity(
    theme_ltsummary_continuous2(set_theme = FALSE),
    gtsummary::theme_gtsummary_continuous2(set_theme = FALSE),
    function() tbl_summary(gtrial, include = c(age, grade)),
    function() gtsummary::tbl_summary(gtrial, include = c(age, grade))
  )
  expect_theme_parity(
    theme_ltsummary_eda(set_theme = FALSE),
    gtsummary::theme_gtsummary_eda(set_theme = FALSE),
    function() tbl_summary(gtrial, by = trt, include = c(age, grade)),
    function() gtsummary::tbl_summary(gtrial, by = trt, include = c(age, grade))
  )

  # jama: en-dash quartiles, row stat labels with IQR, merged difference column
  expect_theme_parity(
    theme_ltsummary_journal("jama", set_theme = FALSE),
    gtsummary::theme_gtsummary_journal("jama", set_theme = FALSE),
    function() tbl_summary(gtrial, by = trt, include = c(age, grade)),
    function() gtsummary::tbl_summary(gtrial, by = trt, include = c(age, grade))
  )
  expect_theme_parity(
    theme_ltsummary_journal("jama", set_theme = FALSE),
    gtsummary::theme_gtsummary_journal("jama", set_theme = FALSE),
    function() add_difference(tbl_summary(gtrial, by = trt, include = age, missing = "no")),
    function() gtsummary::add_difference(gtsummary::tbl_summary(gtrial, by = trt, include = age, missing = "no"))
  )

  # lancet: interpunct decimal mark, journal p-value rounding
  lt_lancet <- expect_theme_parity(
    theme_ltsummary_journal("lancet", set_theme = FALSE),
    gtsummary::theme_gtsummary_journal("lancet", set_theme = FALSE),
    function() add_p(tbl_summary(gtrial, by = trt, include = c(marker, grade), missing = "no")),
    function() gtsummary::add_p(gtsummary::tbl_summary(gtrial, by = trt, include = c(marker, grade), missing = "no"))
  )
  # nejm: footnote gsub
  lt_nejm <- with_ltsummary_theme(
    theme_ltsummary_journal("nejm", set_theme = FALSE),
    tbl_summary(gtrial, include = age, missing = "no")
  )
  gt_nejm <- gtsummary::with_gtsummary_theme(
    gtsummary::theme_gtsummary_journal("nejm", set_theme = FALSE),
    gtsummary::tbl_summary(gtrial, include = age, missing = "no")
  )
  expect_equal(
    lt_nejm$table_styling$footnote_header$footnote[1],
    gt_nejm$table_styling$footnote_header$footnote[1]
  )

  # language: translated labels, headers, footnotes
  lt_fr <- expect_theme_parity(
    theme_ltsummary_language("fr", set_theme = FALSE),
    gtsummary::theme_gtsummary_language("fr", set_theme = FALSE),
    function() add_p(tbl_summary(gtrial, by = trt, include = c(age, grade))),
    function() gtsummary::add_p(gtsummary::tbl_summary(gtrial, by = trt, include = c(age, grade)))
  )
  gt_fr <- gtsummary::with_gtsummary_theme(
    gtsummary::theme_gtsummary_language("fr", set_theme = FALSE),
    suppressMessages(gtsummary::add_p(gtsummary::tbl_summary(gtrial, by = trt, include = c(age, grade))))
  )
  expect_equal(
    with_ltsummary_theme(
      theme_ltsummary_language("fr", set_theme = FALSE),
      {
        x <- suppressMessages(add_p(tbl_summary(gtrial, by = trt, include = c(age, grade))))
        fh <- x$table_styling$footnote_header
        fh$footnote[fh$column == "p.value"]
      }
    ),
    {
      fh <- gt_fr$table_styling$footnote_header
      fh$footnote[fh$column == "p.value" & !fh$remove]
    }
  )

  # Bosnian, added in gtsummary 2.6.0: the same table, headers and footnotes
  lt_ba <- expect_theme_parity(
    theme_ltsummary_language("ba", set_theme = FALSE),
    gtsummary::theme_gtsummary_language("ba", set_theme = FALSE),
    function() add_overall(add_p(tbl_summary(gtrial, by = trt, include = c(age, grade)))),
    function() gtsummary::add_overall(gtsummary::add_p(gtsummary::tbl_summary(gtrial, by = trt, include = c(age, grade))))
  )
  gt_ba <- gtsummary::with_gtsummary_theme(
    gtsummary::theme_gtsummary_language("ba", set_theme = FALSE),
    suppressMessages(gtsummary::add_overall(gtsummary::add_p(gtsummary::tbl_summary(gtrial, by = trt, include = c(age, grade)))))
  )
  header_labels <- function(x) {
    h <- x$table_styling$header
    h$label[match(c("label", "stat_0", "p.value"), h$column)]
  }
  expect_equal(header_labels(lt_ba), header_labels(gt_ba))
  expect_equal(
    {
      fh <- lt_ba$table_styling$footnote_header
      fh$footnote[fh$column == "p.value"]
    },
    {
      fh <- gt_ba$table_styling$footnote_header
      fh$footnote[fh$column == "p.value" & !fh$remove]
    }
  )

  # language with a comma decimal mark: marks and separators flow to the cells
  expect_theme_parity(
    theme_ltsummary_language("de", decimal.mark = ",", big.mark = ".", set_theme = FALSE),
    gtsummary::theme_gtsummary_language("de", decimal.mark = ",", big.mark = ".", set_theme = FALSE),
    function() tbl_summary(gtrial, include = marker, missing = "no"),
    function() gtsummary::tbl_summary(gtrial, include = marker, missing = "no")
  )
})

test_that("tbl_butcher() matches gtsummary", {
  expect_parity(
    tbl_butcher(l_summary(gtrial, by = trt)),
    gtsummary::tbl_butcher(g_summary(gtrial, by = trt))
  )
})

test_that("modify_footnote_spanning_header() matches gtsummary", {
  lt_tbl <- l_summary(trial, by = trt, include = age) |> add_overall()
  gt_tbl <- g_summary(trial, by = trt, include = age) |> gtsummary::add_overall()
  expect_equal(
    modify_footnote_spanning_header(lt_tbl, "N = {N}, {level}", columns = c(stat_1, stat_2)) |>
      modify_footnote_spanning_header("All", columns = all_stat_cols(), level = 2) |>
      with(table_styling$footnote_spanning_header[c("column", "footnote", "level")]),
    gtsummary::modify_footnote_spanning_header(gt_tbl, "N = {N}, {level}", columns = c(stat_1, stat_2)) |>
      gtsummary::modify_footnote_spanning_header("All", columns = gtsummary::all_stat_cols(), level = 2) |>
      with(as.data.frame(table_styling$footnote_spanning_header)[c("column", "footnote", "level")])
  )
})

test_that("separate_p_footnotes() matches gtsummary", {
  lt <- suppressMessages(l_summary(gtrial, by = trt, include = c(age, grade)) |> add_p()) |>
    separate_p_footnotes()
  gt <- suppressMessages(g_summary(gtrial, by = trt, include = c(age, grade)) |> gtsummary::add_p()) |>
    gtsummary::separate_p_footnotes()
  expect_parity(lt, gt)
  expect_equal(
    lt$table_styling$footnote_body[c("column", "footnote")],
    gt$table_styling$footnote_body[c("column", "footnote")],
    ignore_attr = TRUE
  )

  lt_d <- suppressMessages(
    l_summary(gtrial, by = trt, include = c(age, response), missing = "no") |> add_difference()
  ) |>
    separate_p_footnotes()
  gt_d <- suppressMessages(
    g_summary(gtrial, by = trt, include = c(age, response), missing = "no") |> gtsummary::add_difference()
  ) |>
    gtsummary::separate_p_footnotes()
  expect_parity(lt_d, gt_d)
  expect_equal(
    lt_d$table_styling$footnote_body[c("column", "footnote")],
    gt_d$table_styling$footnote_body[c("column", "footnote")],
    ignore_attr = TRUE
  )
})

test_that("add_variable_group_header() matches gtsummary", {
  expect_parity(
    l_summary(gtrial, include = c(age, marker, grade), missing = "no") |>
      add_variable_group_header(header = "Group", variables = c(age, marker)),
    g_summary(gtrial, include = c(age, marker, grade), missing = "no") |>
      gtsummary::add_variable_group_header(header = "Group", variables = c(age, marker))
  )
  expect_parity(
    l_summary(gtrial, include = c(age, marker, stage, grade), missing = "no") |>
      add_variable_group_header("Measures", variables = c(age, marker)) |>
      add_variable_group_header("Tumor Facts", variables = c(stage, grade)),
    g_summary(gtrial, include = c(age, marker, stage, grade), missing = "no") |>
      gtsummary::add_variable_group_header("Measures", variables = c(age, marker)) |>
      gtsummary::add_variable_group_header("Tumor Facts", variables = c(stage, grade))
  )
})

test_that("combine_terms() matches gtsummary", {
  skip_if_not_installed("broom.helpers", "1.20.0")
  # data referenced by namespace so gtsummary's update() refit can re-find it
  m <- glm(response ~ marker + I(marker^2) + grade,
           data = na.omit(gtsummary::trial[c("response", "marker", "grade")]),
           family = binomial)
  expect_parity(
    tbl_regression(m, exponentiate = TRUE) |>
      combine_terms(. ~ . - marker - I(marker^2), label = "Marker (non-linear terms)", test = "LRT"),
    gtsummary::tbl_regression(m, exponentiate = TRUE) |>
      gtsummary::combine_terms(. ~ . - marker - I(marker^2), label = "Marker (non-linear terms)", test = "LRT")
  )
  m2 <- lm(age ~ marker + grade, data = na.omit(gtsummary::trial[c("age", "marker", "grade")]))
  expect_parity(
    tbl_regression(m2) |> combine_terms(. ~ . - grade),
    gtsummary::tbl_regression(m2) |> gtsummary::combine_terms(. ~ . - grade)
  )
})

test_that("tbl_likert() matches gtsummary", {
  lk_lv <- c("Strongly Disagree", "Disagree", "Agree", "Strongly Agree")
  set.seed(11235)
  df_likert <- data.frame(
    recommend_friend = sample(lk_lv, size = 20, replace = TRUE) |> factor(levels = lk_lv),
    regret_purchase = sample(lk_lv, size = 20, replace = TRUE) |> factor(levels = lk_lv)
  )
  df_likert$recommend_friend[3] <- NA
  expect_parity(tbl_likert(df_likert), gtsummary::tbl_likert(df_likert))
  expect_parity(
    tbl_likert(df_likert, statistic = ~"{n}/{N} ({p}%)", digits = ~c(0, 0, 1),
               label = list(regret_purchase = "Regret"), sort = "descending"),
    gtsummary::tbl_likert(df_likert, statistic = ~"{n}/{N} ({p}%)", digits = ~c(0, 0, 1),
                          label = list(regret_purchase = "Regret"), sort = "descending")
  )
  expect_parity(
    add_n(tbl_likert(df_likert)),
    gtsummary::add_n(gtsummary::tbl_likert(df_likert))
  )
  expect_parity(
    add_n(tbl_likert(df_likert), statistic = "{N_nonmiss} / {N_obs}", last = TRUE),
    gtsummary::add_n(gtsummary::tbl_likert(df_likert), statistic = "{N_nonmiss} / {N_obs}", last = TRUE)
  )
  expect_parity(
    tbl_merge(list(tbl_likert(df_likert), tbl_likert(df_likert, sort = "descending")),
              tab_spanner = c("**Up**", "**Down**")),
    gtsummary::tbl_merge(list(gtsummary::tbl_likert(df_likert),
                              gtsummary::tbl_likert(df_likert, sort = "descending")),
                         tab_spanner = c("**Up**", "**Down**"))
  )
})

test_that("tbl_hierarchical() and tbl_hierarchical_count() match gtsummary", {
  ae <- data.frame(
    id = c(1L, 1L, 1L, 2L, 2L, 3L, 5L, 5L, 6L),
    trt = c("A", "A", "A", "A", "A", "A", "B", "B", "B"),
    soc = c("Nerv", "Nerv", "GI", "Nerv", "GI", "GI", "Nerv", "GI", "GI"),
    term = c("Head", "Head", "Naus", "Dizz", "Naus", "Vomi", "Head", "Naus", "Naus"),
    grade = factor(c("Mild", "Severe", "Mild", "Mild", "Mild", "Severe", "Mild", "Mild", "Severe"),
                   levels = c("Mild", "Severe"), ordered = TRUE)
  )
  adsl <- data.frame(id = 1:8, trt = rep(c("A", "B"), each = 4))
  expect_hier_parity <- function(lt, gt) {
    expect_parity(lt, gt)
    expect_equal(
      lt$table_styling$header$label[!lt$table_styling$header$hide],
      gt$table_styling$header$label[!gt$table_styling$header$hide]
    )
  }
  expect_hier_parity(
    tbl_hierarchical(ae, variables = c(soc, term), by = trt, denominator = adsl,
                     id = id, overall_row = TRUE),
    gtsummary::tbl_hierarchical(ae, variables = c(soc, term), by = trt, denominator = adsl,
                                id = id, overall_row = TRUE)
  )
  suppressMessages(expect_hier_parity(
    tbl_hierarchical(ae, variables = c(soc, term, grade), by = trt, denominator = adsl, id = id),
    gtsummary::tbl_hierarchical(ae, variables = c(soc, term, grade), by = trt, denominator = adsl, id = id)
  ))
  expect_hier_parity(
    tbl_hierarchical(ae, variables = c(soc, term), by = trt, denominator = adsl,
                     id = id, include = term),
    gtsummary::tbl_hierarchical(ae, variables = c(soc, term), by = trt, denominator = adsl,
                                id = id, include = term)
  )
  expect_hier_parity(
    tbl_hierarchical(ae, variables = c(soc, term), denominator = adsl, id = id),
    gtsummary::tbl_hierarchical(ae, variables = c(soc, term), denominator = adsl, id = id)
  )
  expect_hier_parity(
    tbl_hierarchical(ae, variables = c(soc, term), by = trt, denominator = 10L, id = id),
    gtsummary::tbl_hierarchical(ae, variables = c(soc, term), by = trt, denominator = 10L, id = id)
  )
  suppressMessages(expect_hier_parity(
    tbl_hierarchical(ae, variables = c(soc, grade), by = trt, denominator = adsl, id = id),
    gtsummary::tbl_hierarchical(ae, variables = c(soc, grade), by = trt, denominator = adsl, id = id)
  ))
  suppressMessages(expect_hier_parity(
    tbl_hierarchical(ae, variables = c(soc, grade), by = trt, denominator = adsl,
                     id = id, include = grade),
    gtsummary::tbl_hierarchical(ae, variables = c(soc, grade), by = trt, denominator = adsl,
                                id = id, include = grade)
  ))
  expect_hier_parity(
    tbl_hierarchical(ae, variables = c(soc, term), by = trt, denominator = adsl, id = id,
                     statistic = ~"{n}/{N}", digits = ~list(p = 1), label = list(soc = "Organ Class")),
    gtsummary::tbl_hierarchical(ae, variables = c(soc, term), by = trt, denominator = adsl, id = id,
                                statistic = ~"{n}/{N}", digits = ~list(p = 1), label = list(soc = "Organ Class"))
  )
  expect_hier_parity(
    tbl_hierarchical_count(ae, variables = c(soc, term), by = trt, overall_row = TRUE),
    gtsummary::tbl_hierarchical_count(ae, variables = c(soc, term), by = trt, overall_row = TRUE)
  )
  expect_hier_parity(
    tbl_hierarchical_count(ae, variables = c(soc, term), denominator = adsl),
    gtsummary::tbl_hierarchical_count(ae, variables = c(soc, term), denominator = adsl)
  )
})

test_that("sort_hierarchical() and filter_hierarchical() match gtsummary", {
  ae <- data.frame(
    id = c(1L, 1L, 1L, 2L, 2L, 3L, 5L, 5L, 6L),
    trt = c("A", "A", "A", "A", "A", "A", "B", "B", "B"),
    soc = c("Nerv", "Nerv", "GI", "Nerv", "GI", "GI", "Nerv", "GI", "GI"),
    term = c("Head", "Head", "Naus", "Dizz", "Naus", "Vomi", "Head", "Naus", "Naus")
  )
  adsl <- data.frame(id = 1:8, trt = rep(c("A", "B"), each = 4))
  lt_tbl <- tbl_hierarchical(ae, variables = c(soc, term), by = trt,
                             denominator = adsl, id = id, overall_row = TRUE)
  gt_tbl <- gtsummary::tbl_hierarchical(ae, variables = c(soc, term), by = trt,
                                        denominator = adsl, id = id, overall_row = TRUE)
  expect_parity(sort_hierarchical(lt_tbl), gtsummary::sort_hierarchical(gt_tbl))
  expect_parity(
    sort_hierarchical(sort_hierarchical(lt_tbl), "alphanumeric"),
    gtsummary::sort_hierarchical(gtsummary::sort_hierarchical(gt_tbl), "alphanumeric")
  )
  expect_parity(
    sort_hierarchical(lt_tbl, sort = list(soc = "descending", term = "alphanumeric")),
    gtsummary::sort_hierarchical(gt_tbl, sort = list(soc = "descending", term = "alphanumeric"))
  )
  lt_inc <- tbl_hierarchical(ae, variables = c(soc, term), by = trt,
                             denominator = adsl, id = id, include = term)
  gt_inc <- gtsummary::tbl_hierarchical(ae, variables = c(soc, term), by = trt,
                                        denominator = adsl, id = id, include = term)
  expect_parity(
    suppressMessages(sort_hierarchical(lt_inc)),
    suppressMessages(gtsummary::sort_hierarchical(gt_inc))
  )
  expect_parity(filter_hierarchical(lt_tbl, n > 1), gtsummary::filter_hierarchical(gt_tbl, n > 1))
  expect_parity(
    filter_hierarchical(lt_tbl, n > 1, keep_empty = TRUE),
    gtsummary::filter_hierarchical(gt_tbl, n > 1, keep_empty = TRUE)
  )
  expect_parity(
    filter_hierarchical(lt_tbl, p_overall > 0.4),
    gtsummary::filter_hierarchical(gt_tbl, p_overall > 0.4)
  )
  expect_parity(
    suppressMessages(filter_hierarchical(lt_tbl, n_2 > 1)),
    suppressMessages(gtsummary::filter_hierarchical(gt_tbl, n_2 > 1))
  )
  expect_parity(
    filter_hierarchical(lt_tbl, n >= 1 & trt == "B"),
    gtsummary::filter_hierarchical(gt_tbl, n >= 1 & trt == "B")
  )
  expect_parity(
    filter_hierarchical(lt_tbl, n > 2, var = soc),
    gtsummary::filter_hierarchical(gt_tbl, n > 2, var = soc)
  )
  cnt_lt <- tbl_hierarchical_count(ae, variables = c(soc, term), by = trt)
  cnt_gt <- gtsummary::tbl_hierarchical_count(ae, variables = c(soc, term), by = trt)
  expect_parity(sort_hierarchical(cnt_lt), gtsummary::sort_hierarchical(cnt_gt))
  # by_level restricts the descending sums to one arm (gtsummary 2.6.0)
  expect_parity(sort_hierarchical(lt_tbl, by_level = "A"), gtsummary::sort_hierarchical(gt_tbl, by_level = "A"))
  expect_parity(sort_hierarchical(lt_tbl, by_level = "B"), gtsummary::sort_hierarchical(gt_tbl, by_level = "B"))
  expect_parity(sort_hierarchical(cnt_lt, by_level = "A"), gtsummary::sort_hierarchical(cnt_gt, by_level = "A"))
  # rate differences between the two arms, in both directions (gtsummary 2.6.0)
  expect_parity(add_difference(lt_tbl), gtsummary::add_difference(gt_tbl))
  expect_parity(add_difference(lt_tbl, levels = c("B", "A")), gtsummary::add_difference(gt_tbl, levels = c("B", "A")))
  expect_parity(filter_hierarchical(cnt_lt, n > 1), gtsummary::filter_hierarchical(cnt_gt, n > 1))

  expect_hier_overall_parity <- function(lt, gt) {
    expect_parity(lt, gt)
    expect_equal(
      lt$table_styling$header$label[lt$table_styling$header$column == "stat_0"],
      gt$table_styling$header$label[gt$table_styling$header$column == "stat_0"]
    )
  }
  expect_hier_overall_parity(add_overall(lt_tbl), gtsummary::add_overall(gt_tbl))
  expect_hier_overall_parity(
    add_overall(lt_tbl, last = TRUE, statistic = ~"{n}"),
    gtsummary::add_overall(gt_tbl, last = TRUE, statistic = ~"{n}")
  )
  expect_hier_overall_parity(add_overall(cnt_lt), gtsummary::add_overall(cnt_gt))
  cnt_lt_d <- tbl_hierarchical_count(ae, variables = c(soc, term), by = trt, denominator = adsl)
  cnt_gt_d <- gtsummary::tbl_hierarchical_count(ae, variables = c(soc, term), by = trt, denominator = adsl)
  expect_hier_overall_parity(add_overall(cnt_lt_d), gtsummary::add_overall(cnt_gt_d))
})

test_that("tbl_hierarchical() reproduces the gtsummary ADAE example", {
  skip_if_not_installed("cards")
  adae <- cards::ADAE[cards::ADAE$AESOC %in% unique(cards::ADAE$AESOC)[1:3], ]
  expect_parity(
    tbl_hierarchical(adae, variables = c(AESOC, AETERM), by = TRTA,
                     denominator = cards::ADSL, id = USUBJID, overall_row = TRUE),
    suppressMessages(
      gtsummary::tbl_hierarchical(adae, variables = c(AESOC, AETERM), by = TRTA,
                                  denominator = cards::ADSL, id = USUBJID, overall_row = TRUE)
    )
  )
  expect_parity(
    sort_hierarchical(tbl_hierarchical(adae, variables = c(AESOC, AETERM), by = TRTA,
                                       denominator = cards::ADSL, id = USUBJID), by_level = "Placebo"),
    suppressMessages(gtsummary::sort_hierarchical(
      gtsummary::tbl_hierarchical(adae, variables = c(AESOC, AETERM), by = TRTA,
                                  denominator = cards::ADSL, id = USUBJID), by_level = "Placebo"
    ))
  )
})

test_that("add_difference() on a hierarchical table matches gtsummary", {
  skip_if_not_installed("cards")
  adae <- cards::ADAE[cards::ADAE$AESOC %in% unique(cards::ADAE$AESOC)[1:3], ]
  lt <- tbl_hierarchical(adae, variables = c(AESOC, AETERM), by = TRTA, denominator = cards::ADSL, id = USUBJID)
  gt <- suppressMessages(
    gtsummary::tbl_hierarchical(adae, variables = c(AESOC, AETERM), by = TRTA, denominator = cards::ADSL, id = USUBJID)
  )
  lv <- c("Xanomeline High Dose", "Placebo")
  expect_parity(add_difference(lt, levels = lv), gtsummary::add_difference(gt, levels = lv))
  expect_parity(
    add_difference(add_overall(lt), levels = lv),
    gtsummary::add_difference(gtsummary::add_overall(gt), levels = lv)
  )
  expect_parity(
    add_difference(sort_hierarchical(lt), levels = lv),
    gtsummary::add_difference(gtsummary::sort_hierarchical(gt), levels = lv)
  )
  expect_parity(
    add_difference(lt, levels = lv, statistic = "{estimate}", estimate_fun = label_style_sigfig(digits = 3)),
    gtsummary::add_difference(gt, levels = lv, statistic = "{estimate}", estimate_fun = gtsummary::label_style_sigfig(digits = 3))
  )
  lt_row <- tbl_hierarchical(adae, variables = c(AESOC, AETERM), by = TRTA, denominator = cards::ADSL,
                             id = USUBJID, overall_row = TRUE)
  gt_row <- suppressMessages(
    gtsummary::tbl_hierarchical(adae, variables = c(AESOC, AETERM), by = TRTA, denominator = cards::ADSL,
                                id = USUBJID, overall_row = TRUE)
  )
  expect_parity(add_difference(lt_row, levels = lv), gtsummary::add_difference(gt_row, levels = lv))

})

test_that("tbl_wide_summary() matches gtsummary", {
  expect_parity(
    tbl_wide_summary(gtrial, include = c(age, marker)),
    gtsummary::tbl_wide_summary(gtrial, include = c(age, marker))
  )
  expect_parity(
    tbl_wide_summary(gtrial, include = c(response, grade)),
    gtsummary::tbl_wide_summary(gtrial, include = c(response, grade))
  )
  expect_parity(
    tbl_wide_summary(gtrial, include = grade, statistic = "{n} ({p}%)"),
    gtsummary::tbl_wide_summary(gtrial, include = grade, statistic = "{n} ({p}%)")
  )
  expect_parity(
    tbl_wide_summary(gtrial, include = c(response, grade), value = list(response = 0),
                     digits = list(response = c(0, 1)), label = list(grade = "Tumor Grade"),
                     sort = ~"frequency"),
    gtsummary::tbl_wide_summary(gtrial, include = c(response, grade), value = list(response = 0),
                                digits = list(response = c(0, 1)), label = list(grade = "Tumor Grade"),
                                sort = ~"frequency")
  )
  expect_parity(
    tbl_wide_summary(gtrial, include = c(age, marker), statistic = c("{mean} ({sd})", "{min}, {max}")),
    gtsummary::tbl_wide_summary(gtrial, include = c(age, marker), statistic = c("{mean} ({sd})", "{min}, {max}"))
  )
  expect_parity(
    tbl_strata(gtrial, strata = trt, ~tbl_wide_summary(.x, include = c(age, marker))),
    gtsummary::tbl_strata(gtrial, strata = trt, ~gtsummary::tbl_wide_summary(.x, include = c(age, marker)))
  )
})

test_that("tbl_custom_summary() and its helpers match gtsummary", {
  my_mean <- function(data, ...) data.frame(mymean = mean(data$age, na.rm = TRUE))
  expect_parity(
    suppressMessages(add_overall(tbl_custom_summary(
      gtrial, by = trt, include = grade,
      stat_fns = ~my_mean, statistic = ~"{mymean}", overall_row = TRUE
    ))),
    suppressMessages(gtsummary::add_overall(gtsummary::tbl_custom_summary(
      gtrial, by = trt, include = grade,
      stat_fns = ~my_mean, statistic = ~"{mymean}", overall_row = TRUE
    )))
  )
  expect_parity(
    tbl_custom_summary(gtrial, by = trt, include = c(stage, grade),
                       stat_fns = ~proportion_summary("response", value = 1),
                       statistic = ~"{n}/{N} = {prop}% ({conf.low}; {conf.high})",
                       digits = ~list(prop = label_style_percent(digits = 1),
                                      conf.low = 2, conf.high = 2)),
    gtsummary::tbl_custom_summary(gtrial, by = trt, include = c(stage, grade),
                                  stat_fns = ~gtsummary::proportion_summary("response", value = 1),
                                  statistic = ~"{n}/{N} = {prop}% ({conf.low}; {conf.high})",
                                  digits = ~list(prop = gtsummary::label_style_percent(digits = 1),
                                                 conf.low = 2, conf.high = 2))
  )
  expect_parity(
    tbl_custom_summary(gtrial, include = grade,
                       stat_fns = ~ratio_summary("response", "ttdeath"),
                       statistic = ~"{ratio} [{conf.low}; {conf.high}] ({num}/{denom})",
                       digits = ~c(3, 2, 2, 0, 0)),
    gtsummary::tbl_custom_summary(gtrial, include = grade,
                                  stat_fns = ~gtsummary::ratio_summary("response", "ttdeath"),
                                  statistic = ~"{ratio} [{conf.low}; {conf.high}] ({num}/{denom})",
                                  digits = ~c(3, 2, 2, 0, 0))
  )
  expect_parity(
    suppressMessages(tbl_custom_summary(gtrial, by = trt, include = c(age, marker),
                                        stat_fns = ~my_mean, statistic = ~"{mymean}",
                                        missing = "always", missing_text = "Missing!")),
    suppressMessages(gtsummary::tbl_custom_summary(gtrial, by = trt, include = c(age, marker),
                                                   stat_fns = ~my_mean, statistic = ~"{mymean}",
                                                   missing = "always", missing_text = "Missing!"))
  )
  m_s <- function(data, ...) {
    data.frame(m = mean(data$age, na.rm = TRUE), s = stats::sd(data$age, na.rm = TRUE))
  }
  expect_parity(
    suppressMessages(tbl_custom_summary(gtrial, by = trt, include = grade,
                                        type = ~"continuous2", stat_fns = ~m_s,
                                        statistic = ~c("{m}", "{s}"), digits = ~1)),
    suppressMessages(gtsummary::tbl_custom_summary(gtrial, by = trt, include = grade,
                                                   type = ~"continuous2", stat_fns = ~m_s,
                                                   statistic = ~c("{m}", "{s}"), digits = ~1))
  )
  lt_p <- suppressMessages(add_p(tbl_custom_summary(gtrial, by = trt, include = grade,
                                                    stat_fns = ~my_mean, statistic = ~"{mymean}")))
  gt_p <- suppressMessages(gtsummary::add_p(gtsummary::tbl_custom_summary(
    gtrial, by = trt, include = grade, stat_fns = ~my_mean, statistic = ~"{mymean}"
  )))
  expect_parity(lt_p, gt_p)
  expect_parity(
    add_stat_label(suppressMessages(tbl_custom_summary(gtrial, by = trt, include = grade,
                                                       stat_fns = ~my_mean, statistic = ~"{mymean}"))),
    gtsummary::add_stat_label(suppressMessages(gtsummary::tbl_custom_summary(
      gtrial, by = trt, include = grade, stat_fns = ~my_mean, statistic = ~"{mymean}"
    )))
  )
})

test_that("tbl_split_by_rows() and tbl_split_by_columns() match gtsummary", {
  lt_tbl <- l_summary(gtrial, by = trt, include = c(age, grade, stage), missing = "no")
  gt_tbl <- g_summary(gtrial, by = trt, include = c(age, grade, stage), missing = "no")
  expect_split_parity <- function(lt_split, gt_split) {
    expect_equal(length(lt_split), length(gt_split))
    for (i in seq_along(lt_split)) expect_parity(lt_split[[i]], gt_split[[i]])
  }
  expect_split_parity(
    tbl_split_by_rows(lt_tbl, variables = c(age, grade)),
    gtsummary::tbl_split_by_rows(gt_tbl, variables = c(age, grade))
  )
  expect_split_parity(
    tbl_split_by_rows(lt_tbl, row_numbers = c(2, 5)),
    gtsummary::tbl_split_by_rows(gt_tbl, row_numbers = c(2, 5))
  )
  lt_lvl <- tbl_split_by_rows(lt_tbl, variable_level = var_label)
  gt_lvl <- gtsummary::tbl_split_by_rows(gt_tbl, variable_level = var_label)
  expect_split_parity(lt_lvl, gt_lvl)
  expect_equal(
    vapply(lt_lvl, attr, character(1), "variable_level"),
    vapply(gt_lvl, attr, character(1), "variable_level")
  )
  expect_split_parity(
    tbl_split_by_columns(lt_tbl, groups = list("stat_1", "stat_2")),
    gtsummary::tbl_split_by_columns(gt_tbl, groups = list("stat_1", "stat_2"))
  )
  expect_split_parity(
    tbl_split_by_rows(lt_tbl, variables = age) |>
      tbl_split_by_columns(groups = list("stat_1", "stat_2")),
    gtsummary::tbl_split_by_rows(gt_tbl, variables = age) |>
      gtsummary::tbl_split_by_columns(groups = list("stat_1", "stat_2"))
  )
  # a list splits again by row number and by level (gtsummary 2.7.0)
  lt_grade <- tbl_split_by_rows(lt_tbl, variables = grade)
  gt_grade <- gtsummary::tbl_split_by_rows(gt_tbl, variables = grade)
  expect_split_parity(tbl_split_by_rows(lt_grade, row_numbers = 2), gtsummary::tbl_split_by_rows(gt_grade, row_numbers = 2))
  again <- list(
    list(tbl_split_by_rows(lt_grade, variable_level = var_label), gtsummary::tbl_split_by_rows(gt_grade, variable_level = var_label)),
    list(tbl_split_by_rows(lt_lvl, row_numbers = 1), gtsummary::tbl_split_by_rows(gt_lvl, row_numbers = 1))
  )
  for (pair in again) {
    expect_split_parity(pair[[1]], pair[[2]])
    expect_equal(vapply(pair[[1]], attr, character(1), "variable_level"), vapply(pair[[2]], attr, character(1), "variable_level"))
  }
})

test_that("add_significance_stars() matches gtsummary", {
  skip_if_not_installed("broom.helpers", "1.20.0")
  skip_if_not_installed("survival")
  expect_stars_parity <- function(lt_tbl, gt_tbl) {
    expect_parity(lt_tbl, gt_tbl)
    lh <- lt_tbl$table_styling$header
    gh <- gt_tbl$table_styling$header
    expect_equal(lh[!lh$hide, c("column", "label")], gh[!gh$hide, c("column", "label")], ignore_attr = TRUE)
    lt_fh <- finalize_styling(lt_tbl)$footnote_header
    gt_fh <- gt_tbl$table_styling$footnote_header
    col <- lt_fh$column[grepl("p<", lt_fh$footnote, fixed = TRUE)][1]
    expect_equal(lt_fh$footnote[lt_fh$column == col], gt_fh$footnote[gt_fh$column == col & !gt_fh$remove])
  }
  m_lung <- lm(time ~ ph.ecog + sex, survival::lung)
  lt_reg <- tbl_regression(m_lung, label = list(ph.ecog = "ECOG Score", sex = "Sex"))
  gt_reg <- gtsummary::tbl_regression(m_lung, label = list(ph.ecog = "ECOG Score", sex = "Sex"))
  expect_stars_parity(add_significance_stars(lt_reg), gtsummary::add_significance_stars(gt_reg))
  expect_stars_parity(
    add_significance_stars(lt_reg, hide_ci = FALSE, hide_p = FALSE),
    gtsummary::add_significance_stars(gt_reg, hide_ci = FALSE, hide_p = FALSE)
  )
  expect_stars_parity(
    add_significance_stars(lt_reg, pattern = "{estimate} ({conf.low}, {conf.high}){stars}", hide_ci = TRUE, hide_se = TRUE),
    gtsummary::add_significance_stars(gt_reg, pattern = "{estimate} ({conf.low}, {conf.high}){stars}", hide_ci = TRUE, hide_se = TRUE)
  )
  expect_stars_parity(
    add_significance_stars(lt_reg, thresholds = c(0.1, 0.05)),
    gtsummary::add_significance_stars(gt_reg, thresholds = c(0.1, 0.05))
  )
  expect_stars_parity(
    l_summary(gtrial, by = trt, include = c(age, grade), missing = "no") |> add_p() |> add_significance_stars(),
    g_summary(gtrial, by = trt, include = c(age, grade), missing = "no") |> gtsummary::add_p() |> gtsummary::add_significance_stars()
  )
  # the qjecon theme is built on it
  m <- lm(age ~ grade + marker, gtrial)
  expect_stars_parity(
    with_ltsummary_theme(theme_ltsummary_journal("qjecon", set_theme = FALSE), tbl_regression(m)),
    gtsummary::with_gtsummary_theme(gtsummary::theme_gtsummary_journal("qjecon", set_theme = FALSE), gtsummary::tbl_regression(m))
  )
  expect_parity(
    with_ltsummary_theme(
      theme_ltsummary_journal("qjecon", set_theme = FALSE),
      tbl_uvregression(gtrial, y = age, include = c(marker, grade), method = lm)
    ),
    gtsummary::with_gtsummary_theme(
      gtsummary::theme_gtsummary_journal("qjecon", set_theme = FALSE),
      gtsummary::tbl_uvregression(gtrial, y = age, include = c(marker, grade), method = lm)
    )
  )
})

test_that("add_vif() matches gtsummary", {
  skip_if_not_installed("broom.helpers", "1.20.0")
  skip_if_not_installed("car")
  skip_if_not_installed("cardx")
  expect_vif_parity <- function(lt_tbl, gt_tbl) {
    expect_parity(lt_tbl, gt_tbl)
    lh <- lt_tbl$table_styling$header
    gh <- gt_tbl$table_styling$header
    expect_equal(lh[!lh$hide, c("column", "label")], gh[!gh$hide, c("column", "label")], ignore_attr = TRUE)
    num <- intersect(c("VIF", "GVIF", "df", "aGVIF"), names(lt_tbl$table_body))
    expect_equal(as.data.frame(lt_tbl$table_body[num]), as.data.frame(gt_tbl$table_body[num]), ignore_attr = TRUE, tolerance = 1e-8)
    gt_ab <- gt_tbl$table_styling$abbreviation
    gt_ab <- gt_ab[is.na(gt_ab$column) | gt_ab$column %in% gh$column[!gh$hide], ]
    expect_equal(sort(finalize_styling(lt_tbl)$abbreviation$abbreviation), sort(unique(gt_ab$abbreviation)))
  }
  m_gvif <- lm(age ~ grade + marker, gtrial)
  m_vif <- lm(age ~ marker + ttdeath, gtrial)
  expect_vif_parity(add_vif(tbl_regression(m_gvif)), gtsummary::add_vif(gtsummary::tbl_regression(m_gvif)))
  expect_vif_parity(
    add_vif(tbl_regression(m_gvif), c("aGVIF", "df")),
    gtsummary::add_vif(gtsummary::tbl_regression(m_gvif), c("aGVIF", "df"))
  )
  expect_vif_parity(add_vif(tbl_regression(m_vif)), gtsummary::add_vif(gtsummary::tbl_regression(m_vif)))
  expect_vif_parity(
    add_vif(tbl_regression(m_vif), estimate_fun = label_style_number(digits = 3)),
    gtsummary::add_vif(gtsummary::tbl_regression(m_vif), estimate_fun = gtsummary::label_style_number(digits = 3))
  )
  m_glm <- glm(response ~ age + grade, gtrial, family = binomial)
  expect_vif_parity(
    add_vif(tbl_regression(m_glm, exponentiate = TRUE)),
    gtsummary::add_vif(gtsummary::tbl_regression(m_glm, exponentiate = TRUE))
  )
  m_int <- lm(age ~ marker * grade, gtrial)
  expect_vif_parity(add_vif(tbl_regression(m_int)), gtsummary::add_vif(gtsummary::tbl_regression(m_int)))
  skip_if_not_installed("survival")
  m_cox <- survival::coxph(survival::Surv(ttdeath, death) ~ grade + marker, gtrial)
  expect_vif_parity(add_vif(tbl_regression(m_cox)), gtsummary::add_vif(gtsummary::tbl_regression(m_cox)))
})
