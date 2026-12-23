# Expected values come from refitting each univariable model in the test:
# per-model Ns are complete-case counts, raw numerics compare to
# coef()/confint()/vcov() on the refit, and the strings are assembled with the
# style_*() formatters that test-style.R anchors to their documented rules
# (decisions/0016, decisions/0010).
skip_if_not_installed("gtsummary", "2.7.0")
skip_if_not_installed("survival")
gtrial <- gtsummary::trial
df_tbl <- function(x, ...) as.data.frame(x, ...)
fmt_ci <- function(ci, fun = style_sigfig) unname(paste0(fun(ci[, 1]), ", ", fun(ci[, 2])))

test_that("tbl_uvregression(x =) fits one model per outcome", {
  x <- tbl_uvregression(gtrial, x = trt, include = c(marker, age), show_single_row = trt, method = lm)
  expect_s3_class(x, c("tbl_uvregression", "ltsummary"), exact = TRUE)
  m_marker <- lm(marker ~ trt, gtrial)
  m_age <- lm(age ~ trt, gtrial)
  n_marker <- sum(complete.cases(gtrial[c("marker", "trt")])) # 190
  n_age <- sum(complete.cases(gtrial[c("age", "trt")])) # 189
  # raw layer: each stacked row carries its own model's trt coefficient
  expect_equal(x$table_body$estimate, unname(c(coef(m_marker)[2], coef(m_age)[2])))
  expect_equal(x$table_body$conf.low, unname(c(confint(m_marker)[2, 1], confint(m_age)[2, 1])))
  # "-0.20" / "0.44", "-0.44, 0.05" / "-3.7, 4.6", "0.12" / "0.8"
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Outcome**` = c("Marker Level (ng/mL)", "Age"),
      `**N**` = style_number(c(n_marker, n_age)),
      `**Beta**` = unname(style_sigfig(c(coef(m_marker)[2], coef(m_age)[2]))),
      `**95% CI**` = c(fmt_ci(confint(m_marker)[2, , drop = FALSE]), fmt_ci(confint(m_age)[2, , drop = FALSE])),
      `**p-value**` = unname(style_pvalue(c(coef(summary(m_marker))[2, 4], coef(summary(m_age))[2, 4]))),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  expect_equal(names(x$tbls), c("marker", "age"))
  expect_s3_class(x$tbls$age, "tbl_regression")
  # built on the stacking core: a hidden id column leads the body
  expect_equal(names(x$table_body)[1], "tbl_id1")
  expect_equal(x$table_body$tbl_id1, 1:2)
  expect_true(x$table_styling$header$hide[x$table_styling$header$column == "tbl_id1"])
  expect_equal(x$table_body$variable, c("marker", "age"))
  expect_true(all(is.na(x$table_body$var_type)))
  expect_equal(x$inputs$x, "trt")
  expect_null(x$inputs$y)
  expect_equal(names(x$call_list), "tbl_uvregression")
  expect_snapshot(snap_body(x))
})

test_that("tbl_uvregression(y =) fits one model per predictor", {
  x <- tbl_uvregression(gtrial, y = age, include = c(marker, grade), method = lm)
  m_marker <- lm(age ~ marker, gtrial)
  m_grade <- lm(age ~ grade, gtrial)
  n_marker <- sum(complete.cases(gtrial[c("age", "marker")])) # 179
  n_grade <- sum(complete.cases(gtrial[c("age", "grade")])) # 189
  grade_terms <- c("gradeII", "gradeIII")
  # "-0.05" then the grade contrasts "1.4" / "2.0"
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Characteristic**` = c("Marker Level (ng/mL)", "Grade", "I", "II", "III"),
      `**N**` = c(style_number(c(n_marker, n_grade)), NA, NA, NA),
      `**Beta**` = c(unname(style_sigfig(coef(m_marker)[2])), NA, NA, unname(style_sigfig(coef(m_grade)[grade_terms]))),
      `**95% CI**` = c(fmt_ci(confint(m_marker)[2, , drop = FALSE]), NA, NA, fmt_ci(confint(m_grade)[grade_terms, ])),
      `**p-value**` = c(unname(style_pvalue(coef(summary(m_marker))[2, 4])), NA, NA,
                        unname(style_pvalue(coef(summary(m_grade))[grade_terms, 4]))),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  expect_equal(x$table_body$var_type, c("continuous", rep("categorical", 4)))
  expect_equal(x$inputs$y, "age")
  expect_equal(df_tbl(x, col_labels = FALSE)$stat_n, c(style_number(c(n_marker, n_grade)), NA, NA, NA))
  hidden <- tbl_uvregression(gtrial, y = age, include = c(marker, grade), method = lm, hide_n = TRUE)
  expect_false("stat_n" %in% names(hidden$table_body))
  expect_equal(cols_to_show(hidden), c("label", "estimate", "conf.low", "p.value"))
})

test_that("method, method.args, formula and the formatting arguments are passed on", {
  x <- tbl_uvregression(gtrial, y = response, include = trt, method = glm, method.args = list(family = binomial), conf.int = FALSE)
  g_trt <- glm(response ~ trt, gtrial, family = binomial)
  # "0.19", "0.5" on 193 complete cases
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Characteristic**` = c("Chemotherapy Treatment", "Drug A", "Drug B"),
      `**N**` = c(style_number(sum(complete.cases(gtrial[c("response", "trt")]))), NA, NA),
      `**log(OR)**` = c(NA, NA, unname(style_sigfig(coef(g_trt)[2]))),
      `**p-value**` = c(NA, NA, unname(style_pvalue(coef(summary(g_trt))[2, 4]))),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  m_marker <- lm(age ~ marker, gtrial)
  m_trt <- lm(age ~ trt, gtrial)
  s4 <- label_style_sigfig(digits = 4)
  y <- tbl_uvregression(gtrial, y = age, method = "lm", include = c(marker, trt), estimate_fun = s4)
  # estimate_fun formats the estimate and both interval limits: "-0.0545",
  # "-2.533, 2.424" and "0.4380", "-3.683, 4.559"
  expect_equal(
    df_tbl(y, col_labels = FALSE),
    data.frame(
      label = c("Marker Level (ng/mL)", "Chemotherapy Treatment", "Drug A", "Drug B"),
      stat_n = c(style_number(c(
        sum(complete.cases(gtrial[c("age", "marker")])),
        sum(complete.cases(gtrial[c("age", "trt")]))
      )), NA, NA),
      estimate = c(unname(s4(coef(m_marker)[2])), NA, NA, unname(s4(coef(m_trt)[2]))),
      conf.low = c(fmt_ci(confint(m_marker)[2, , drop = FALSE], s4), NA, NA, fmt_ci(confint(m_trt)[2, , drop = FALSE], s4)),
      p.value = c(unname(style_pvalue(coef(summary(m_marker))[2, 4])), NA, NA,
                  unname(style_pvalue(coef(summary(m_trt))[2, 4]))),
      stringsAsFactors = FALSE
    )
  )
  z <- tbl_uvregression(gtrial, y = age, method = lm, include = c(marker, trt), pvalue_fun = label_style_pvalue(digits = 3))
  # "0.965" and "0.834"
  expect_equal(
    df_tbl(z, col_labels = FALSE)$p.value,
    c(style_pvalue(coef(summary(m_marker))[2, 4], digits = 3), NA, NA, style_pvalue(coef(summary(m_trt))[2, 4], digits = 3))
  )
  cox <- tbl_uvregression(gtrial, y = "survival::Surv(ttdeath, death)", include = c(age, marker), method = survival::coxph, exponentiate = TRUE)
  cox_age <- survival::coxph(survival::Surv(ttdeath, death) ~ age, gtrial)
  cox_marker <- survival::coxph(survival::Surv(ttdeath, death) ~ marker, gtrial)
  # Wald limits from vcov(), as broom reports for coxph (decisions/0010):
  # "1.01" (0.99, 1.02) and "0.91" (0.72, 1.15)
  hr <- exp(c(coef(cox_age), coef(cox_marker)))
  se <- c(sqrt(diag(vcov(cox_age))), sqrt(diag(vcov(cox_marker))))
  expect_equal(
    df_tbl(cox),
    data.frame(
      `**Characteristic**` = c("Age", "Marker Level (ng/mL)"),
      `**N**` = style_number(c(
        sum(complete.cases(gtrial[c("ttdeath", "death", "age")])),
        sum(complete.cases(gtrial[c("ttdeath", "death", "marker")]))
      )),
      `**HR**` = unname(style_ratio(hr)),
      `**95% CI**` = unname(paste0(
        style_ratio(exp(log(hr) - qnorm(0.975) * se)), ", ",
        style_ratio(exp(log(hr) + qnorm(0.975) * se))
      )),
      `**p-value**` = unname(style_pvalue(c(
        coef(summary(cox_age))[, "Pr(>|z|)"], coef(summary(cox_marker))[, "Pr(>|z|)"]
      ))),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  expect_equal(df_tbl(tbl_uvregression(gtrial, y = survival::Surv(ttdeath, death), include = age, method = survival::coxph))[[1]], "Age")
  adjusted <- tbl_uvregression(gtrial, y = age, include = c(marker, grade, trt), method = lm, formula = "{y} ~ {x} + trt")
  expect_equal(names(adjusted$tbls), c("marker", "grade"))
  expect_equal(df_tbl(adjusted)[[1]], c("Marker Level (ng/mL)", "Grade", "I", "II", "III"))
  expect_equal(deparse1(adjusted$tbls$marker$inputs$x$call$formula), "age ~ marker + trt")
})

test_that("labels, non-syntactic names and selectors work", {
  x <- tbl_uvregression(gtrial, y = age, include = c(marker, trt), method = lm, label = list(marker ~ "Marker", trt = "Arm"))
  expect_equal(df_tbl(x)[[1]], c("Marker", "Arm", "Drug A", "Drug B"))
  d <- mtcars[c("mpg", "hp")]
  names(d)[1] <- "M P G"
  m_y <- lm(hp ~ `M P G`, d)
  # "-8.8", "-12, -6.2", "<0.001" on all 32 rows
  expect_equal(
    df_tbl(tbl_uvregression(d, y = hp, method = lm)),
    data.frame(
      `**Characteristic**` = "M P G", `**N**` = style_number(nrow(d)),
      `**Beta**` = unname(style_sigfig(coef(m_y)[2])),
      `**95% CI**` = fmt_ci(confint(m_y)[2, , drop = FALSE]),
      `**p-value**` = unname(style_pvalue(coef(summary(m_y))[2, 4])),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  m_x <- lm(`M P G` ~ hp, d)
  # "-0.07", "-0.09, -0.05", "<0.001"
  expect_equal(
    df_tbl(tbl_uvregression(d, x = hp, method = lm)),
    data.frame(
      `**Outcome**` = "M P G", `**N**` = style_number(nrow(d)),
      `**Beta**` = unname(style_sigfig(coef(m_x)[2])),
      `**95% CI**` = fmt_ci(confint(m_x)[2, , drop = FALSE]),
      `**p-value**` = unname(style_pvalue(coef(summary(m_x))[2, 4])),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  y <- tbl_uvregression(gtrial, y = age, include = all_continuous(), method = lm)
  expect_equal(names(y$tbls), c("marker", "ttdeath"))
  vars <- c("grade", "trt")
  expect_equal(names(tbl_uvregression(gtrial, y = age, include = all_of(vars), method = lm)$tbls), vars)
})

test_that("the add_* functions and inline_text() work on the stacked table", {
  x <- tbl_uvregression(gtrial, y = response, include = c(age, grade), method = glm, method.args = list(family = binomial), exponentiate = TRUE)
  # "1.10 (95% CI 0.52, 2.29; p=0.8)", assembled from the grade model's
  # exponentiated profile-likelihood oracle
  g_grade <- glm(response ~ grade, gtrial, family = binomial)
  ci_g3 <- suppressMessages(confint(g_grade))["gradeIII", ]
  expect_equal(
    inline_text(x, variable = grade, level = "III"),
    paste0(
      style_ratio(exp(coef(g_grade)[["gradeIII"]])), " (95% CI ",
      style_ratio(exp(ci_g3[[1]])), ", ", style_ratio(exp(ci_g3[[2]])), "; ",
      style_pvalue(coef(summary(g_grade))["gradeIII", 4], prepend_p = TRUE), ")"
    )
  )
  g_age <- glm(response ~ age, gtrial, family = binomial)
  expect_equal(inline_text(x, variable = age, pattern = "{estimate}"), style_ratio(exp(coef(g_age)[["age"]]))) # "1.02"
  ev <- add_nevent(x)
  # events per model: responders among each model's complete cases (58, 61)
  n_ev <- c(
    sum(gtrial$response[complete.cases(gtrial[c("response", "age")])]),
    sum(gtrial$response[complete.cases(gtrial[c("response", "grade")])])
  )
  expect_equal(df_tbl(ev, col_labels = FALSE)$stat_nevent, c(style_number(n_ev), NA, NA, NA))
  g <- add_global_p(tbl_uvregression(gtrial, y = marker, include = c(age, grade), method = lm))
  m_age <- lm(marker ~ age, gtrial)
  m_grade <- lm(marker ~ grade, gtrial)
  grade_terms <- c("gradeII", "gradeIII")
  # the global grade p-value is the F test of the single term ("0.025")
  p_grade <- drop1(m_grade, test = "F")[["Pr(>F)"]][2]
  expect_equal(
    df_tbl(g),
    data.frame(
      `**Characteristic**` = c("Age", "Grade", "I", "II", "III"),
      `**N**` = c(style_number(c(
        sum(complete.cases(gtrial[c("marker", "age")])),
        sum(complete.cases(gtrial[c("marker", "grade")]))
      )), NA, NA, NA),
      `**Beta**` = c(unname(style_sigfig(coef(m_age)[2])), NA, NA, unname(style_sigfig(coef(m_grade)[grade_terms]))),
      `**95% CI**` = c(fmt_ci(confint(m_age)[2, , drop = FALSE]), NA, NA, fmt_ci(confint(m_grade)[grade_terms, ])),
      `**p-value**` = c(unname(style_pvalue(coef(summary(m_age))[2, 4])), style_pvalue(p_grade), NA, NA, NA),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  b <- bold_labels(x) |> add_q() |> sort_p()
  expect_equal(df_tbl(b, col_labels = FALSE)$label[1], "__Age__")
  expect_true("q.value" %in% names(b$table_body))
})

test_that("tbl_uvregression() validates its input", {
  expect_snapshot(tbl_uvregression(gtrial, method = lm), error = TRUE)
  expect_snapshot(tbl_uvregression(gtrial, x = trt, y = age, method = lm), error = TRUE)
  expect_snapshot(tbl_uvregression(gtrial, y = age), error = TRUE)
  expect_snapshot(tbl_uvregression(gtrial, y = age, method = lm, formula = "{y} ~ {x} + {x}"), error = TRUE)
  expect_snapshot(tbl_uvregression(gtrial, y = age, method = lm, formula = "{x} ~ {y}"), error = TRUE)
  expect_snapshot(tbl_uvregression(gtrial, y = age, method = lm, formula = "{y} + {x}"), error = TRUE)
  expect_snapshot(tbl_uvregression(gtrial, y = age, include = age, method = lm), error = TRUE)
  expect_snapshot(tbl_uvregression(gtrial, y = nope, include = age, method = lm), error = TRUE)
  expect_snapshot(tbl_uvregression(gtrial, y = age, include = c(marker, trt), method = lm, method.args = list(1)), error = TRUE)
  expect_snapshot(tbl_uvregression(gtrial, y = age, include = trt, method = function(formula, data, ...) stop("boom")), error = TRUE)
  expect_snapshot(tbl_uvregression(gtrial, y = age, include = trt, method = lm, hide_n = "no"), error = TRUE)
  expect_snapshot(tbl_uvregression(gtrial, y = age, include = c(marker, trt), method = lm, label = list(trt ~ 1)), error = TRUE)
  expect_snapshot(add_global_p(tbl_uvregression(gtrial, x = trt, include = c(marker, age), method = lm)), error = TRUE)
})

test_that("tbl_uvregression() reports formula, model and argument problems", {
  expect_error(tbl_uvregression(method = lm, y = age), "`data` argument cannot be missing")
  expect_error(
    tbl_uvregression(trial, method = lm, y = age, include = marker, formula = "{y} ~ {x} +"),
    "constructing the formula"
  )
  expect_error(
    tbl_uvregression(trial, method = lm, y = age, include = marker, tidy_fun = function(...) stop("bad tidier")),
    "running `tbl_regression()`", fixed = TRUE
  )
  expect_error(tbl_uvregression(trial, method = lm, y = 1, include = marker), "must be a column name or a string")
})
