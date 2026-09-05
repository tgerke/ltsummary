# df_small: grp a has num 1, 2, 3 (mean 2, population variance 2/3); grp b
# has 10, 20 (mean 15, variance 25). cat is x, y, x in a and y, y, x in b.
# flag is TRUE, FALSE, TRUE in a and TRUE, NA, FALSE in b.
tbl <- tbl_summary(df_small, by = grp, include = c(num, cat, flag), type = num ~ "continuous", missing = "no")
# prop.test() warns about the chi-squared approximation on six observations
add_diff <- function(...) suppressMessages(add_difference(...))
p_footnote <- function(x) {
  fh <- finalize_styling(x)$footnote_header
  fh$footnote[fh$column == "p.value"]
}

test_that("add_difference() reports the difference in means and proportions, and the SMD", {
  x <- add_diff(tbl)
  b <- x$table_body
  expect_equal(b$test_name[b$row_type == "label"], c("t.test", "smd", "prop.test"))
  tt <- t.test(num ~ grp, df_small)
  expect_equal(b$estimate[1], unname(tt$estimate[1] - tt$estimate[2]))
  expect_equal(c(b$conf.low[1], b$conf.high[1]), as.numeric(tt$conf.int))
  expect_equal(b$p.value[1], tt$p.value)
  expect_equal(b$parameter[1], unname(tt$parameter))
  # SMD of cat by hand: D = (1/3, -1/3), S = [[2/9, -2/9], [-2/9, 2/9]], so
  # d = sqrt(D' S^- D) = sqrt(1/2) and se = sqrt(6/9 + d^2/12)
  expect_equal(b$estimate[b$variable == "cat"][1], sqrt(0.5))
  expect_equal(b$std.error[b$variable == "cat"][1], sqrt(6 / 9 + 0.5 / 12))
  expect_equal(b$conf.low[b$variable == "cat"][1], sqrt(0.5) - qnorm(0.975) * sqrt(6 / 9 + 0.5 / 12))
  expect_true(is.na(b$p.value[b$variable == "cat"][1]))
  pt <- suppressWarnings(prop.test(c(2, 1), c(3, 2)))
  expect_equal(b$estimate[b$variable == "flag"][1], unname(pt$estimate[1] - pt$estimate[2]))
  expect_equal(b$p.value[b$variable == "flag"][1], pt$p.value)
  expect_true(all(is.na(b$estimate[b$row_type != "label"])))

  h <- x$table_styling$header
  expect_equal(h$label[h$column %in% c("estimate", "conf.low", "p.value")], c("**Difference**", "**95% CI**", "**p-value**"))
  expect_equal(cols_to_show(x), c("label", "stat_1", "stat_2", "estimate", "conf.low", "p.value"))
  styling <- finalize_styling(x)
  expect_equal(styling$cols_merge$pattern, "{conf.low}, {conf.high}")
  expect_equal(styling$cols_merge$row_numbers[[1]], c(1L, 2L, 5L))
  expect_equal(styling$abbreviation$abbreviation, "CI = Confidence Interval")
  expect_equal(
    styling$footnote_header$footnote[styling$footnote_header$column == "p.value"],
    "Welch Two Sample t-test; Standardized Mean Difference; 2-sample test for equality of proportions with continuity correction"
  )
  df <- as.data.frame(x, col_labels = FALSE)
  expect_equal(df$estimate, c("-13", "0.71", NA, NA, "17%"))
  expect_equal(df$conf.low, c("-73, 47", "-0.94, 2.4", NA, NA, "-87%, 100%"))
  expect_equal(df$p.value, c("0.2", NA, NA, NA, ">0.9"))
  expect_equal(names(x$stats), c("tbl_summary", "add_difference"))
  expect_equal(names(x$call_list), c("tbl_summary", "add_difference"))
  # the Welch interval is found numerically and the proportion test's
  # chi-square is machine zero here, so their last digits are left out
  expect_snapshot(snap_body(modify_table_body(x, function(b) b[setdiff(names(b), c("conf.low", "conf.high", "statistic"))])))
})

test_that("ancova is the default with adj.vars, and is available without", {
  x <- add_difference(tbl, include = num, adj.vars = flag)
  d <- df_small
  d$grp <- factor(d$grp, levels = c("b", "a"))
  fit <- lm(num ~ grp + flag, d)
  expect_equal(x$table_body$test_name[1], "ancova")
  expect_equal(x$table_body$estimate[1], unname(coef(fit)["grpa"]))
  expect_equal(x$table_body$std.error[1], unname(coef(summary(fit))["grpa", "Std. Error"]))
  expect_equal(x$table_body$statistic[1], unname(coef(summary(fit))["grpa", "t value"]))
  expect_equal(x$table_body$p.value[1], unname(coef(summary(fit))["grpa", "Pr(>|t|)"]))
  expect_equal(c(x$table_body$conf.low[1], x$table_body$conf.high[1]), unname(confint(fit)["grpa", ]))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "estimate"], "**Adjusted Difference**")
  expect_equal(p_footnote(x), "ANCOVA")

  y <- add_difference(tbl, include = num, test = num ~ "ancova", conf.level = 0.9)
  fit0 <- lm(num ~ grp, d)
  expect_equal(y$table_body$estimate[1], unname(coef(fit0)["grpa"]))
  expect_equal(c(y$table_body$conf.low[1], y$table_body$conf.high[1]), unname(confint(fit0, level = 0.9)["grpa", ]))
  expect_equal(p_footnote(y), "One-way ANOVA")
  expect_equal(y$table_styling$header$label[y$table_styling$header$column == "estimate"], "**Difference**")
  expect_equal(y$table_styling$header$label[y$table_styling$header$column == "conf.low"], "**90% CI**")
  # categorical variables have no default with adj.vars
  expect_error(add_difference(tbl, include = cat, adj.vars = flag), "no default test for variable \"cat\"")
})

test_that("add_p() runs an ANCOVA with adj.vars", {
  x <- add_p(tbl, include = num, adj.vars = flag)
  d <- df_small
  d$grp <- factor(d$grp, levels = c("b", "a"))
  fit <- lm(num ~ grp + flag, d)
  expect_equal(x$table_body$test_name[1], "ancova")
  expect_equal(x$table_body$p.value[1], unname(coef(summary(fit))["grpa", "Pr(>|t|)"]))
  expect_equal(x$table_body$estimate[1], unname(coef(fit)["grpa"]))
  h <- x$table_styling$header
  expect_true(h$hide[h$column == "estimate"])
  expect_equal(h$label[h$column == "estimate"], "**Adjusted Difference**")
  expect_equal(p_footnote(x), "ANCOVA")
  y <- add_p(tbl, adj.vars = flag, test = list(cat ~ "fisher.test", flag ~ "fisher.test"))
  expect_equal(y$table_body$test_name[y$table_body$row_type == "label"], c("ancova", "fisher.test", "fisher.test"))
  expect_error(add_p(tbl, include = cat, adj.vars = flag), "no default test")
  three <- tbl_summary(trial, by = grade, include = age, missing = "no")
  expect_error(add_p(three, adj.vars = trt), "no default test")
  expect_error(add_p(tbl, adj.vars = nope), "\"nope\"")
})

test_that("methods can be chosen, with arguments, and the SMD follows the variable class", {
  x <- add_diff(tbl, test = list(num ~ "wilcox.test", cat ~ "smd", flag ~ "smd"),
                test.args = num ~ list(exact = FALSE))
  wt <- wilcox.test(num ~ grp, df_small, conf.int = TRUE, exact = FALSE)
  expect_equal(x$table_body$estimate[1], unname(wt$estimate))
  expect_equal(x$table_body$p.value[1], wt$p.value)
  # a logical variable is 0/1: d = (mean_a - mean_b) / sqrt((var_a + var_b) / 2)
  p_a <- 2 / 3
  p_b <- 1 / 2
  d_flag <- (p_a - p_b) / sqrt((p_a * (1 - p_a) + p_b * (1 - p_b)) / 2)
  expect_equal(x$table_body$estimate[x$table_body$variable == "flag"][1], d_flag)
  expect_equal(x$table_body$std.error[x$table_body$variable == "flag"][1], sqrt(5 / 6 + d_flag^2 / 10))
  expect_equal(p_footnote(x), "Wilcoxon rank sum test; Standardized Mean Difference")

  # the numeric SMD uses population variances: 2/3 and 25
  y <- add_difference(tbl, include = num, test = num ~ "smd")
  expect_equal(y$table_body$estimate[1], (2 - 15) / sqrt((2 / 3 + 25) / 2))
  expect_equal(y$table_body$std.error[1], sqrt(5 / 6 + y$table_body$estimate[1]^2 / 10))
  # an integer variable not coded 0/1 is used as is, with a warning
  d <- df_small
  d$two <- c(1L, 2L, 1L, 2L, 2L, 1L)
  expect_snapshot(z <- tbl_summary(d, by = grp, include = two, type = two ~ "categorical", missing = "no") |> add_difference(test = two ~ "smd"))
  expect_equal(z$table_body$estimate[1], (4 / 3 - 5 / 3) / sqrt((2 / 9 + 2 / 9) / 2))
  # a dichotomous factor is treated as a factor, so the SMD has no sign
  d$yn <- factor(ifelse(d$flag, "yes", "no"))
  w <- tbl_summary(d, by = grp, include = yn, missing = "no") |> add_difference(test = yn ~ "smd")
  expect_equal(w$table_body$estimate[1], abs(d_flag))
  expect_equal(w$table_body$var_type[1], "dichotomous")
  expect_equal(as.data.frame(w, col_labels = FALSE)$estimate[1], style_sigfig(abs(d_flag)))
})

test_that("the effect sizes add the standardized difference without a p-value", {
  x <- add_diff(tbl, include = num, test = num ~ "cohens_d")
  b <- x$table_body
  expect_equal(b$test_name[1], "cohens_d")
  # a is 1, 2, 3 and b is 10, 20: d = -13 over the pooled sd sqrt(52 / 3)
  d <- -13 / sqrt(52 / 3)
  expect_equal(b$estimate[1], d)
  expect_false("p.value" %in% names(b))
  expect_equal(cols_to_show(x), c("label", "stat_1", "stat_2", "estimate", "conf.low"))
  h <- x$table_styling$header
  expect_equal(h$label[h$column %in% c("estimate", "conf.low")], c("**Difference**", "**95% CI**"))
  fh <- finalize_styling(x)$footnote_header
  expect_equal(fh$footnote[fh$column == "estimate"], "Cohen's D")
  expect_equal(as.data.frame(x, col_labels = FALSE)$estimate[1], style_sigfig(d))
  expect_equal(x$stats$add_difference$stat_name, c("estimate", "conf.low", "conf.high", "method"))

  J <- gamma(3 / 2) / (sqrt(3 / 2) * gamma(1))
  y <- add_diff(tbl, include = num, test = num ~ "hedges_g", estimate_fun = all_tests("hedges_g") ~ label_style_number(digits = 3))
  expect_equal(y$table_body$estimate[1], d * J)
  expect_equal(as.data.frame(y, col_labels = FALSE)$estimate[1], style_number(d * J, digits = 3))
  expect_equal(all_tests("hedges_g")$fn(table_meta(y), NULL), "num")
  expect_equal(inline_text(y, variable = num, column = "estimate"), style_number(d * J, digits = 3))
  expect_snapshot(snap_body(y))

  # the paired forms pair on group, and the row functions label the estimate
  paired <- data.frame(
    id = rep(1:4, 2), time = factor(rep(c("pre", "post"), each = 4), levels = c("pre", "post")),
    score = c(10, 12, 9, 14, 11, 15, 9, 16)
  )
  z <- tbl_summary(paired, by = time, include = score, type = score ~ "continuous", missing = "no") |>
    add_difference(test = score ~ "paired_hedges_g", group = id)
  # pre minus post is -1, -3, 0, -2 over its sd, times J(3)
  expect_equal(z$table_body$estimate[1], -1.5 / sqrt(5 / 3) * J)
  zh <- finalize_styling(z)$footnote_header
  expect_equal(zh$footnote[zh$column == "estimate"], "Paired Hedge's G")
  r <- add_difference_row(tbl, include = num, reference = "a", test = num ~ "cohens_d", statistic = num ~ c("{estimate}", "{conf.low}"))
  rb <- r$table_body
  expect_equal(rb$label[rb$row_type == "difference_row"], c("Effect Size Estimate", "CI Lower Bound"))
  expect_equal(rb$stat_2[rb$row_type == "difference_row"][1], style_sigfig(d))
  # not built in for add_p(), and then not the name of a function either
  expect_error(add_p(tbl, include = num, test = num ~ "cohens_d"), "neither a built-in test")
})

test_that("estimate_fun is a formula list applied per variable", {
  x <- add_diff(tbl, estimate_fun = num ~ label_style_number(digits = 2))
  df <- as.data.frame(x, col_labels = FALSE)
  expect_equal(df$estimate[1], "-13.00")
  expect_equal(df$conf.low[1], "-73.15, 47.15")
  expect_equal(df$estimate[2], "0.71")
  expect_equal(df$estimate[5], "17%")
  y <- add_diff(tbl, estimate_fun = everything() ~ label_style_number(digits = 1))
  expect_equal(as.data.frame(y, col_labels = FALSE)$estimate[c(1, 2, 5)], c("-13.0", "0.7", "0.2"))
  z <- add_diff(tbl, estimate_fun = list(all_dichotomous() ~ label_style_percent(), all_tests("smd") ~ label_style_number(digits = 3)))
  expect_equal(as.data.frame(z, col_labels = FALSE)$estimate[c(1, 2, 5)], c("-13", "0.707", "17"))
  expect_error(add_difference(tbl, estimate_fun = label_style_number()), "must be a list of formulas")
  expect_error(add_diff(tbl, estimate_fun = num ~ "x"), "`estimate_fun`")
})

test_that("paired methods use group, and unused arguments are reported", {
  paired <- data.frame(
    id = rep(1:4, 2), time = rep(c("pre", "post"), each = 4),
    score = c(10, 12, 9, 15, 12, 15, 10, 18)
  )
  paired$time <- factor(paired$time, levels = c("pre", "post"))
  x <- tbl_summary(paired, by = time, include = score, missing = "no") |>
    add_difference(test = score ~ "paired.t.test", group = id)
  tt <- t.test(paired$score[1:4], paired$score[5:8], paired = TRUE)
  expect_equal(x$table_body$estimate[1], unname(tt$estimate))
  expect_equal(x$table_body$p.value[1], tt$p.value)
  expect_error(tbl_summary(paired, by = time, include = score, missing = "no") |> add_difference(group = id), "no default test")
  expect_snapshot(y <- add_difference(tbl, include = cat, test = cat ~ "smd", adj.vars = flag))
  expect_true(is.na(y$table_body$estimate[1]))
  expect_snapshot(z <- add_difference(tbl, include = num, test = num ~ "ancova", test.args = num ~ list(a = 1)))
  expect_true(is.na(z$table_body$p.value[1]))
})

test_that("add_difference() validates its input", {
  expect_error(add_difference(tbl_summary(df_small, include = num)), "not specified")
  expect_error(add_difference(tbl_summary(trial, by = grade, include = age)), "exactly two levels")
  expect_error(add_difference(tbl, conf.level = 1), "`conf.level`")
  expect_error(add_difference(tbl, pvalue_fun = "x"), "`pvalue_fun`")
  expect_error(add_difference(tbl, group = c(num, cat)), "single column")
  expect_error(add_difference(tbl, test = num ~ 1), "must be a string or a function")
  expect_error(add_diff(add_diff(tbl)), "already present")
  expect_warning(
    tbl_summary(df_small, by = grp, include = cat, percent = "row") |> add_difference(),
    "column percentages"
  )
  expect_no_warning(tbl_summary(df_small, by = grp, include = num, type = num ~ "continuous", percent = "row", missing = "no") |> add_difference())
  # a test that is not built in for add_difference() is looked up as a function
  expect_snapshot(x <- add_difference(tbl, include = num, test = num ~ "kruskal.test"))
  expect_true(is.na(x$table_body$p.value[1]))
  expect_error(add_difference(mtcars), "must be an object created by")
})

test_that("the difference columns work with the other functions", {
  x <- add_diff(tbl) |> add_q() |> bold_p(t = 0.3) |> sort_p()
  expect_equal(x$table_body$variable[1], "num")
  expect_true("q.value" %in% names(x$table_body))
  expect_equal(inline_text(x, variable = num, column = "estimate"), "-13")
  expect_equal(inline_text(x, variable = num, column = "conf.low"), "-73")
  expect_equal(inline_text(x, variable = num, pattern = "{estimate} ({conf.low}, {conf.high}); {p.value}"), "-13 (-73, 47); p=0.2")
  expect_equal(inline_text(x, variable = cat, column = "estimate"), "0.71")
  y <- add_diff(tbl) |> add_overall() |> modify_header(estimate = "**Diff.**") |> modify_column_hide(p.value)
  expect_equal(cols_to_show(y), c("label", "stat_0", "stat_1", "stat_2", "estimate", "conf.low"))
  expect_equal(all_tests("smd")$fn(table_meta(y), NULL), "cat")
  expect_snapshot(snap_lt(y))
})

test_that("levels picks the two groups compared and the direction", {
  # a third group c with num 4, 6 (mean 5): a - c is 2 - 5 = -3
  d <- rbind(df_small, data.frame(grp = "c", num = c(4, 6), cat = factor(c("x", "y")), flag = c(TRUE, FALSE)))
  three <- tbl_summary(d, by = grp, include = num, type = num ~ "continuous", missing = "no")
  expect_snapshot(add_difference(three), error = TRUE)
  x <- add_difference(three, levels = c("a", "c"))
  tt <- t.test(num ~ grp, d[d$grp %in% c("a", "c"), ])
  expect_equal(x$table_body$estimate[1], -3)
  expect_equal(x$table_body$estimate[1], unname(tt$estimate[1] - tt$estimate[2]))
  expect_equal(c(x$table_body$conf.low[1], x$table_body$conf.high[1]), as.numeric(tt$conf.int))
  expect_equal(x$table_body$p.value[1], tt$p.value)
  # every group keeps its column, and the full data is restored
  expect_equal(cols_to_show(x), c("label", "stat_1", "stat_2", "stat_3", "estimate", "conf.low", "p.value"))
  expect_equal(nrow(x$inputs$data), nrow(d))
  expect_equal(levels(x$inputs$data$grp), NULL)
  fh <- x$table_styling$footnote_header
  expect_equal(fh$column[fh$footnote == "Difference: a - c"], c("estimate", "conf.low", "conf.high", "p.value"))
  expect_equal(p_footnote(x), c("Welch Two Sample t-test", "Difference: a - c"))
  # the reverse order flips the sign, and two levels can be flipped too
  y <- add_difference(three, levels = c("c", "a"))
  expect_equal(y$table_body$estimate[1], 3)
  expect_equal(y$table_body$p.value[1], tt$p.value)
  expect_equal(p_footnote(y)[2], "Difference: c - a")
  z <- add_difference(tbl, include = num, levels = c("b", "a"))
  expect_equal(z$table_body$estimate[1], 13)
  expect_equal(p_footnote(add_difference(tbl, include = num)), "Welch Two Sample t-test")
  expect_snapshot(add_difference(three, levels = "a"), error = TRUE)
  expect_snapshot(add_difference(three, levels = c("a", "a")), error = TRUE)
  expect_snapshot(add_difference(three, levels = c("a", "z")), error = TRUE)
  expect_snapshot(snap_body(modify_table_body(x, function(b) b[setdiff(names(b), c("conf.low", "conf.high", "statistic"))])))
})

test_that("estimate_fun = NULL keeps the defaults", {
  expect_equal(add_diff(tbl, estimate_fun = NULL)$table_body, add_diff(tbl)$table_body)
})
