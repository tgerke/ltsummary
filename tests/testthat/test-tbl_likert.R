lv <- c("Low", "Mid", "High")
df_lik <- data.frame(
  q1 = factor(c("Low", "Low", "Mid", "High", NA, NA), levels = lv),
  q2 = factor(c("High", "High", "High", "Low", "Mid", "Low"), levels = lv)
)
attr(df_lik$q1, "label") <- "Question 1"

test_that("tbl_likert() counts within each variable's non-missing denominator", {
  x <- tbl_likert(df_lik)
  b <- x$table_body
  expect_equal(names(b), c("variable", "row_type", "var_label", "label", "stat_1", "stat_2", "stat_3"))
  expect_equal(b$label, c("Question 1", "q2"))
  # q1: 4 non-missing, 2 Low / 1 Mid / 1 High
  expect_equal(unlist(b[1, paste0("stat_", 1:3)], use.names = FALSE),
               c("2 (50%)", "1 (25%)", "1 (25%)"))
  # q2: 6 non-missing, 2 Low / 1 Mid / 3 High; 1/6 = 16.7% shows as 17%
  expect_equal(unlist(b[2, paste0("stat_", 1:3)], use.names = FALSE),
               c("2 (33%)", "1 (17%)", "3 (50%)"))
  h <- x$table_styling$header
  expect_equal(h$label[match(paste0("stat_", 1:3), h$column)], c("**Low**", "**Mid**", "**High**"))
  expect_equal(h$modify_stat_level[match(paste0("stat_", 1:3), h$column)], lv)
  expect_equal(nrow(x$table_styling$footnote_header), 0L)
  expect_equal(names(x$call_list), "tbl_likert")
  expect_snapshot(snap_body(x))
  expect_snapshot(snap_lt(x))
})

test_that("statistic, digits and sort options work", {
  x <- tbl_likert(df_lik, statistic = ~"{n}/{N} ({p}%)", digits = ~c(0, 0, 1))
  expect_equal(x$table_body$stat_1, c("2/4 (50.0%)", "2/6 (33.3%)"))
  d <- tbl_likert(df_lik, sort = "descending")
  expect_equal(d$table_body$stat_1, c("1 (25%)", "3 (50%)"))
  h <- d$table_styling$header
  expect_equal(h$label[match(c("stat_1", "stat_3"), h$column)], c("**High**", "**Low**"))
  # inputs keep the pre-reversal levels
  expect_equal(levels(d$inputs$data$q1), lv)
  # unused levels render zero cells
  df4 <- data.frame(q = factor(c("Low", "High"), levels = c(lv, "Extreme")))
  expect_equal(unlist(tbl_likert(df4)$table_body[1, paste0("stat_", 1:4)], use.names = FALSE),
               c("1 (50%)", "0 (0%)", "1 (50%)", "0 (0%)"))
})

test_that("add_n() works on a likert table with the tbl_summary interface", {
  x <- add_n(tbl_likert(df_lik))
  b <- x$table_body
  expect_equal(names(b), c("variable", "row_type", "var_label", "label", "n", "stat_1", "stat_2", "stat_3"))
  expect_equal(b$n, c("4", "6"))
  y <- add_n(tbl_likert(df_lik), statistic = "{N_nonmiss} / {N_obs}", last = TRUE, footnote = TRUE)
  expect_equal(y$table_body$n, c("4 / 6", "6 / 6"))
  expect_equal(names(y$table_body)[ncol(y$table_body)], "n")
  fh <- y$table_styling$footnote_header
  expect_true(any(fh$column == "n" & fh$footnote == "N Non-missing / No. obs."))
})

test_that("inline_text() quotes likert cells through the fallback", {
  x <- tbl_likert(df_lik)
  expect_equal(inline_text(x, variable = q2, column = "stat_3"), "3 (50%)")
})

test_that("tbl_likert() validates its input", {
  expect_snapshot(tbl_likert(data.frame(a = 1:3)), error = TRUE)
  df_mix <- data.frame(q1 = factor("a"), q2 = factor("a", levels = c("a", "b")))
  expect_snapshot(tbl_likert(df_mix), error = TRUE)
  expect_snapshot(tbl_likert(df_lik, sort = "up"), error = TRUE)
  expect_snapshot(tbl_likert(df_lik, statistic = ~"mean"), error = TRUE)
  expect_snapshot(tbl_likert(df_lik, statistic = ~"{mean}"), error = TRUE)
  expect_snapshot(tbl_likert(df_lik, statistic = ~c("{n}", "{p}")), error = TRUE)
})

test_that("tbl_likert() needs at least one variable", {
  expect_error(tbl_likert(df_lik, include = starts_with("zz")), "at least one variable")
})
