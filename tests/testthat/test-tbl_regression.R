# Expected values come from refitting each model in the test: raw numerics are
# compared to coef()/confint()/vcov() on the refit, and formatted strings are
# assembled from those numbers with the style_*() formatters, which
# test-style.R anchors to their documented rules (decisions/0016). Interval
# types per class are recorded in decisions/0010: lm uses confint(), glm the
# profile likelihood, coxph Wald limits from vcov().
skip_if_not_installed("gtsummary", "2.5.1")
skip_if_not_installed("survival")
gtrial <- gtsummary::trial
mod_logistic <- glm(response ~ age + stage, gtrial, family = binomial)
mod_lm <- lm(hp ~ am, data = mtcars)
df_tbl <- function(x, ...) as.data.frame(x, ...)
fmt_ci <- function(ci, fun = style_sigfig) unname(paste0(fun(ci[, 1]), ", ", fun(ci[, 2])))

# the logistic oracle, shared by several tests below; coefficients are
# age, stageT2, stageT3, stageT4
coefs_logistic <- coef(mod_logistic)[-1]
ci_logistic <- suppressMessages(confint(mod_logistic))[-1, , drop = FALSE]
p_logistic <- coef(summary(mod_logistic))[-1, "Pr(>|z|)"]
used_logistic <- gtrial[complete.cases(gtrial[c("response", "age", "stage")]), ]

test_that("tbl_regression() reports the logistic model's coefficients", {
  x <- tbl_regression(mod_logistic)
  expect_s3_class(x, c("tbl_regression", "ltsummary"), exact = TRUE)
  # raw numeric layer: the coefficient rows (age on its label row, then the
  # stage levels T2:T4) carry the refit's values exactly
  b <- x$table_body
  coef_rows <- !is.na(b$estimate)
  expect_equal(b$estimate[coef_rows], unname(coefs_logistic))
  expect_equal(b$conf.low[coef_rows], unname(ci_logistic[, 1]))
  expect_equal(b$conf.high[coef_rows], unname(ci_logistic[, 2]))
  expect_equal(b$p.value[coef_rows], unname(p_logistic))
  # string layer: the display routes those numbers through the default
  # formatters; "0.02" / "0.00, 0.04" / "0.091" for age, and so on
  est_str <- unname(style_sigfig(coefs_logistic))
  ci_str <- fmt_ci(ci_logistic)
  p_str <- unname(style_pvalue(p_logistic))
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Characteristic**` = c("Age", "T Stage", "T1", "T2", "T3", "T4"),
      `**log(OR)**` = c(est_str[1], NA, NA, est_str[2:4]),
      `**95% CI**` = c(ci_str[1], NA, NA, ci_str[2:4]),
      `**p-value**` = c(p_str[1], NA, NA, p_str[2:4]),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  expect_equal(cols_to_show(x), c("label", "estimate", "conf.low", "p.value"))
  expect_equal(x$N, nrow(used_logistic)) # 183
  expect_equal(x$N_event, sum(used_logistic$response)) # 58
  expect_equal(x$table_body$N_obs[1], nrow(used_logistic))
  expect_equal(x$table_body$coefficients_label[1], "log(OR)")
  expect_equal(names(x$call_list), "tbl_regression")
  expect_identical(x$inputs$x, mod_logistic)
  expect_snapshot(snap_body(x))
  expect_snapshot(show_header_names(x))
})

test_that("exponentiate changes the header, abbreviation and formatting", {
  x <- tbl_regression(mod_logistic, exponentiate = TRUE, estimate_fun = label_style_ratio(digits = 1))
  # the stored numerics are the exponentiated oracle values
  b <- x$table_body
  coef_rows <- !is.na(b$estimate)
  expect_equal(b$estimate[coef_rows], unname(exp(coefs_logistic)))
  expect_equal(b$conf.low[coef_rows], unname(exp(ci_logistic[, 1])))
  expect_equal(b$conf.high[coef_rows], unname(exp(ci_logistic[, 2])))
  # "1.0", "0.6", "0.9", "0.8" and their intervals; p-values are untouched
  r1 <- label_style_ratio(digits = 1)
  est_str <- unname(r1(exp(coefs_logistic)))
  ci_str <- fmt_ci(exp(ci_logistic), r1)
  p_str <- unname(style_pvalue(p_logistic))
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Characteristic**` = c("Age", "T Stage", "T1", "T2", "T3", "T4"),
      `**OR**` = c(est_str[1], NA, NA, est_str[2:4]),
      `**95% CI**` = c(ci_str[1], NA, NA, ci_str[2:4]),
      `**p-value**` = c(p_str[1], NA, NA, p_str[2:4]),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  f <- finalize_styling(x)
  expect_equal(f$abbreviation$abbreviation, c("CI = Confidence Interval", "OR = Odds Ratio"))
  # the reference row shows an em dash in the rendered table only
  expect_equal(f$fmt_missing$symbol, c("—", "—"))
  expect_equal(f$fmt_missing$column, c("estimate", "conf.low"))
  expect_equal(as_lt(x)$data$estimate[3], "—")
  expect_equal(as_lt(x)$data$conf.low[3], "—")
  expect_equal(as_lt(x)$data$p.value[3], "")
  expect_snapshot(snap_lt(x))
})

test_that("Poisson, linear and Cox models get their own headers", {
  mod_poisson <- glm(count ~ age + trt, transform(gtrial, count = seq_len(200) %% 10), family = poisson)
  coefs_p <- coef(mod_poisson)[-1] # age, trtDrug B
  ci_p <- suppressMessages(confint(mod_poisson))[-1, , drop = FALSE]
  p_p <- coef(summary(mod_poisson))[-1, "Pr(>|z|)"]
  r1 <- label_style_ratio(digits = 1)
  x <- tbl_regression(mod_poisson, show_single_row = "trt", estimate_fun = r1)
  # "0.0" / "0.0", "0.0, 0.0" / "-0.1, 0.2", "0.6" / "0.7"
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Characteristic**` = c("Age", "Chemotherapy Treatment"),
      `**log(IRR)**` = unname(r1(coefs_p)),
      `**95% CI**` = fmt_ci(ci_p, r1),
      `**p-value**` = unname(style_pvalue(p_p)),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  y <- tbl_regression(mod_poisson, exponentiate = TRUE, show_single_row = "trt", estimate_fun = r1)
  expect_equal(names(df_tbl(y))[2], "**IRR**")
  expect_equal(df_tbl(y)[[3]], fmt_ci(exp(ci_p), r1)) # "1.0, 1.0", "0.9, 1.2"
  # hand-formatted anchor that uses no package formatter: the coefficient is
  # the group-mean difference mean(hp | am = 1) - mean(hp | am = 0)
  # = 126.85 - 160.26 = -33.42, whole numbers at |x| >= 10 -> "-33"; the t
  # interval is -33.42 -/+ qt(.975, 30) * 24.13 = (-82.7, 15.9) -> "-83, 16";
  # p = 0.18 -> "0.2"
  expect_equal(
    unname(coef(mod_lm)["am"]),
    mean(mtcars$hp[mtcars$am == 1]) - mean(mtcars$hp[mtcars$am == 0])
  )
  expect_equal(tbl_regression(mod_lm)$table_body$conf.low[1], unname(confint(mod_lm)["am", 1]))
  expect_equal(
    df_tbl(tbl_regression(mod_lm)),
    data.frame(`**Characteristic**` = "am", `**Beta**` = "-33", `**95% CI**` = "-83, 16", `**p-value**` = "0.2",
               check.names = FALSE, stringsAsFactors = FALSE)
  )
  expect_equal(names(df_tbl(tbl_regression(mod_lm, exponentiate = TRUE)))[2], "**exp(Beta)**")
  cox <- survival::coxph(survival::Surv(ttdeath, death) ~ age + grade, gtrial)
  z <- tbl_regression(cox, exponentiate = TRUE)
  # Wald limits from vcov(), as broom reports for coxph (decisions/0010)
  se_cox <- sqrt(diag(vcov(cox)))
  hr <- exp(coef(cox))
  hr_low <- exp(coef(cox) - qnorm(0.975) * se_cox)
  hr_high <- exp(coef(cox) + qnorm(0.975) * se_cox)
  p_cox <- coef(summary(cox))[, "Pr(>|z|)"]
  b <- z$table_body
  coef_rows <- !is.na(b$estimate)
  expect_equal(b$estimate[coef_rows], unname(hr))
  expect_equal(b$conf.low[coef_rows], unname(hr_low))
  expect_equal(b$conf.high[coef_rows], unname(hr_high))
  # "1.01" / "1.20" / "1.80" and their intervals under ratio formatting
  est_str <- unname(style_ratio(hr))
  ci_str <- unname(paste0(style_ratio(hr_low), ", ", style_ratio(hr_high)))
  p_str <- unname(style_pvalue(p_cox))
  expect_equal(
    df_tbl(z),
    data.frame(
      `**Characteristic**` = c("Age", "Grade", "I", "II", "III"),
      `**HR**` = c(est_str[1], NA, NA, est_str[2:3]),
      `**95% CI**` = c(ci_str[1], NA, NA, ci_str[2:3]),
      `**p-value**` = c(p_str[1], NA, NA, p_str[2:3]),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  used_cox <- gtrial[complete.cases(gtrial[c("ttdeath", "death", "age", "grade")]), ]
  expect_equal(z$N, nrow(used_cox)) # 189
  expect_equal(z$N_event, sum(used_cox$death)) # 103
  expect_equal(finalize_styling(z)$abbreviation$abbreviation, c("CI = Confidence Interval", "HR = Hazard Ratio"))
  expect_snapshot(snap_body(z))
})

test_that("interactions are labelled by their parts", {
  m <- lm(age ~ trt * grade * response, data = gtrial)
  x <- tbl_regression(m, label = list(trt = "Tx"))
  df <- df_tbl(x)
  expect_equal(
    df[[1]],
    c("Tx", "Drug A", "Drug B", "Grade", "I", "II", "III", "Tumor Response", "Tx * Grade", "Drug B * II",
      "Drug B * III", "Tx * Tumor Response", "Drug B * Tumor Response", "Grade * Tumor Response",
      "II * Tumor Response", "III * Tumor Response", "Tx * Grade * Tumor Response",
      "Drug B * II * Tumor Response", "Drug B * III * Tumor Response")
  )
  # the coefficient rows carry the refit's terms in model order
  b <- x$table_body
  coef_rows <- !is.na(b$estimate)
  expect_equal(b$estimate[coef_rows], unname(coef(m)[-1]))
  expect_equal(b$conf.low[coef_rows], unname(confint(m)[-1, 1]))
  expect_equal(b$p.value[coef_rows], unname(coef(summary(m))[-1, "Pr(>|t|)"]))
  # display checks assembled from the oracle; label and reference rows are NA
  est_str <- unname(style_sigfig(coef(m)[-1]))
  expect_equal(
    df[[2]],
    c(NA, NA, est_str[1], NA, NA, est_str[2], est_str[3], est_str[4], NA, est_str[5],
      est_str[6], NA, est_str[7], NA, est_str[8], est_str[9], NA, est_str[10], est_str[11])
  )
  ci_str <- fmt_ci(confint(m)[-1, , drop = FALSE])
  expect_equal(df[[3]][c(3, 10, 19)], ci_str[c(1, 5, 11)])
  p_str <- unname(style_pvalue(coef(summary(m))[-1, "Pr(>|t|)"]))
  expect_equal(df[[4]][c(3, 6, 16)], p_str[c(1, 2, 9)])
  expect_equal(x$table_body$var_type[x$table_body$variable == "trt:grade"], rep("interaction", 3))
  expect_snapshot(snap_body(x))
})

test_that("intercept, reference estimates, conf.int and conf.level are honoured", {
  m_marker <- lm(age ~ marker, gtrial)
  x <- tbl_regression(m_marker, intercept = TRUE)
  expect_equal(x$table_body$estimate, unname(coef(m_marker)))
  # "47" / "-0.05", "44, 50" / "-2.5, 2.4", "<0.001" / ">0.9"
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Characteristic**` = c("(Intercept)", "Marker Level (ng/mL)"),
      `**Beta**` = unname(style_sigfig(coef(m_marker))),
      `**95% CI**` = fmt_ci(confint(m_marker)),
      `**p-value**` = unname(style_pvalue(coef(summary(m_marker))[, "Pr(>|t|)"])),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  g <- glm(response ~ trt, gtrial, family = binomial())
  y <- tbl_regression(g, add_estimate_to_reference_rows = TRUE, exponentiate = TRUE)
  # the reference row gets exp(0) = 1 -> "1.00" with no interval or p-value;
  # Drug B is "1.21", "0.66, 2.24", "0.5"
  or_b <- unname(exp(coef(g)["trtDrug B"]))
  ci_b <- unname(exp(suppressMessages(confint(g))["trtDrug B", ]))
  p_b <- unname(coef(summary(g))["trtDrug B", "Pr(>|z|)"])
  expect_equal(y$table_body$estimate[y$table_body$row_type == "level"], c(1, or_b))
  expect_equal(
    df_tbl(y),
    data.frame(
      `**Characteristic**` = c("Chemotherapy Treatment", "Drug A", "Drug B"),
      `**OR**` = c(NA, style_ratio(1), style_ratio(or_b)),
      `**95% CI**` = c(NA, NA, paste0(style_ratio(ci_b[1]), ", ", style_ratio(ci_b[2]))),
      `**p-value**` = c(NA, NA, style_pvalue(p_b)),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  no_ci <- tbl_regression(m_marker, conf.int = FALSE)
  expect_equal(names(df_tbl(no_ci, col_labels = FALSE)), c("label", "estimate", "p.value"))
  expect_false(any(c("conf.low", "conf.high") %in% names(no_ci$table_body)))
  expect_equal(nrow(finalize_styling(no_ci)$abbreviation), 0L)
  h <- tbl_regression(m_marker, conf.level = 0.8)
  expect_equal(h$table_styling$header$label[h$table_styling$header$column == "conf.low"], "**80% CI**")
  # the level is passed through to the interval computation
  expect_equal(h$table_body$conf.low[1], unname(confint(m_marker, level = 0.8)["marker", 1]))
  expect_equal(h$table_body$conf.high[1], unname(confint(m_marker, level = 0.8)["marker", 2]))
  expect_equal(df_tbl(tbl_regression(lm(mpg ~ cyl + am, mtcars), include = am))[[1]], "am")
  single <- tbl_regression(lm(age ~ trt + marker, gtrial), show_single_row = trt)
  expect_equal(df_tbl(single)[[1]], c("Chemotherapy Treatment", "Marker Level (ng/mL)"))
  expect_equal(nrow(single$table_body), 2L)
})

test_that("labels, include and show_single_row accept the selector syntax", {
  m <- glm(response ~ age + grade + trt, gtrial, family = binomial)
  x <- tbl_regression(m, label = list(age ~ "Age, years", all_categorical() ~ "Cat"), include = c(trt, age))
  expect_equal(df_tbl(x)[[1]], c("Cat", "Drug A", "Drug B", "Age, years"))
  expect_equal(x$inputs$include, c("trt", "age"))
  y <- tbl_regression(m, show_single_row = all_dichotomous(), include = all_categorical())
  expect_equal(df_tbl(y)[[1]], c("Grade", "I", "II", "III", "Chemotherapy Treatment"))
  z <- tbl_regression(lm(age ~ trt * marker, gtrial), include = all_interaction())
  expect_equal(df_tbl(z)[[1]], c("Chemotherapy Treatment * Marker Level (ng/mL)", "Drug B * Marker Level (ng/mL)"))
  w <- tbl_regression(lm(age ~ trt * marker, gtrial), include = -all_interaction(), label = all_contrasts("treatment") ~ "Arm")
  expect_equal(df_tbl(w)[[1]], c("Arm", "Drug A", "Drug B", "Marker Level (ng/mL)"))
  expect_equal(df_tbl(tbl_regression(lm(age ~ marker, gtrial), intercept = TRUE, include = all_intercepts()))[[1]], "(Intercept)")
})

test_that("the modifiers work on regression tables", {
  x <- tbl_regression(mod_logistic, exponentiate = TRUE) |>
    bold_labels() |>
    italicize_levels() |>
    bold_p(t = 0.1) |>
    modify_header(estimate = "**Odds ratio**") |>
    remove_row_type(type = "reference")
  df <- df_tbl(x)
  expect_equal(df[[1]], c("__Age__", "__T Stage__", "_T2_", "_T3_", "_T4_"))
  expect_equal(names(df)[2], "**Odds ratio**")
  # only age (p = 0.091) falls under bold_p(t = 0.1)
  p_str <- unname(style_pvalue(p_logistic))
  expect_equal(df[[4]], c(paste0("__", p_str[1], "__"), NA, p_str[2:4]))
  expect_equal(
    add_n(tbl_regression(mod_logistic))$table_body$stat_n[1:3],
    c(nrow(used_logistic), nrow(used_logistic), NA)
  )
  # level rows count the observations at each level; continuous label rows keep the model N
  expect_equal(
    add_n(tbl_regression(mod_logistic), location = "level")$table_body$stat_n[1:3],
    c(nrow(used_logistic), NA, sum(used_logistic$stage == "T1"))
  )
  # "1.02 (95% CI 1.00, 1.04; p=0.091)", assembled from the exponentiated oracle
  expect_equal(
    inline_text(tbl_regression(mod_logistic, exponentiate = TRUE), variable = age),
    paste0(
      style_ratio(exp(coefs_logistic[["age"]])), " (95% CI ",
      style_ratio(exp(ci_logistic["age", 1])), ", ", style_ratio(exp(ci_logistic["age", 2])),
      "; ", style_pvalue(p_logistic[["age"]], prepend_p = TRUE), ")"
    )
  )
})

test_that("tidy_fun and unsupported models are handled", {
  custom <- function(x, conf.int, conf.level, exponentiate) {
    data.frame(term = names(coef(x)), estimate = unname(coef(x)), p.value = 0.5)
  }
  x <- tbl_regression(lm(age ~ marker, gtrial), tidy_fun = custom)
  expect_equal(df_tbl(x, col_labels = FALSE)$estimate, "-0.05")
  expect_equal(df_tbl(x, col_labels = FALSE)$p.value, "0.5")
  # columns the tidier does not return are not in the table
  expect_equal(cols_to_show(x), c("label", "estimate", "p.value"))
  expect_false("conf.low" %in% names(x$table_body))
  expect_identical(x$inputs$tidy_fun, custom)
  skip_if_not_installed("broom")
  # a class without a built-in tidier goes through broom::tidy()
  nls_fit <- nls(mpg ~ a + b * wt, mtcars, start = list(a = 30, b = -5))
  y <- tbl_regression(nls_fit)
  expect_equal(y$table_body$variable, c("a", "b"))
  expect_equal(y$table_body$var_type, c("unknown", "unknown"))
  expect_equal(df_tbl(y, col_labels = FALSE)$estimate, unname(style_sigfig(coef(nls_fit))))
  expect_equal(df_tbl(y, col_labels = FALSE)$p.value, c("<0.001", "<0.001"))
  expect_equal(y$N, 32)
})

test_that("tbl_regression() validates its input", {
  expect_snapshot(tbl_regression(), error = TRUE)
  expect_snapshot(tbl_regression(mod_lm, exponentiate = "yes"), error = TRUE)
  expect_snapshot(tbl_regression(mod_lm, conf.level = 95), error = TRUE)
  expect_snapshot(tbl_regression(mod_lm, estimate_fun = "style_sigfig"), error = TRUE)
  expect_snapshot(tbl_regression(mod_lm, tidy_fun = "broom::tidy"), error = TRUE)
  expect_snapshot(tbl_regression(mod_lm, include = nope), error = TRUE)
  expect_snapshot(tbl_regression(mod_lm, label = list(am ~ 1)), error = TRUE)
  expect_snapshot(tbl_regression(mod_logistic, show_single_row = stage), error = TRUE)
  expect_snapshot(tbl_regression(mod_lm, intercept = NA), error = TRUE)
})
