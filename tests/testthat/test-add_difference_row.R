# df_small: grp a has num 1, 2, 3 (mean 2); grp b has 10, 20 (mean 15). cat is
# x, y, x in a and y, y, x in b. flag is TRUE, FALSE, TRUE in a and TRUE, NA,
# FALSE in b. Expected values come from the matching stats:: call executed in
# the test with the reference level first (decisions/0016).
tbl <- tbl_summary(df_small, by = grp, include = c(num, cat, flag), type = num ~ "continuous", missing = "no")
# prop.test() warns about the chi-squared approximation on six observations
add_diff_row <- function(...) suppressMessages(add_difference_row(...))
df_three <- data.frame(
  g3 = rep(c("a", "b", "c"), each = 3),
  num = c(1, 2, 3, 4, 6, 8, 10, 20, 30),
  stringsAsFactors = FALSE
)

test_that("add_difference_row() adds reference-minus-compared rows below each variable", {
  x <- add_diff_row(tbl, reference = "a")
  b <- x$table_body
  # one difference row after each variable's last row
  expect_equal(b$row_type, c("label", "difference_row", "label", "level", "level", "difference_row", "label", "difference_row"))
  expect_equal(b$variable, c("num", "num-row_difference", "cat", "cat", "cat", "cat-row_difference", "flag", "flag-row_difference"))
  expect_equal(b$test_name, rep(c("t.test", "smd", "prop.test"), c(2L, 4L, 2L)))
  expect_true(all(is.na(b$var_type[b$row_type == "difference_row"])))
  expect_equal(b$label[b$row_type == "difference_row"], c("Mean Difference", "Standardized Mean Difference", "Rate Difference"))
  # the reference column is empty and renders as an em dash
  expect_true(all(is.na(b$stat_1[b$row_type == "difference_row"])))
  fm <- finalize_styling(x)$fmt_missing
  expect_equal(fm$column, "stat_1")
  expect_equal(fm$symbol, "—")
  expect_equal(as_lt(x)$data$stat_1[2], "—")

  # raw statistics equal the reference-first stats:: results: a minus b
  tt <- t.test(num ~ factor(grp, levels = c("a", "b")), df_small)
  s <- x$stats$add_difference_row
  stat_of <- function(variable, name) unlist(s$stat[s$variable == variable & s$stat_name == name])
  expect_equal(stat_of("num", "estimate"), unname(tt$estimate[1] - tt$estimate[2]))
  expect_equal(stat_of("num", "conf.low"), tt$conf.int[1])
  expect_equal(stat_of("num", "p.value"), tt$p.value)
  expect_equal(unique(s$group_level), "b")
  expect_equal(unique(s$column), "stat_2")
  # SMD of cat by hand, as in test-add_difference.R: d = sqrt(1/2)
  expect_equal(stat_of("cat", "estimate"), sqrt(0.5))
  pt <- suppressWarnings(prop.test(c(2, 1), c(3, 2)))
  expect_equal(stat_of("flag", "estimate"), unname(pt$estimate[1] - pt$estimate[2]))

  # the displayed strings are the default formatters applied to those numbers:
  # "-13", "0.71", "17%"
  expect_equal(
    b$stat_2[b$row_type == "difference_row"],
    c(
      style_sigfig(unname(tt$estimate[1] - tt$estimate[2])),
      style_sigfig(sqrt(0.5)),
      style_sigfig(unname(pt$estimate[1] - pt$estimate[2]), scale = 100, suffix = "%")
    )
  )
  expect_equal(names(x$stats), c("tbl_summary", "add_difference_row"))
  expect_equal(names(x$call_list), c("tbl_summary", "add_difference_row"))
  expect_snapshot(snap_body(x))
})

test_that("every comparison lands in its own column with more than two groups", {
  x <- tbl_summary(df_three, by = g3, include = num, type = num ~ "continuous", missing = "no") |>
    add_difference_row(
      reference = "a",
      statistic = ~ c("{estimate}", "{conf.low}, {conf.high}", "{p.value}"),
      header = "Difference vs. a"
    )
  b <- x$table_body
  expect_equal(b$row_type, c("label", "label", "difference_row", "difference_row", "difference_row"))
  expect_equal(b$label, c("num", "Difference vs. a", "Mean Difference", "95% CI", "p-value"))
  expect_true(is.na(b$test_name[2])) # the header row carries no test
  # a minus b in b's column, a minus c in c's column: -4.0 and -18
  tt_b <- t.test(num ~ factor(g3, levels = c("a", "b")), df_three[df_three$g3 %in% c("a", "b"), ])
  tt_c <- t.test(num ~ factor(g3, levels = c("a", "c")), df_three[df_three$g3 %in% c("a", "c"), ])
  expect_true(all(is.na(b$stat_1[b$row_type == "difference_row"])))
  expect_equal(
    b$stat_2[3:5],
    c(
      style_sigfig(unname(tt_b$estimate[1] - tt_b$estimate[2])),
      paste0(style_sigfig(tt_b$conf.int[1]), ", ", style_sigfig(tt_b$conf.int[2])),
      style_pvalue(tt_b$p.value)
    )
  )
  expect_equal(
    b$stat_3[3:5],
    c(
      style_sigfig(unname(tt_c$estimate[1] - tt_c$estimate[2])),
      paste0(style_sigfig(tt_c$conf.int[1]), ", ", style_sigfig(tt_c$conf.int[2])),
      style_pvalue(tt_c$p.value)
    )
  )
  s <- x$stats$add_difference_row
  expect_equal(s$column[s$stat_name == "estimate"], c("stat_2", "stat_3"))
  expect_equal(s$group_level[s$stat_name == "estimate"], c("b", "c"))
  expect_snapshot(snap_body(x))
  expect_snapshot(snap_lt(x))

  # a middle reference level: its column gets the em dash
  y <- tbl_summary(df_three, by = g3, include = num, type = num ~ "continuous", missing = "no") |>
    add_difference_row(reference = "b")
  tt_a <- t.test(num ~ factor(g3, levels = c("b", "a")), df_three[df_three$g3 %in% c("a", "b"), ])
  expect_equal(y$table_body$stat_1[2], style_sigfig(unname(tt_a$estimate[1] - tt_a$estimate[2]))) # b minus a = 4.0
  expect_true(is.na(y$table_body$stat_2[2]))
  expect_equal(finalize_styling(y)$fmt_missing$column, "stat_2")
})

test_that("statistic templates, labels and the formatting arguments are honoured", {
  # wilcoxon: the Hodges-Lehmann estimate, and upstream's statistic label
  x <- tbl_summary(df_small, by = grp, include = num, type = num ~ "continuous", missing = "no") |>
    add_diff_row(
      reference = "a", test = ~"wilcox.test", conf.level = 0.9,
      statistic = ~ c("{estimate}", "{conf.low}, {conf.high}", "{statistic}")
    )
  wt <- suppressWarnings(wilcox.test(num ~ factor(grp, levels = c("a", "b")), df_small, conf.int = TRUE, conf.level = 0.9))
  b <- x$table_body
  expect_equal(b$label[b$row_type == "difference_row"], c("Median of the Difference", "90% CI", "X-squared Statistic"))
  expect_equal(
    b$stat_2[b$row_type == "difference_row"],
    c(
      style_sigfig(unname(wt$estimate)),
      paste0(style_sigfig(wt$conf.int[1]), ", ", style_sigfig(wt$conf.int[2])),
      # estimate_fun formats every statistic except the p-value, as upstream
      style_sigfig(unname(wt$statistic))
    )
  )

  # ancova is the default with adj.vars; its coefficient is reference minus
  # compared, from the reversed-levels refit as in test-add_difference.R
  y <- tbl_summary(df_small, by = grp, include = num, type = num ~ "continuous", missing = "no") |>
    add_difference_row(reference = "a", adj.vars = "flag", statistic = ~ c("{estimate}", "{std.error}"))
  d <- df_small
  d$grp <- factor(d$grp, levels = c("b", "a"))
  fit <- lm(num ~ grp + flag, d)
  expect_equal(y$table_body$test_name[1], "ancova")
  expect_equal(y$table_body$label[y$table_body$row_type == "difference_row"], c("Coefficient", "Standard Error"))
  expect_equal(y$table_body$stat_2[2], style_sigfig(unname(coef(fit)["grpa"])))
  expect_equal(y$table_body$stat_2[3], style_sigfig(unname(sqrt(diag(vcov(fit))["grpa"]))))

  # user formatters and a custom test function with bare statistic labels
  z <- tbl_summary(df_small, by = grp, include = num, type = num ~ "continuous", missing = "no") |>
    add_difference_row(
      reference = "a",
      statistic = ~ c("{estimate}", "{p.value}"),
      estimate_fun = ~ label_style_number(digits = 2),
      pvalue_fun = label_style_pvalue(digits = 3)
    )
  tt <- t.test(num ~ factor(grp, levels = c("a", "b")), df_small)
  expect_equal(
    z$table_body$stat_2[z$table_body$row_type == "difference_row"],
    c(style_number(unname(tt$estimate[1] - tt$estimate[2]), digits = 2), style_pvalue(tt$p.value, digits = 3))
  )
  custom <- function(data, variable, by, ...) {
    list(estimate = mean(data[[variable]][data[[by]] == levels(data[[by]])[1]], na.rm = TRUE), p.value = 0.5)
  }
  w <- tbl_summary(df_small, by = grp, include = num, type = num ~ "continuous", missing = "no") |>
    add_difference_row(reference = "a", test = ~custom, statistic = ~ c("{estimate}", "{p.value}"))
  expect_equal(w$table_body$label[w$table_body$row_type == "difference_row"], c("estimate", "p-value"))
  expect_true(is.na(w$table_body$test_name[w$table_body$row_type == "difference_row"][1]))
})

test_that("add_difference_row() composes with the other add_* functions", {
  # add_p() first: its p-values stay on the label rows, the difference rows
  # get NA in the numeric column, and test_name is updated on the variable
  x <- suppressMessages(add_p(tbl)) |> add_diff_row(reference = "a")
  b <- x$table_body
  expect_equal(b$test_name[b$variable == "num"], "t.test")
  expect_false(is.na(b$p.value[b$row_type == "label"][1]))
  expect_true(all(is.na(b$p.value[b$row_type == "difference_row"])))

  # add_overall() first works; the overall column is empty on difference rows
  y <- add_overall(tbl) |> add_diff_row(reference = "a")
  expect_true(all(is.na(y$table_body$stat_0[y$table_body$row_type == "difference_row"])))
  # add_overall() after cannot match the modified body
  expect_snapshot(add_overall(add_diff_row(tbl, reference = "a")), error = TRUE)

  # a second call inserts its rows directly under the variable's own rows,
  # above the first batch, whose rows keep their test_name
  z <- add_diff_row(add_diff_row(tbl, reference = "a"), reference = "a", test = ~"wilcox.test", include = num)
  bz <- z$table_body
  expect_equal(bz$label[bz$variable == "num-row_difference"], c("Median of the Difference", "Mean Difference"))
  expect_equal(bz$test_name[bz$variable == "num-row_difference"], c("wilcox.test", "t.test"))
})

test_that("add_difference_row() validates its input", {
  expect_snapshot(add_difference_row(tbl), error = TRUE)
  expect_snapshot(add_difference_row(tbl, reference = c("a", "b")), error = TRUE)
  expect_snapshot(add_difference_row(tbl, reference = factor("a")), error = TRUE)
  expect_snapshot(add_difference_row(tbl, reference = "nope"), error = TRUE)
  expect_snapshot(
    add_difference_row(tbl_summary(df_three, by = g3, include = num, type = num ~ "continuous"), reference = "d"),
    error = TRUE
  )
  expect_snapshot(add_difference_row(tbl_summary(df_small, include = num, type = num ~ "continuous"), reference = "a"), error = TRUE)
  expect_snapshot(add_difference_row(tbl, reference = "a", estimate_fun = style_sigfig), error = TRUE)
  expect_snapshot(add_difference_row(tbl, reference = "a", statistic = ~"estimate"), error = TRUE)
  # a statistic the method does not return gets a clean error, where upstream
  # leaks an internal glue error (decisions/0012)
  expect_snapshot(add_difference_row(tbl, reference = "a", include = cat, statistic = ~"{p.value}"), error = TRUE)
  # a numeric reference on a numeric `by` works, unlike upstream (decisions/0012)
  d <- data.frame(g = rep(c(0, 1), each = 3), num = c(1, 2, 3, 10, 20, 30))
  n <- tbl_summary(d, by = g, include = num, type = num ~ "continuous", missing = "no") |>
    add_difference_row(reference = 0)
  tt <- t.test(num ~ factor(g, levels = c("0", "1")), d)
  expect_equal(n$table_body$stat_2[2], style_sigfig(unname(tt$estimate[1] - tt$estimate[2])))
})

test_that("add_difference_row() warns about non-column percentages and needs a test", {
  expect_warning(
    tbl_summary(df_small, by = grp, include = cat, percent = "row") |> add_difference_row(reference = "a"),
    "column percentages"
  )
  expect_error(add_difference_row(tbl, include = num, reference = "a", group = flag), "no default test")
})
