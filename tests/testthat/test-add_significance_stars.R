fit <- lm(marker ~ age + grade, trial)
tbl <- tbl_regression(fit)
shown <- function(x) names(as.data.frame(x, col_labels = FALSE))
stars_by_hand <- function(p, thresholds = c(0.05, 0.01, 0.001)) {
  vapply(p, function(v) if (is.na(v)) "" else strrep("*", sum(v < thresholds)), character(1))
}
# the rows are age, the grade label, the reference level I, II and III
with_p <- function(x, p) modify_table_body(x, function(b) { b$p.value <- p; b })

test_that("add_significance_stars() stars the estimates and hides the p-values", {
  x <- add_significance_stars(tbl)
  expect_equal(x$table_body$stars, stars_by_hand(x$table_body$p.value))
  y <- add_significance_stars(with_p(tbl, c(0.2, NA, NA, 0.03, 0.004)))
  expect_equal(y$table_body$stars, c("", "", "", "*", "**"))
  # a p-value on a threshold is not below it
  z <- add_significance_stars(with_p(tbl, c(0.05, NA, NA, 0.0005, 0.01)))
  expect_equal(z$table_body$stars, c("", "", "", "***", "*"))
  df <- as.data.frame(y, col_labels = FALSE)
  ref <- as.data.frame(tbl, col_labels = FALSE)
  i <- !is.na(y$table_body$p.value)
  expected <- ref$estimate
  expected[i] <- paste0(ref$estimate[i], y$table_body$stars[i])
  expect_equal(df$estimate, expected)
  expect_equal(shown(y), c("label", "estimate", "std.error"))
  h <- y$table_styling$header
  expect_true(h$hide[h$column == "stars"])
  fh <- y$table_styling$footnote_header
  expect_equal(fh$footnote[fh$column == "estimate"], "*p<0.05; **p<0.01; ***p<0.001")
  expect_equal(fh$text_interpret[fh$column == "estimate"], "none")
  cm <- finalize_styling(y)$cols_merge
  expect_equal(cm$pattern[cm$column == "estimate"], "{estimate}{stars}")
  expect_equal(names(y$call_list), c("tbl_regression", "add_significance_stars"))
  expect_snapshot(snap_body(y))
})

test_that("the hide flags, thresholds and pattern are honoured", {
  x <- add_significance_stars(tbl, hide_ci = FALSE, hide_p = FALSE, hide_se = TRUE)
  expect_equal(shown(x), c("label", "estimate", "conf.low", "p.value"))
  y <- add_significance_stars(with_p(tbl, c(0.2, NA, NA, 0.08, 0.004)), thresholds = c(0.1, 0.05))
  expect_equal(y$table_body$stars, c("", "", "", "*", "**"))
  fh <- y$table_styling$footnote_header
  expect_equal(fh$footnote[fh$column == "estimate"], "*p<0.1; **p<0.05")
  # unsorted, repeated thresholds are the same thresholds
  z <- add_significance_stars(with_p(tbl, c(0.2, NA, NA, 0.08, 0.004)), thresholds = c(0.05, 0.1, 0.05))
  expect_equal(z$table_body$stars, y$table_body$stars)
  w <- add_significance_stars(tbl, pattern = "{estimate} ({conf.low}, {conf.high}){stars}", hide_se = TRUE)
  expect_equal(shown(w), c("label", "estimate"))
  df <- as.data.frame(w, col_labels = FALSE)
  ref <- as.data.frame(tbl, col_labels = FALSE)
  i <- !is.na(w$table_body$p.value)
  expect_equal(df$estimate[i], paste0(ref$estimate[i], " (", ref$conf.low[i], ")", w$table_body$stars[i]))
  # a summary table stars its p-values and keeps them
  s <- trial |> tbl_summary(by = trt, include = c(age, grade), missing = "no") |> add_p()
  s2 <- add_significance_stars(s)
  expect_equal(shown(s2), c("label", "stat_1", "stat_2", "p.value"))
  p_cells <- as.data.frame(s, col_labels = FALSE)$p.value
  i <- !is.na(s2$table_body$p.value)
  expect_equal(as.data.frame(s2, col_labels = FALSE)$p.value[i], paste0(p_cells[i], s2$table_body$stars[i]))
  fh <- finalize_styling(s2)$footnote_header
  expect_equal(fh$footnote[fh$column == "p.value"][2], "*p<0.05; **p<0.01; ***p<0.001")
})

test_that("add_significance_stars() errors and messages are clean", {
  expect_snapshot(add_significance_stars(tbl_summary(trial, include = age)), error = TRUE)
  expect_snapshot(add_significance_stars(tbl, pattern = "no glue"), error = TRUE)
  expect_snapshot(add_significance_stars(tbl, thresholds = c(0.05, 2)), error = TRUE)
  expect_snapshot(add_significance_stars(tbl, hide_ci = NA), error = TRUE)
  expect_snapshot(x <- add_significance_stars(tbl, pattern = "{estimate}"))
  expect_equal(as.data.frame(x, col_labels = FALSE)$estimate, as.data.frame(tbl, col_labels = FALSE)$estimate)
})

test_that("theme_ltsummary_journal(\"qjecon\") puts the SE under the starred estimate", {
  q <- with_ltsummary_theme(theme_ltsummary_journal("qjecon", set_theme = FALSE), tbl_regression(fit))
  expect_equal(shown(q), c("label", "estimate"))
  h <- q$table_styling$header
  expect_equal(h$label[h$column == "estimate"], "**Beta**  \n**(SE)**")
  df <- as.data.frame(q, col_labels = FALSE)
  ref <- as.data.frame(modify_column_unhide(tbl, std.error), col_labels = FALSE)
  i <- !is.na(q$table_body$p.value)
  expect_equal(df$estimate[i], paste0(ref$estimate[i], q$table_body$stars[i], "  \n(", ref$std.error[i], ")"))
  fh <- q$table_styling$footnote_header
  expect_equal(fh$footnote[fh$column == "estimate"], "*p<0.05; **p<0.01; ***p<0.001")
  # a univariable table under the theme stacks the starred models
  u <- with_ltsummary_theme(
    theme_ltsummary_journal("qjecon", set_theme = FALSE),
    tbl_uvregression(trial, y = marker, include = c(age, grade), method = lm)
  )
  expect_true(all(c("label", "estimate") %in% shown(u)))
  hu <- u$table_styling$header
  expect_equal(hu$label[hu$column == "estimate"], "**Beta**  \n**(SE)**")
})

test_that("add_significance_stars() names a column the pattern lacks", {
  expect_error(add_significance_stars(tbl, pattern = "{estimate}{stars} {nope}"), "nope")
})
