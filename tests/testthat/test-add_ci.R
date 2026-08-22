# df_small: grp a has num 1, 2, 3 and cat x, y, x; grp b has num 10, 20, NA
# and cat y, y, x. flag is TRUE, FALSE, TRUE in a and TRUE, NA, FALSE in b.
tbl <- tbl_summary(df_small, by = grp, include = c(num, cat, flag), type = num ~ "continuous",
                   statistic = num ~ "{mean} ({sd})", missing = "no")

# prop.test() warns about the chi-squared approximation on six observations
add_ci_q <- function(...) suppressMessages(add_ci(...))

test_that("add_ci() adds an interval column after each statistic column", {
  x <- add_ci_q(tbl)
  b <- x$table_body
  expect_equal(names(b), c("variable", "var_type", "var_label", "row_type", "label", "stat_1", "ci_stat_1", "stat_2", "ci_stat_2"))
  # t interval of the mean of 1, 2, 3: 2 +/- t(0.975, 2) * 1 / sqrt(3)
  expect_equal(b$ci_stat_1[1], paste0(style_sigfig(2 - qt(0.975, 2) / sqrt(3)), ", ", style_sigfig(2 + qt(0.975, 2) / sqrt(3))))
  tt_b <- t.test(c(10, 20))$conf.int
  expect_equal(b$ci_stat_2[1], paste0(style_sigfig(tt_b[1]), ", ", style_sigfig(tt_b[2])))
  # Wilson interval with continuity correction for 2 of 3
  w <- suppressWarnings(prop.test(2, 3, correct = TRUE))$conf.int
  expect_equal(b$ci_stat_1[b$label == "x"], paste0(style_sigfig(w[1], scale = 100), "%, ", style_sigfig(w[2], scale = 100), "%"))
  expect_true(is.na(b$ci_stat_1[b$row_type == "label" & b$variable == "cat"]))
  # the dichotomous level TRUE: 2 of 3 in a, 1 of 2 in b
  w_b <- suppressWarnings(prop.test(1, 2, correct = TRUE))$conf.int
  expect_equal(b$ci_stat_2[b$variable == "flag"], paste0(style_sigfig(w_b[1], scale = 100), "%, ", style_sigfig(w_b[2], scale = 100), "%"))
  h <- x$table_styling$header
  expect_equal(h$label[h$column %in% c("ci_stat_1", "ci_stat_2")], c("**95% CI**", "**95% CI**"))
  expect_equal(cols_to_show(x), c("label", "stat_1", "ci_stat_1", "stat_2", "ci_stat_2"))
  styling <- finalize_styling(x)
  expect_equal(styling$abbreviation$abbreviation, "CI = Confidence Interval")
  expect_true(is.na(styling$abbreviation$column))
  stats <- x$stats$add_ci
  expect_equal(unique(stats$column), c("ci_stat_1", "ci_stat_2"))
  expect_equal(unlist(stats$stat[stats$variable == "num" & stats$column == "ci_stat_1"]), c(2, 2 - qt(0.975, 2) / sqrt(3), 2 + qt(0.975, 2) / sqrt(3)))
  expect_equal(names(x$call_list), c("tbl_summary", "add_ci"))
  expect_snapshot(snap_body(x))
})

test_that("the overall column, continuous2 rows and dichotomous values get intervals", {
  x <- tbl |> add_overall() |> add_ci_q()
  expect_equal(names(x$table_body)[6:11], c("stat_0", "ci_stat_0", "stat_1", "ci_stat_1", "stat_2", "ci_stat_2"))
  all_num <- c(1, 2, 3, 10, 20)
  tt <- t.test(all_num)$conf.int
  expect_equal(x$table_body$ci_stat_0[1], paste0(style_sigfig(tt[1]), ", ", style_sigfig(tt[2])))
  y <- tbl_summary(df_small, include = c(num, cat), type = num ~ "continuous2", statistic = num ~ c("{mean} ({sd})", "{median}"),
                   value = cat ~ "y", missing = "no") |> add_ci_q()
  expect_equal(y$table_body$row_type, c("label", "level", "level", "label"))
  expect_equal(y$table_body$ci_stat_0[1], paste0(style_sigfig(tt[1]), ", ", style_sigfig(tt[2])))
  expect_true(all(is.na(y$table_body$ci_stat_0[2:3])))
  w <- suppressWarnings(prop.test(3, 6, correct = TRUE))$conf.int
  expect_equal(y$table_body$ci_stat_0[4], paste0(style_sigfig(w[1], scale = 100), "%, ", style_sigfig(w[2], scale = 100), "%"))
})

test_that("the proportion intervals follow the method and the table's denominator", {
  ci <- function(method, ...) proportion_ci(c(rep(TRUE, 7), rep(FALSE, 13)), method, 0.95)
  expect_equal(unlist(ci("wilson")[c("conf.low", "conf.high")]), as.numeric(prop.test(7, 20)$conf.int), ignore_attr = TRUE)
  expect_equal(unlist(ci("wilson.no.correct")[c("conf.low", "conf.high")]), as.numeric(prop.test(7, 20, correct = FALSE)$conf.int), ignore_attr = TRUE)
  expect_equal(unlist(ci("exact")[c("conf.low", "conf.high")]), as.numeric(binom.test(7, 20)$conf.int), ignore_attr = TRUE)
  z <- qnorm(0.975)
  p <- 0.35
  expect_equal(ci("wald.no.correct")$conf.low, p - z * sqrt(p * (1 - p) / 20))
  expect_equal(ci("wald")$conf.high, p + z * sqrt(p * (1 - p) / 20) + 1 / 40)
  expect_equal(ci("asymptotic")$conf.low, ci("wald.no.correct")$conf.low)
  n_tilde <- 20 + z^2
  p_tilde <- (7 + z^2 / 2) / n_tilde
  expect_equal(ci("agresti.coull")$conf.low, p_tilde - z * sqrt(p_tilde * (1 - p_tilde) / n_tilde))
  expect_equal(ci("jeffreys")$conf.high, qbeta(0.975, 7.5, 13.5))
  expect_equal(proportion_ci(rep(FALSE, 5), "jeffreys", 0.95)$conf.low, 0)
  expect_equal(proportion_ci(rep(TRUE, 5), "jeffreys", 0.95)$conf.high, 1)
  expect_equal(proportion_ci(rep(TRUE, 5), "wald", 0.95)$conf.high, 1)

  # row percentages: the proportion of the group among the level's observations
  row <- tbl_summary(df_small, by = grp, include = cat, percent = "row") |> add_ci_q()
  w_x <- suppressWarnings(prop.test(2, 3, correct = TRUE))$conf.int
  expect_equal(row$table_body$ci_stat_1[2], paste0(style_sigfig(w_x[1], scale = 100), "%, ", style_sigfig(w_x[2], scale = 100), "%"))
  # cell percentages: the cell among every observation
  cell <- tbl_summary(df_small, by = grp, include = cat, percent = "cell") |> add_ci_q()
  w_cell <- suppressWarnings(prop.test(2, 6, correct = TRUE))$conf.int
  expect_equal(cell$table_body$ci_stat_1[2], paste0(style_sigfig(w_cell[1], scale = 100), "%, ", style_sigfig(w_cell[2], scale = 100), "%"))
  # without a by variable every row percentage is 100%
  row0 <- tbl_summary(df_small, include = cat, percent = "row") |> add_ci_q()
  w_all <- suppressWarnings(prop.test(3, 3, correct = TRUE))$conf.int
  expect_equal(row0$table_body$ci_stat_0[2], paste0(style_sigfig(w_all[1], scale = 100), "%, ", style_sigfig(w_all[2], scale = 100), "%"))
})

test_that("method, statistic, style_fun, conf.level and include are honoured", {
  x <- suppressMessages(add_ci(
    tbl,
    method = list(num ~ "wilcox.test", cat ~ "exact", flag ~ "jeffreys"),
    statistic = num ~ "{conf.low} to {conf.high}",
    style_fun = list(num ~ label_style_number(digits = 1), all_categorical() ~ label_style_number(digits = 1, scale = 100)),
    conf.level = 0.9
  ))
  b <- x$table_body
  wt <- suppressWarnings(wilcox.test(c(1, 2, 3), conf.int = TRUE, conf.level = 0.9))$conf.int
  expect_equal(b$ci_stat_1[1], paste0(style_number(wt[1], digits = 1), " to ", style_number(wt[2], digits = 1)))
  bt <- binom.test(2, 3, conf.level = 0.9)$conf.int
  expect_equal(b$ci_stat_1[b$label == "x"], paste0(style_number(bt[1] * 100, digits = 1), "%, ", style_number(bt[2] * 100, digits = 1), "%"))
  jf <- c(qbeta(0.05, 2.5, 1.5), qbeta(0.95, 2.5, 1.5))
  expect_equal(b$ci_stat_1[b$variable == "flag"], paste0(style_number(jf[1] * 100, digits = 1), "%, ", style_number(jf[2] * 100, digits = 1), "%"))
  expect_equal(x$table_styling$header$label[x$table_styling$header$column == "ci_stat_1"], "**90% CI**")
  y <- add_ci_q(tbl, include = cat)
  expect_true(is.na(y$table_body$ci_stat_1[1]))
  expect_false(is.na(y$table_body$ci_stat_1[3]))
  # a t interval is reported for a table without a mean, with a message
  expect_message(tbl_summary(df_small, by = grp, include = num, type = num ~ "continuous") |> add_ci(), "does not contain a mean")
})

test_that("pattern merges the interval into the statistic column", {
  x <- add_ci_q(tbl, pattern = "{stat} ({ci})")
  expect_equal(cols_to_show(x), c("label", "stat_1", "stat_2"))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "stat_1"], "**a**  \nN = 3 (**95% CI**)")
  styling <- finalize_styling(x)
  expect_equal(styling$cols_merge$pattern, c("{stat_1} ({ci_stat_1})", "{stat_2} ({ci_stat_2})"))
  expect_equal(styling$cols_merge$row_numbers[[1]], c(1L, 3L, 4L, 5L))
  df <- as.data.frame(x, col_labels = FALSE)
  expect_equal(df$stat_1[3], paste0("2 (67%) (", x$table_body$ci_stat_1[3], ")"))
  expect_equal(df$stat_1[2], NA_character_)
  expect_equal(styling$abbreviation$abbreviation, "CI = Confidence Interval")
  expect_error(add_ci(tbl, pattern = "{stat} ({ci}) {other}"), "only for elements \"stat\" and \"ci\"")
  expect_error(add_ci(tbl, pattern = "{stat}"), "both \"\\{stat\\}\" and \"\\{ci\\}\"")
  expect_snapshot(snap_lt(x))
})

test_that("add_ci() validates its input", {
  expect_error(add_ci(tbl, method = num ~ "wilson"), "continuous variable \"num\" must be one of \"t.test\", \"wilcox.test\"")
  expect_error(add_ci(tbl, method = cat ~ "t.test"), "categorical variable \"cat\" must be one of")
  expect_error(add_ci(tbl, statistic = num ~ "{estimate}"), "`statistic`")
  expect_error(add_ci(tbl, statistic = num ~ "no braces"), "`statistic`")
  expect_error(add_ci(tbl, style_fun = num ~ "x"), "`style_fun`")
  expect_error(add_ci(tbl, conf.level = 95), "`conf.level`")
  expect_error(add_ci(tbl, pattern = 1), "`pattern`")
  expect_error(add_ci_q(add_ci_q(tbl)), "already exist")
  expect_error(add_ci(mtcars), "must be an object created by")
  expect_error(add_ci(lm(num ~ grp, df_small) |> tbl_regression()), "no applicable method")
})

test_that("add_ci() works with add_p(), add_difference() and inline_text()", {
  x <- add_ci_q(tbl) |> add_p(include = num) |> bold_labels()
  expect_equal(cols_to_show(x), c("label", "stat_1", "ci_stat_1", "stat_2", "ci_stat_2", "p.value"))
  expect_equal(inline_text(x, variable = num, column = "ci_stat_1"), x$table_body$ci_stat_1[1])
  expect_equal(inline_text(x, variable = cat, level = "x", column = ci_stat_2), x$table_body$ci_stat_2[3])
  y <- suppressMessages(add_difference(tbl, include = num)) |> add_ci_q(include = num)
  expect_equal(cols_to_show(y), c("label", "stat_1", "ci_stat_1", "stat_2", "ci_stat_2", "estimate", "conf.low", "p.value"))
  z <- tbl_cross(df_small, row = cat, col = grp, percent = "column") |> add_ci_q()
  expect_equal(cols_to_show(z), c("label", "stat_1", "ci_stat_1", "stat_2", "ci_stat_2", "stat_0", "ci_stat_0"))
  expect_equal(z$table_body$ci_stat_0[4], paste0(style_sigfig(suppressWarnings(prop.test(6, 6))$conf.int[1], scale = 100), "%, 100%"))
})

test_that("add_stat() adds custom columns on label or level rows", {
  my_stat <- function(data, variable, by, ...) kruskal.test(data[[variable]] ~ as.factor(data[[by]]))$p.value
  x <- add_stat(tbl, fns = num ~ my_stat)
  expect_equal(names(x$table_body)[8], "add_stat_1")
  expect_equal(x$table_body$add_stat_1, c(kruskal.test(df_small$num ~ as.factor(df_small$grp))$p.value, NA, NA, NA, NA))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "add_stat_1"], "add_stat_1")
  expect_false(h$hide[h$column == "add_stat_1"])
  expect_equal(as.data.frame(x, col_labels = FALSE)$add_stat_1[1], style_sigfig(x$table_body$add_stat_1[1], digits = 3))
  expect_equal(names(x$call_list), c("tbl_summary", "add_stat"))
  expect_equal(names(add_stat(x, fns = num ~ my_stat)$table_body)[9], "add_stat_2")

  # a data frame keeps its column names; p.value columns get p-value formatting
  two <- function(data, variable, ...) data.frame(p.value = 0.0004, n_obs = sum(!is.na(data[[variable]])))
  y <- add_stat(tbl, fns = everything() ~ two)
  expect_equal(y$table_body$p.value, c(0.0004, 0.0004, NA, NA, 0.0004))
  expect_equal(y$table_body$n_obs, c(5, 6, NA, NA, 5))
  df <- as.data.frame(y, col_labels = FALSE)
  expect_equal(df$p.value[1], "<0.001")
  expect_equal(df$n_obs[1], "5.00")

  # level rows: one value per level
  lev <- function(data, variable, ...) seq_along(levels(data[[variable]]))
  z <- add_stat(tbl, fns = cat ~ lev, location = cat ~ "level")
  expect_equal(z$table_body$add_stat_1, c(NA, NA, 1, 2, NA))
  chr <- function(...) "text"
  expect_equal(add_stat(tbl, fns = num ~ chr)$table_body$add_stat_1[1], "text")
  only_data <- function(data) nrow(data)
  expect_equal(add_stat(tbl, fns = num ~ only_data)$table_body$add_stat_1[1], 6)
  expect_snapshot(snap_body(y))
})

test_that("add_stat() reports conditions and validates its input", {
  boom <- function(data, variable, by, ...) stop("boom")
  expect_snapshot(x <- add_stat(tbl, fns = num ~ boom))
  expect_true(is.na(x$table_body$add_stat_1[1]))
  noisy <- function(data, variable, by, ...) {
    warning("careful")
    1
  }
  expect_snapshot(y <- add_stat(tbl, fns = num ~ noisy))
  expect_equal(y$table_body$add_stat_1[1], 1)
  bad <- function(data, variable, by, ...) c(1, 2)
  expect_error(add_stat(tbl, fns = num ~ bad), "Dimension of \"num\"")
  expect_error(add_stat(tbl, fns = num ~ "my_stat"), "`fns`")
  expect_error(add_stat(tbl, fns = num ~ noisy, location = num ~ "foo"), "`location`")
  exists <- function(...) data.frame(stat_1 = 1)
  expect_error(add_stat(tbl, fns = num ~ exists), "already exist")
  expect_error(add_stat(tbl), "`fns` argument cannot be missing")
  expect_error(add_stat(lm(num ~ grp, df_small) |> tbl_regression(), fns = grp ~ noisy), "created with `tbl_summary()`", fixed = TRUE)
})
