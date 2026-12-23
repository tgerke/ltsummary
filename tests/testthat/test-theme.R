# Every test that activates a theme scopes it: either with_ltsummary_theme()
# or local_theme(), which resets when the test finishes.
local_theme <- function(x, env = parent.frame()) {
  suppressMessages(set_ltsummary_theme(x))
  withr::defer(reset_ltsummary_theme(), envir = env)
}

test_that("set, get, and reset round-trip the theme", {
  expect_length(get_ltsummary_theme(), 0L)
  local_theme(list("pkgwide-str:ci.sep" = " to "))
  expect_identical(get_ltsummary_theme(), list("pkgwide-str:ci.sep" = " to "))

  # setting again is additive; shared elements are overridden
  suppressMessages(set_ltsummary_theme(list(
    "pkgwide-str:ci.sep" = " a ", "style_number-arg:big.mark" = " "
  )))
  theme <- get_ltsummary_theme()
  expect_equal(theme[["pkgwide-str:ci.sep"]], " a ")
  expect_equal(theme[["style_number-arg:big.mark"]], " ")

  reset_ltsummary_theme()
  expect_length(get_ltsummary_theme(), 0L)

  # NULL and empty lists are no-ops
  expect_no_condition(set_ltsummary_theme(NULL))
  expect_no_condition(set_ltsummary_theme(list()))
})

test_that("set_ltsummary_theme() validates its input", {
  expect_snapshot(set_ltsummary_theme(list("bad_name" = 1)), error = TRUE)
  expect_snapshot(set_ltsummary_theme(list(1, 2)), error = TRUE)
  expect_snapshot(set_ltsummary_theme("Compact"), error = TRUE)
  expect_message(
    set_ltsummary_theme(list("pkgwide-str:theme_name" = "Compact")),
    'Setting theme "Compact"'
  )
  reset_ltsummary_theme()
})

test_that("an element gtsummary has deprecated is rejected by name", {
  # gtsummary 2.7.0 replaces it with pkgwide-fn:pvalue_fun
  expect_error(set_ltsummary_theme(list("add_q-arg:pvalue_fun" = style_pvalue)), "\"add_q-arg:pvalue_fun\"")
  expect_length(get_ltsummary_theme(), 0L)
})

test_that("check_ltsummary_theme() reports without setting", {
  expect_message(check_ltsummary_theme(theme_ltsummary_eda(set_theme = FALSE)), "Looks good!")
  expect_warning(check_ltsummary_theme(list("bad_name" = 1)), "not accepted theme elements")
  expect_warning(check_ltsummary_theme("x"), "must be a named list")
  expect_length(get_ltsummary_theme(), 0L)
})

test_that("with_ltsummary_theme() scopes and restores, also on error", {
  local_theme(list("pkgwide-str:ci.sep" = " to "))
  res <- with_ltsummary_theme(
    list("pkgwide-str:ci.sep" = " vs "),
    get_ltsummary_theme()[["pkgwide-str:ci.sep"]]
  )
  expect_equal(res, " vs ")
  expect_equal(get_ltsummary_theme()[["pkgwide-str:ci.sep"]], " to ")

  expect_error(with_ltsummary_theme(list("pkgwide-str:ci.sep" = " vs "), stop("boom")), "boom")
  expect_equal(get_ltsummary_theme()[["pkgwide-str:ci.sep"]], " to ")
})

test_that("without_ltsummary_theme() evaluates with the package defaults, then restores", {
  plain <- tbl_summary(df_small, include = num, type = num ~ "continuous")$table_body$stat_0[1]
  local_theme(theme_ltsummary_mean_sd(set_theme = FALSE))
  n_active <- length(get_ltsummary_theme())
  expect_gt(n_active, 0L)
  themed <- tbl_summary(df_small, include = num, type = num ~ "continuous")$table_body$stat_0[1]
  expect_false(identical(themed, plain))
  res <- without_ltsummary_theme(list(
    n = length(get_ltsummary_theme()),
    cell = tbl_summary(df_small, include = num, type = num ~ "continuous")$table_body$stat_0[1]
  ))
  expect_equal(res$n, 0L)
  expect_equal(res$cell, plain)
  expect_length(get_ltsummary_theme(), n_active)
  expect_error(without_ltsummary_theme(stop("boom")), "boom")
  expect_length(get_ltsummary_theme(), n_active)
  e <- new.env()
  e$k <- 2
  expect_equal(without_ltsummary_theme(k + 1, env = e), 3)
})

test_that("constructors return their elements without setting when asked", {
  expect_snapshot(names(theme_ltsummary_mean_sd(set_theme = FALSE)))
  expect_snapshot(names(theme_ltsummary_continuous2(set_theme = FALSE)))
  expect_snapshot(names(theme_ltsummary_eda(set_theme = FALSE)))
  expect_snapshot(names(theme_ltsummary_compact(set_theme = FALSE)))
  expect_snapshot(names(theme_ltsummary_journal("jama", set_theme = FALSE)))
  expect_snapshot(names(theme_ltsummary_journal("nejm", set_theme = FALSE)))
  expect_snapshot(names(theme_ltsummary_journal("lancet", set_theme = FALSE)))
  expect_snapshot(names(theme_ltsummary_journal("qjecon", set_theme = FALSE)))
  expect_snapshot(names(theme_ltsummary_language("fr", set_theme = FALSE)))
  expect_snapshot(names(theme_ltsummary_language("de", decimal.mark = ",", set_theme = FALSE)))
  expect_length(get_ltsummary_theme(), 0L)
})

test_that("theme_ltsummary_mean_sd() changes statistics and default tests", {
  local_theme(theme_ltsummary_mean_sd(set_theme = FALSE))
  x <- tbl_summary(df_small, include = num, type = num ~ "continuous", missing = "no")
  # num: 1, 2, 3, 10, 20 -> mean 7.2, sd sqrt(63.7) = 8.0 (spread gives 1 decimal)
  expect_equal(x$table_body$stat_0, "7.2 (8.0)")
  two <- suppressWarnings(add_p(tbl_summary(df_small, by = grp, include = num,
                                            type = num ~ "continuous", missing = "no")))
  expect_equal(two$table_body$test_name[1], "t.test")
  three <- add_p(tbl_summary(trial, by = grade, include = age, missing = "no"))
  expect_equal(three$table_body$test_name[1], "oneway.test")
})

test_that("an explicit argument beats the theme, and the theme fills partial lists", {
  local_theme(theme_ltsummary_mean_sd(set_theme = FALSE))
  x <- tbl_summary(df_small, include = num, type = num ~ "continuous",
                   statistic = ~"{median}", missing = "no")
  expect_equal(x$table_body$stat_0, "3.0")

  # the theme fills the variable a partial user list leaves out
  y <- tbl_summary(trial, include = c(age, marker),
                   statistic = list(age = "{median}"), missing = "no")
  expect_false(grepl("\\(", y$table_body$stat_0[y$table_body$variable == "age"]))
  # marker gets the theme's "{mean} ({sd})", two guessed decimals
  expect_match(y$table_body$stat_0[y$table_body$variable == "marker"], "^\\d+\\.\\d{2} \\(\\d+\\.\\d{2}\\)$")
})

test_that("theme_ltsummary_continuous2() and _eda() change the default type", {
  local_theme(theme_ltsummary_continuous2(set_theme = FALSE))
  x <- tbl_summary(trial, include = age, missing = "no")
  expect_equal(x$table_body$var_type[1], "continuous2")
  expect_equal(x$table_body$label, c("Age", "Median (Q1, Q3)"))
  reset_ltsummary_theme()

  local_theme(theme_ltsummary_eda(set_theme = FALSE))
  y <- tbl_summary(trial, include = c(age, grade), missing = "no")
  expect_equal(
    y$table_body$label[y$table_body$variable == "age"],
    c("Age", "Median (Q1, Q3)", "Mean (SD)", "Min, Max")
  )
  # label_style_percent(digits = 1) from the theme
  expect_match(y$table_body$stat_0[y$table_body$label == "I"], "\\(\\d+\\.\\d%\\)")
})

test_that("theme_ltsummary_journal('jama') restyles summary and difference tables", {
  local_theme(theme_ltsummary_journal("jama", set_theme = FALSE))
  x <- tbl_summary(trial, by = trt, include = c(age, grade), missing = "no")
  expect_match(x$table_body$stat_1[1], "\\(\\d+ – \\d+\\)")
  # the addnl hook ran add_stat_label(location = "row") and shortened the label
  expect_true("stat_label" %in% names(x$table_body))
  expect_equal(x$table_body$stat_label[1], "Median (IQR)")
  # categorical percents lose the % sign
  expect_match(x$table_body$stat_1[x$table_body$label == "I"], "\\(\\d+\\)$")

  skip_if_not_installed("broom", "1.0.8")
  d <- suppressWarnings(add_difference(tbl_summary(trial, by = trt, include = age, missing = "no")))
  df <- as.data.frame(d, col_labels = FALSE)
  est <- df$estimate[!is.na(df$estimate) & df$estimate != ""]
  expect_match(est[1], "\\(.* to .*\\)")
  h <- d$table_styling$header
  expect_match(h$label[h$column == "estimate"], "\\*\\*\\(\\*\\*.*\\*\\*\\)\\*\\*")
})

test_that("theme_ltsummary_journal('jama') merges the regression estimate with its interval", {
  skip_if_not_installed("broom", "1.0.8")
  local_theme(theme_ltsummary_journal("jama", set_theme = FALSE))
  x <- tbl_regression(lm(age ~ marker + grade, trial))
  df <- as.data.frame(x, col_labels = FALSE)
  est <- df$estimate[!is.na(df$estimate) & df$estimate != ""]
  expect_match(est[1], "\\(.* to .*\\)")
  h <- x$table_styling$header
  expect_match(h$label[h$column == "estimate"], "95% CI\\)\\*\\*$")
})

test_that("theme_ltsummary_journal('lancet') formats marks and p-values", {
  local_theme(theme_ltsummary_journal("lancet", set_theme = FALSE))
  x <- tbl_summary(trial, include = marker, missing = "no")
  expect_match(x$table_body$stat_0[1], "·")
  fh <- x$table_styling$footnote_header
  expect_equal(fh$footnote[1], "Median (IQR)")

  p_fun <- get_ltsummary_theme()[["pkgwide-fn:pvalue_fun"]]
  expect_equal(p_fun(0.995), ">0·99")
  expect_equal(p_fun(0.45), "0·45")
  expect_equal(p_fun(0.034), "0·034")
  expect_equal(p_fun(0.00005), "<0·0001")
  prepend <- get_ltsummary_theme()[["pkgwide-fn:prependpvalue_fun"]]
  expect_equal(prepend(0.45), "p=0·45")
  expect_equal(prepend(0.00005), "p<0·0001")
  reset_ltsummary_theme()
  # outside the theme, the same functions use the default decimal mark
  expect_equal(lancet_pvalue_fun(FALSE)(0.45), "0.45")
})

test_that("theme_ltsummary_journal('nejm') shortens the footnote", {
  local_theme(theme_ltsummary_journal("nejm", set_theme = FALSE))
  x <- tbl_summary(trial, include = age, missing = "no")
  fh <- x$table_styling$footnote_header
  expect_equal(fh$footnote[1], "Median (IQR)")
})

test_that("theme_ltsummary_journal('qjecon') drops the regression interval", {
  skip_if_not_installed("broom", "1.0.8")
  local_theme(theme_ltsummary_journal("qjecon", set_theme = FALSE))
  x <- tbl_regression(lm(age ~ marker, trial))
  expect_false("conf.low" %in% cols_to_show(x))
  y <- tbl_summary(trial, include = grade, missing = "no")
  expect_match(y$table_body$stat_0[y$table_body$label == "I"], "\\(\\d+\\.\\d%\\)")
})

test_that("theme_ltsummary_language() translates the default strings", {
  local_theme(theme_ltsummary_language("fr", set_theme = FALSE))
  x <- add_p(tbl_summary(trial, by = trt, include = c(age, grade)))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "label"], "**Caractéristique**")
  expect_equal(h$label[h$column == "p.value"], "**Valeur p**")
  expect_equal(x$table_body$label[x$table_body$row_type == "missing"], "Manquant")
  fh <- x$table_styling$footnote_header
  expect_equal(fh$footnote[fh$column == "stat_1"][1], "Médiane (Q1, Q3); n (%)")
  expect_equal(
    fh$footnote[fh$column == "p.value"],
    "test de Wilcoxon-Mann-Whitney; test du khi-deux d'indépendance"
  )
  reset_ltsummary_theme()

  # a comma decimal mark brings en-dash separators
  local_theme(theme_ltsummary_language("de", decimal.mark = ",", set_theme = FALSE))
  y <- tbl_summary(trial, include = marker, missing = "no")
  expect_match(y$table_body$stat_0[1], ",\\d+ – ")
})

test_that("theme_ltsummary_language(\"ba\") carries the Bosnian table added in gtsummary 2.6", {
  local_theme(theme_ltsummary_language("ba", set_theme = FALSE))
  x <- add_overall(add_p(tbl_summary(trial, by = trt, include = c(age, grade))))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "label"], "**Karakteristika**")
  expect_match(h$label[h$column == "stat_0"], "^\\*\\*Ukupno\\*\\*")
  expect_equal(h$label[h$column == "p.value"], "**p-vrijednost**")
  expect_equal(x$table_body$label[x$table_body$row_type == "missing"], "Nepoznato")
  fh <- x$table_styling$footnote_header
  expect_equal(fh$footnote[fh$column == "stat_1"][1], "Medijana (Q1, Q3); n (%)")
  expect_equal(
    fh$footnote[fh$column == "p.value"],
    "Mann-Whitney-Wilcoxon test; Pearsonov hi-kvadrat test"
  )
})

test_that("theme_ltsummary_compact() styles the rendered table", {
  local_theme(theme_ltsummary_compact(set_theme = FALSE))
  spec <- format(as_lt(tbl_summary(df_small, include = cat)), assets = FALSE)
  expect_match(spec, "font-size: 13px", fixed = TRUE)
  expect_match(spec, "padding-top: 1px", fixed = TRUE)
  reset_ltsummary_theme()

  local_theme(theme_ltsummary_compact(set_theme = FALSE, font_size = 11))
  spec <- format(as_lt(tbl_summary(df_small, include = cat)), assets = FALSE)
  expect_match(spec, "font-size: 11px", fixed = TRUE)
})

test_that("pkgwide elements reach the small consumers", {
  # print engine
  local_theme(list("pkgwide-str:print_engine" = "data.frame"))
  expect_output(print(tbl_summary(df_small, include = cat)), "**N = 6**", fixed = TRUE)
  reset_ltsummary_theme()

  # header template without by
  local_theme(list("tbl_summary-str:header-noby" = "N is {style_number(N)}"))
  x <- tbl_summary(df_small, include = cat)
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "stat_0"], "N is 6")
  reset_ltsummary_theme()

  # overall column label
  local_theme(list("add_overall.tbl_summary-arg:col_label" = "**Tous**"))
  y <- add_overall(tbl_summary(df_small, by = grp, include = cat))
  h <- y$table_styling$header
  expect_equal(h$label[h$column == "stat_0"], "**Tous**")
  reset_ltsummary_theme()

  # group header of stacked tables
  local_theme(list("tbl_stack-str:group_header" = "**Panel**"))
  s <- tbl_stack(
    list(tbl_summary(df_small, include = cat), tbl_summary(df_small, include = flag)),
    group_header = c("A", "B"), quiet = TRUE
  )
  h <- s$table_styling$header
  expect_equal(h$label[h$column == "groupname_col"], "**Panel**")
  reset_ltsummary_theme()

  # pre-conversion hook
  local_theme(list("pkgwide-fun:pre_conversion" = function(x) modify_header(x, label = "**X**")))
  z <- as.data.frame(tbl_summary(df_small, include = cat))
  expect_equal(names(z)[1], "**X**")
})

test_that("a theme outranks the options, and the options still work alone", {
  withr::local_options(ltsummary.decimal.mark = ";")
  expect_equal(style_number(1.5, digits = 1), "1;5")
  local_theme(list("style_number-arg:decimal.mark" = "!"))
  expect_equal(style_number(1.5, digits = 1), "1!5")
})

test_that("tbl_survfit reads the themed statistic and ci.sep", {
  skip_if_not_installed("survival")
  local_theme(list("pkgwide-str:ci.sep" = " to "))
  x <- tbl_survfit(survival::survfit(survival::Surv(ttdeath, death) ~ trt, trial), times = 12)
  cells <- x$table_body$stat_1[!is.na(x$table_body$stat_1)]
  expect_match(cells[1], "% to ")
})

test_that("tbl_regression reads the themed conf.level and ref_row_text", {
  skip_if_not_installed("broom", "1.0.8")
  local_theme(list(
    "tbl_regression-arg:conf.level" = 0.9,
    "tbl_regression-str:ref_row_text" = "ref"
  ))
  x <- tbl_regression(lm(age ~ grade, trial))
  h <- x$table_styling$header
  expect_match(h$label[h$column == "conf.low"], "90%")
  df <- as.data.frame(x, fmt_missing = TRUE, col_labels = FALSE)
  expect_equal(df$estimate[df$label == "I"], "ref")
  # explicit argument wins
  y <- tbl_regression(lm(age ~ grade, trial), conf.level = 0.95)
  expect_match(y$table_styling$header$label[y$table_styling$header$column == "conf.low"], "95%")
})

test_that("translate_string() looks up the active language", {
  expect_equal(translate_string("Characteristic"), "Characteristic")
  local_theme(list("pkgwide-str:language" = "es"))
  expect_equal(translate_string("Characteristic"), "Característica")
  expect_equal(translate_string("not a key"), "not a key")
  expect_equal(
    translate_string(c("Median", "not a key")),
    c("Mediana", "not a key")
  )
  expect_equal(translate_string(character()), character())
})

test_that("the theme constructors set the theme themselves by default", {
  withr::defer(suppressMessages(reset_ltsummary_theme()))
  constructors <- list(
    theme_ltsummary_mean_sd, theme_ltsummary_continuous2, theme_ltsummary_eda,
    theme_ltsummary_compact, theme_ltsummary_journal
  )
  for (constructor in constructors) {
    suppressMessages(reset_ltsummary_theme())
    lst <- suppressMessages(constructor())
    expect_setequal(names(get_ltsummary_theme()), names(lst))
  }
})
