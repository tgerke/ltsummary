skip_if_not_installed("survival")
library(survival)

# Kaplan-Meier by hand. Group a: events at 1, 2, 4 and a censoring at 3, so
# S(1) = 3/4, S(2) = 1/2, S(4) = 0. Group b: events at 5 and 7, censorings at
# 6 and 8, so S(5) = 3/4, S(7) = 3/8. Overall: S(2) = 3/4, S(5) = 0.45,
# S(7) = 0.225. Medians: a = 3 (S reaches 1/2 exactly at 2, midpoint to 4),
# b = 7, overall = 5.
df_surv <- data.frame(
  time = c(1, 2, 3, 4, 5, 6, 7, 8),
  status = c(1, 1, 0, 1, 1, 0, 1, 0),
  grp = rep(c("a", "b"), each = 4),
  stringsAsFactors = FALSE
)
attr(df_surv$grp, "label") <- "Group"
fit_grp <- survfit(Surv(time, status) ~ grp, df_surv)
fit_all <- survfit(Surv(time, status) ~ 1, df_surv)

test_that("tbl_survfit() reports survival probabilities at times", {
  x <- tbl_survfit(fit_grp, times = c(2, 6))
  b <- x$table_body
  expect_s3_class(x, c("tbl_survfit", "ltsummary"))
  expect_equal(names(b), c("variable", "var_label", "row_type", "label", "stat_1", "stat_2"))
  expect_equal(b$variable, rep("grp", 3))
  expect_equal(b$row_type, c("label", "level", "level"))
  expect_equal(b$label, c("Group", "a", "b"))
  ref <- summary(fit_grp, times = c(2, 6), extend = TRUE)
  fmt <- function(i) paste0(style_percent(ref$surv[i]), "% (", style_percent(ref$lower[i]), "%, ", style_percent(ref$upper[i]), "%)")
  expect_equal(b$stat_1, c(NA, fmt(1), fmt(3)))
  expect_equal(b$stat_2[3], fmt(4))
  expect_equal(b$stat_2[2], "0% (—, —)")
  h <- x$table_styling$header
  expect_equal(h$label[!h$hide], c("**Characteristic**", "**Time 2**", "**Time 6**"))
  expect_equal(h$modify_stat_time, c(NA, NA, NA, NA, 2, 6))
  expect_equal(names(x$inputs$x), "grp")
  expect_equal(x$inputs$times, c(2, 6))
  expect_equal(names(x$call_list), "tbl_survfit")
  stats <- x$stats$tbl_survfit
  expect_equal(unlist(stats$stat[stats$stat_name == "estimate" & stats$column == "stat_1"]), c(0.5, 1))
  expect_equal(unlist(stats$stat[stats$stat_name == "n.risk" & stats$column == "stat_1"]), c(3, 4))
  expect_snapshot(snap_body(x))
})

test_that("tbl_survfit() reports survival quantiles with probs", {
  x <- tbl_survfit(fit_grp, probs = 0.5)
  # medians derived in the file header: a = 3, b = 7. The lower limits invert
  # the log-Greenwood confidence band of S(t) (a = 1, b = 5) and the upper
  # limits are undefined on 4 subjects, shown as an em dash. The hand literals
  # stay beside the live oracle because quantile() here repeats the package's
  # internal call (decisions/0016).
  expect_equal(x$table_body$stat_1, c(NA, "3.0 (1.0, —)", "7.0 (5.0, —)"))
  q <- quantile(fit_grp, probs = 0.5)
  fmt_q <- function(est, lo) paste0(style_sigfig(est), " (", ifelse(is.na(lo), "—", style_sigfig(lo)), ", —)")
  expect_equal(x$table_body$stat_1, c(NA, fmt_q(q$quantile[[1]], q$lower[[1]]), fmt_q(q$quantile[[2]], q$lower[[2]])))
  expect_equal(x$table_styling$header$label[x$table_styling$header$column == "stat_1"], "**50% Percentile**")
  expect_equal(x$table_styling$header$modify_stat_prob[x$table_styling$header$column == "stat_1"], 0.5)
  y <- tbl_survfit(fit_all, probs = c(0.25, 0.5), label_header = "**{prob*100}th**", estimate_fun = label_style_number())
  expect_equal(y$table_body$variable, "..overall_1..")
  expect_equal(y$table_body$label, "Overall")
  # overall quantiles by hand: S(t) equals 0.75 exactly from t = 2 until the
  # drop at t = 4, so the 25th percentile is the midpoint 3 (lower limit 1);
  # S(5) = 0.45 crosses 0.5 outright, so the median is 5 (lower limit 4)
  expect_equal(y$table_body$stat_1, "3 (1, —)")
  expect_equal(y$table_body$stat_2, "5 (4, —)")
  qy <- quantile(fit_all, probs = c(0.25, 0.5))
  n0 <- label_style_number()
  fmt_qy <- function(i) paste0(n0(qy$quantile[[i]]), " (", n0(qy$lower[[i]]), ", —)")
  expect_equal(y$table_body$stat_1, fmt_qy(1))
  expect_equal(y$table_body$stat_2, fmt_qy(2))
  expect_equal(y$table_styling$header$label[y$table_styling$header$column %in% c("stat_1", "stat_2")], c("**25th**", "**50th**"))
  expect_snapshot(snap_body(x))
})

test_that("a list of models stacks, and the overall model is a single row", {
  x <- tbl_survfit(list(fit_all, fit_grp), times = 2)
  b <- x$table_body
  expect_equal(b$variable, c("..overall_1..", "grp", "grp", "grp"))
  expect_equal(b$row_type, c("label", "label", "level", "level"))
  expect_equal(b$stat_1[1], "75% (50%, 100%)")
  expect_true(is.na(b$stat_1[2]))
  expect_equal(names(x$inputs$x), c("..overall_1..", "grp"))
  expect_message(y <- tbl_survfit(list(fit_grp, fit_grp), times = 2), "not uniquely identified")
  expect_equal(unique(y$table_body$variable), c("grp", "grp_1"))
})

test_that("the data frame input fits one model per variable", {
  d <- df_surv
  d$flag <- c(TRUE, FALSE, TRUE, FALSE, TRUE, FALSE, TRUE, FALSE)
  x <- tbl_survfit(d, y = Surv(time, status), include = c(grp, flag), times = 2, conf.level = 0.9)
  expect_equal(x$table_body$variable, c("grp", "grp", "grp", "flag", "flag", "flag"))
  expect_equal(x$table_body$label, c("Group", "a", "b", "flag", "FALSE", "TRUE"))
  expect_equal(x$inputs$x$grp$conf.int, 0.9)
  expect_s3_class(x$inputs$x$grp$call$data, "data.frame")
  expect_equal(x$models$grp$formula, Surv(time, status) ~ grp, ignore_attr = TRUE)
  # the outcome variables are dropped from include, and y can be a string
  y <- tbl_survfit(d, y = "Surv(time, status)", times = 2)
  expect_equal(unique(y$table_body$variable), c("grp", "flag"))
  expect_error(tbl_survfit(d, y = Surv(time, status), include = c(time, status), times = 2), "No variables were selected")
  expect_error(tbl_survfit(d, y = time, include = grp, times = 2), "class <Surv>")
  expect_error(tbl_survfit(d, include = grp, times = 2), "`y` argument cannot be missing")
  expect_error(tbl_survfit(d, y = Surv(time, status), times = 2, conf.level = 2), "`conf.level`")
})

test_that("type transforms the probabilities and swaps the limits", {
  ref <- summary(fit_all, times = 2, extend = TRUE)
  risk <- tbl_survfit(fit_all, times = 2, type = "risk")
  expect_equal(risk$table_body$stat_1, paste0(style_percent(1 - ref$surv), "% (", style_percent(1 - ref$upper), "%, ", style_percent(1 - ref$lower), "%)"))
  cumhaz <- tbl_survfit(fit_all, times = 2, type = "cumhaz", estimate_fun = label_style_sigfig())
  expect_equal(cumhaz$table_body$stat_1, paste0(style_sigfig(-log(ref$surv)), " (", style_sigfig(-log(ref$upper)), ", ", style_sigfig(-log(ref$lower)), ")"))
  expect_equal(tbl_survfit(fit_all, times = 2, type = "survival")$table_body$stat_1, tbl_survfit(fit_all, times = 2)$table_body$stat_1)
  expect_error(tbl_survfit(fit_all, probs = 0.5, type = "risk"), "`type` argument when the `probs`")
  expect_error(tbl_survfit(fit_all, times = 2, type = "hazard"), "`type`")
})

test_that("statistic, label, label_header, estimate_fun and missing are honoured", {
  x <- tbl_survfit(fit_grp, times = 2, statistic = "{estimate} [{n.risk} at risk, SE {std.error}]",
                   label = list(grp = "Arm"), label_header = "**{time} days**", estimate_fun = label_style_sigfig(digits = 3))
  expect_equal(x$table_body$label[1], "Arm")
  expect_equal(x$table_body$stat_1[2], "0.500 [3.0 at risk, SE 0.3]")
  expect_equal(x$table_styling$header$label[x$table_styling$header$column == "stat_1"], "**2 days**")
  y <- tbl_survfit(list(fit_all, fit_grp), times = 6, label = "Everything", missing = "NR")
  expect_equal(y$table_body$label, c("Everything", "Everything", "a", "b"))
  expect_equal(y$table_body$stat_1[3], "0% (NR, NR)")
  z <- tbl_survfit(fit_grp, times = 2, label = ~ "All")
  expect_equal(z$table_body$label[1], "All")
  expect_error(tbl_survfit(fit_grp, times = 2, statistic = "{foo}"), "Statistic \"foo\"")
  expect_error(tbl_survfit(fit_grp, times = 2, statistic = "none"), "at least one statistic")
  expect_error(tbl_survfit(fit_grp, times = 2, label = grp ~ 1), "`label`")
})

test_that("strata levels are read from the call, and multi-state models use the first state", {
  d <- df_surv
  d$g2 <- factor(d$grp)
  fit_fct <- survfit(Surv(time, status) ~ factor(grp), d)
  x <- tbl_survfit(fit_fct, times = 2)
  expect_equal(x$table_body$label, c("Group", "a", "b"))
  expect_equal(x$models$grp$term, "factor(grp)")
  # the first level of the status factor is the censoring code
  d$state <- factor(
    c("censor", "cancer", "censor", "other", "cancer", "censor", "other", "censor"),
    levels = c("censor", "cancer", "other")
  )
  fit_ms <- survfit(Surv(time, state) ~ grp, d)
  expect_message(y <- tbl_survfit(fit_ms, times = 4), "Showing probabilities into state 'cancer'")
  s <- summary(fit_ms, times = 4, extend = TRUE)
  j <- match("cancer", colnames(s$pstate))
  expect_equal(
    y$table_body$stat_1[2],
    paste0(style_percent(s$pstate[1, j]), "% (", style_percent(s$lower[1, j]), "%, ", style_percent(s$upper[1, j]), "%)")
  )
  expect_error(tbl_survfit(fit_ms, times = 4, type = "risk"), "multi-state")
  expect_error(suppressMessages(tbl_survfit(fit_ms, times = 4)) |> add_nevent(), "Multi-state models are not supported")
})

test_that("tbl_survfit() validates its input", {
  expect_error(tbl_survfit(), "`x` argument cannot be missing")
  expect_error(tbl_survfit(fit_grp), "one and only one of arguments `times` and `probs`")
  expect_error(tbl_survfit(fit_grp, times = 2, probs = 0.5), "one and only one")
  expect_error(tbl_survfit(fit_grp, times = "2"), "`times`")
  expect_error(tbl_survfit(fit_grp, probs = 1.5), "`probs`")
  expect_error(tbl_survfit(list(fit_grp, 1), times = 2), "survfit object")
  expect_error(tbl_survfit(1, times = 2), "survfit object")
  expect_error(tbl_survfit(survfit(Surv(time, status) ~ grp + status, df_surv), times = 2), "no more than one stratifying variable")
  expect_error(tbl_survfit(fit_grp, times = 2, estimate_fun = "x"), "`estimate_fun`")
  expect_error(tbl_survfit(fit_grp, times = 2, missing = 1), "`missing`")
})

test_that("add_p() compares survival curves with the survdiff and coxph tests", {
  x <- tbl_survfit(list(fit_all, fit_grp), times = 2) |> add_p()
  b <- x$table_body
  expect_equal(names(b)[1:2], c("variable", "test_name"))
  expect_equal(b$test_name, c(NA, "logrank", "logrank", "logrank"))
  sd <- survdiff(Surv(time, status) ~ grp, df_surv)
  expect_equal(b$p.value, c(NA, pchisq(sd$chisq, 1, lower.tail = FALSE), NA, NA))
  expect_equal(b$statistic[2], sd$chisq)
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "p.value"], "**p-value**")
  expect_false(h$hide[h$column == "p.value"])
  expect_true(h$hide[h$column == "statistic"])
  expect_equal(finalize_styling(x)$footnote_header$footnote[1], "Log-rank test")
  expect_equal(as.data.frame(x, col_labels = FALSE)$p.value[2], style_pvalue(sd$pvalue))
  expect_equal(names(x$stats), c("tbl_survfit", "add_p"))
  expect_equal(names(x$call_list), c("tbl_survfit", "add_p"))

  peto <- tbl_survfit(fit_grp, times = 2) |> add_p(test = "petopeto_gehanwilcoxon")
  expect_equal(peto$table_body$statistic[1], survdiff(Surv(time, status) ~ grp, df_surv, rho = 1)$chisq)
  expect_equal(finalize_styling(peto)$footnote_header$footnote[1], "Peto & Peto modification of Gehan-Wilcoxon test")
  rho <- tbl_survfit(fit_grp, times = 2) |> add_p(test = "survdiff", test.args = list(rho = 0.5))
  expect_equal(rho$table_body$statistic[1], survdiff(Surv(time, status) ~ grp, df_surv, rho = 0.5)$chisq)
  expect_equal(finalize_styling(rho)$footnote_header$footnote[1], "G-rho test (ρ = 0.5)")

  tbl_trial <- tbl_survfit(survfit(Surv(ttdeath, death) ~ trt, trial), times = 12)
  cox <- summary(coxph(Surv(ttdeath, death) ~ trt, trial))
  for (case in list(c("coxph_lrt", "logtest", "Cox regression (LRT)"), c("coxph_wald", "waldtest", "Cox regression (Wald)"), c("coxph_score", "sctest", "Cox regression (Score)"))) {
    y <- add_p(tbl_trial, test = case[1])
    expect_equal(y$table_body$p.value[1], unname(cox[[case[2]]][["pvalue"]]))
    expect_equal(y$table_body$statistic[1], unname(cox[[case[2]]][["test"]]))
    expect_equal(finalize_styling(y)$footnote_header$footnote[1], case[3])
  }
  expect_snapshot(snap_body(x))
})

test_that("add_p() takes tests per variable and an include argument", {
  d <- df_surv
  d$flag <- c(TRUE, FALSE, TRUE, FALSE, TRUE, FALSE, TRUE, FALSE)
  x <- tbl_survfit(d, y = Surv(time, status), include = c(grp, flag), times = 2) |>
    add_p(test = list(grp ~ "logrank", flag ~ "survdiff"), test.args = flag ~ list(rho = 1), pvalue_fun = label_style_pvalue(digits = 3))
  b <- x$table_body
  expect_equal(b$test_name[b$row_type == "label"], c("logrank", "survdiff"))
  expect_equal(b$p.value[b$variable == "flag"][1], survdiff(Surv(time, status) ~ flag, d, rho = 1)$pvalue)
  expect_equal(finalize_styling(x)$footnote_header$footnote[1], "Log-rank test; Peto & Peto modification of Gehan-Wilcoxon test")
  expect_equal(as.data.frame(x, col_labels = FALSE)$p.value[1], style_pvalue(b$p.value[1], digits = 3))
  y <- tbl_survfit(d, y = Surv(time, status), include = c(grp, flag), times = 2) |> add_p(include = flag)
  expect_equal(y$table_body$test_name[y$table_body$row_type == "label"], c(NA, "logrank"))
  expect_true(is.na(y$table_body$p.value[1]))
  expect_error(tbl_survfit(fit_all, times = 2) |> add_p(), "no stratified models")
  expect_error(tbl_survfit(fit_grp, times = 2) |> add_p(test = "tarone"), "must be one of \"logrank\"")
  expect_error(tbl_survfit(fit_grp, times = 2) |> add_p(test.args = list(1)), "`test.args`")
  expect_error(tbl_survfit(fit_grp, times = 2) |> add_p(pvalue_fun = 1), "`pvalue_fun`")
})

test_that("add_p() and add_n() need the formula and data of the survfit() call", {
  make_fit <- function() {
    d <- df_surv
    survfit(Surv(time, status) ~ grp, d)
  }
  x <- tbl_survfit(make_fit(), times = 2)
  expect_equal(x$table_body$label[1], "grp")
  expect_null(x$models$grp$data)
  expect_error(add_p(x), "could not be evaluated")
  expect_equal(add_n(x)$table_body$N, c(8, NA, NA))
  # a stored formula is evaluated where tbl_survfit() is called
  f <- Surv(time, status) ~ grp
  y <- tbl_survfit(survfit(f, df_surv), times = 2) |> add_p()
  expect_equal(y$table_body$p.value[1], survdiff(Surv(time, status) ~ grp, df_surv)$pvalue)
  # a call with the data inlined carries its own data
  z <- tbl_survfit(do.call(survfit, list(Surv(time, status) ~ grp, data = df_surv)), times = 2) |> add_p()
  expect_equal(z$table_body$p.value[1], y$table_body$p.value[1])
})

test_that("add_n() and add_nevent() count observations and events", {
  x <- tbl_survfit(list(fit_all, fit_grp), times = 2) |> add_n() |> add_nevent()
  b <- x$table_body
  expect_equal(names(b)[1:6], c("variable", "var_label", "row_type", "label", "N", "nevent"))
  expect_equal(b$N, c(8, 8, NA, NA))
  expect_equal(b$nevent, c(5, 5, NA, NA))
  h <- x$table_styling$header
  expect_equal(h$label[h$column %in% c("N", "nevent")], c("**N**", "**Event N**"))
  expect_equal(as.data.frame(x, col_labels = FALSE)$N, c("8", "8", NA, NA))
  expect_equal(names(x$call_list), c("tbl_survfit", "add_n", "add_nevent"))
  y <- tbl_survfit(fit_grp, times = 2) |> add_nevent() |> add_n()
  expect_equal(names(y$table_body)[5:6], c("N", "nevent"))
  expect_error(add_n(x), "already present")
  expect_snapshot(snap_body(x))
})

test_that("inline_text() reports survfit cells by time, prob or column", {
  x <- tbl_survfit(fit_grp, times = c(2, 6)) |> add_p()
  expect_equal(inline_text(x, time = 2, level = "a"), "50% (19%, 100%)")
  expect_equal(inline_text(x, time = 6, level = "b", pattern = "{estimate} [{conf.low} to {conf.high}]"), "75% [43% to 100%]")
  expect_equal(inline_text(x, time = 2, level = "a", estimate_fun = label_style_sigfig(digits = 3), pattern = "{estimate}"), "0.500")
  expect_equal(inline_text(x, time = 2, level = "a", pattern = "{n.risk} at risk"), "3.0 at risk")
  expect_equal(inline_text(x, column = p.value), "p=0.021")
  expect_equal(inline_text(x, column = "p.value", pvalue_fun = label_style_pvalue(digits = 3)), "0.021")
  expect_equal(inline_text(x, time = 2, level = "a", pattern = "{estimate}; {p.value}"), "50%; p=0.021")
  y <- tbl_survfit(list(fit_all, fit_grp), probs = 0.5)
  expect_equal(inline_text(y, prob = 0.5), "5.0 (4.0, —)")
  expect_equal(inline_text(y, prob = 0.5, variable = grp, level = "b"), "7.0 (5.0, —)")
  expect_equal(inline_text(y, prob = 0.5, pattern = "{estimate} ({conf.low}, {conf.high})"), "5.0 (4.0, —)")
  expect_error(inline_text(x, time = 2, prob = 0.5), "one and only one of `time`, `prob`, and `column`")
  expect_error(inline_text(x), "one and only one")
  expect_error(inline_text(x, time = 3), "`time` argument must be one of 2, 6")
  expect_error(inline_text(y, prob = 0.25), "`prob` argument must be one of 0.5")
  expect_error(inline_text(x, time = 2, level = "c"), "`level` argument must be one of")
})

test_that("the header stats and the modifier functions work on survival tables", {
  x <- tbl_survfit(fit_grp, times = c(2, 6)) |> add_p() |> add_n()
  expect_snapshot(show_header_names(x))
  y <- x |>
    modify_header(stat_1 = "**{time} days**", all_stat_cols() ~ "**Day {time}**") |>
    bold_labels() |>
    bold_p(t = 0.05) |>
    modify_caption("Survival")
  h <- y$table_styling$header
  expect_equal(h$label[h$column %in% c("stat_1", "stat_2")], c("**Day 2**", "**Day 6**"))
  expect_equal(as.data.frame(y)[[1]], c("__Group__", "a", "b"))
  expect_equal(as.data.frame(y, col_labels = FALSE)$p.value[1], "__0.021__")
  z <- tbl_survfit(list(fit_all, fit_grp), times = 2) |> add_p() |> add_q() |> remove_row_type(type = "level")
  expect_equal(z$table_body$row_type, c("label", "label"))
  expect_true("q.value" %in% names(z$table_body))
  expect_snapshot(snap_lt(y))
})

test_that("tbl_survfit() recovers the variable from the strata when the formula is out of reach", {
  make_fit <- function() {
    f <- Surv(time, status) ~ grp
    survfit(f, data = df_surv)
  }
  x <- tbl_survfit(make_fit(), times = 2)
  ref <- tbl_survfit(fit_grp, times = 2)
  expect_equal(x$table_body$label, c("Group", "a", "b"))
  expect_equal(x$table_body$stat_1, ref$table_body$stat_1)
})

test_that("tbl_survfit() starts at the minimum observed time when times are negative", {
  neg <- df_surv
  neg$time[1] <- -1
  fit <- survfit(Surv(time, status) ~ 1, neg)
  expect_message(x <- tbl_survfit(fit, times = 2), "Negative times")
  s <- summary(survfit0(fit, -1), times = 2, extend = TRUE)
  expect_equal(
    x$table_body$stat_1[1],
    paste0(style_percent(s$surv), "% (", style_percent(s$lower), "%, ", style_percent(s$upper), "%)")
  )
})

test_that("add_p() names the Tarone-Ware test for rho = 1.5", {
  tw <- tbl_survfit(fit_grp, times = 2) |> add_p(test = "survdiff", test.args = list(rho = 1.5))
  expect_equal(tw$table_body$statistic[1], survdiff(Surv(time, status) ~ grp, df_surv, rho = 1.5)$chisq)
  expect_equal(finalize_styling(tw)$footnote_header$footnote[1], "Tarone-Ware test")
})

test_that("tbl_survfit() and its inline_text() reject unsupported input", {
  cox <- suppressWarnings(coxph(Surv(time, status) ~ grp, df_surv))
  expect_error(tbl_survfit(survfit(cox), times = 2), "Cox model")
  x <- tbl_survfit(fit_grp, times = c(2, 6))
  expect_error(inline_text(x, variable = grp, column = c(stat_1, stat_2)), "single column")
  d2 <- df_surv
  d2$sex <- rep(c("m", "f"), 4)
  two <- tbl_survfit(list(fit_grp, survfit(Surv(time, status) ~ sex, d2)), times = 2)
  expect_error(inline_text(two, variable = c(grp, sex), column = stat_1), "single variable")
})
