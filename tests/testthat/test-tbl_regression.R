# Known answers are the strings gtsummary 2.5.1 produces for the same models
# on its own trial data (tests/testthat/_snaps/tbl_regression.md of the
# gtsummary source); the tests below build the tables on gtsummary::trial so
# those strings apply verbatim.
skip_if_not_installed("gtsummary", "2.5.1")
skip_if_not_installed("survival")
gtrial <- gtsummary::trial
mod_logistic <- glm(response ~ age + stage, gtrial, family = binomial)
mod_lm <- lm(hp ~ am, data = mtcars)
df_tbl <- function(x, ...) as.data.frame(x, ...)

test_that("tbl_regression() reproduces gtsummary's logistic regression table", {
  x <- tbl_regression(mod_logistic)
  expect_s3_class(x, c("tbl_regression", "ltsummary"), exact = TRUE)
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Characteristic**` = c("Age", "T Stage", "T1", "T2", "T3", "T4"),
      `**log(OR)**` = c("0.02", NA, NA, "-0.54", "-0.06", "-0.23"),
      `**95% CI**` = c("0.00, 0.04", NA, NA, "-1.4, 0.31", "-0.95, 0.82", "-1.1, 0.64"),
      `**p-value**` = c("0.091", NA, NA, "0.2", "0.9", "0.6"),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  expect_equal(cols_to_show(x), c("label", "estimate", "conf.low", "p.value"))
  expect_equal(x$N, 183)
  expect_equal(x$N_event, 58)
  expect_equal(x$table_body$N_obs[1], 183)
  expect_equal(x$table_body$coefficients_label[1], "log(OR)")
  expect_equal(names(x$call_list), "tbl_regression")
  expect_identical(x$inputs$x, mod_logistic)
  expect_snapshot(snap_body(x))
  expect_snapshot(show_header_names(x))
})

test_that("exponentiate changes the header, abbreviation and formatting", {
  x <- tbl_regression(mod_logistic, exponentiate = TRUE, estimate_fun = label_style_ratio(digits = 1))
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Characteristic**` = c("Age", "T Stage", "T1", "T2", "T3", "T4"),
      `**OR**` = c("1.0", NA, NA, "0.6", "0.9", "0.8"),
      `**95% CI**` = c("1.0, 1.0", NA, NA, "0.2, 1.4", "0.4, 2.3", "0.3, 1.9"),
      `**p-value**` = c("0.091", NA, NA, "0.2", "0.9", "0.6"),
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
  x <- tbl_regression(mod_poisson, show_single_row = "trt", estimate_fun = label_style_ratio(digits = 1))
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Characteristic**` = c("Age", "Chemotherapy Treatment"),
      `**log(IRR)**` = c("0.0", "0.0"), `**95% CI**` = c("0.0, 0.0", "-0.1, 0.2"), `**p-value**` = c("0.6", "0.7"),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  y <- tbl_regression(mod_poisson, exponentiate = TRUE, show_single_row = "trt", estimate_fun = label_style_ratio(digits = 1))
  expect_equal(names(df_tbl(y))[2], "**IRR**")
  expect_equal(df_tbl(y)[[3]], c("1.0, 1.0", "0.9, 1.2"))
  expect_equal(
    df_tbl(tbl_regression(mod_lm)),
    data.frame(`**Characteristic**` = "am", `**Beta**` = "-33", `**95% CI**` = "-83, 16", `**p-value**` = "0.2",
               check.names = FALSE, stringsAsFactors = FALSE)
  )
  expect_equal(names(df_tbl(tbl_regression(mod_lm, exponentiate = TRUE)))[2], "**exp(Beta)**")
  cox <- survival::coxph(survival::Surv(ttdeath, death) ~ age + grade, gtrial)
  z <- tbl_regression(cox, exponentiate = TRUE)
  expect_equal(
    df_tbl(z),
    data.frame(
      `**Characteristic**` = c("Age", "Grade", "I", "II", "III"),
      `**HR**` = c("1.01", NA, NA, "1.20", "1.80"),
      `**95% CI**` = c("0.99, 1.02", NA, NA, "0.73, 1.97", "1.13, 2.87"),
      `**p-value**` = c("0.3", NA, NA, "0.5", "0.014"),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  expect_equal(z$N, 189)
  expect_equal(z$N_event, 103)
  expect_equal(finalize_styling(z)$abbreviation$abbreviation, c("CI = Confidence Interval", "HR = Hazard Ratio"))
  expect_snapshot(snap_body(z))
})

test_that("interactions are labelled by their parts", {
  x <- tbl_regression(lm(age ~ trt * grade * response, data = gtrial), label = list(trt = "Tx"))
  df <- df_tbl(x)
  expect_equal(
    df[[1]],
    c("Tx", "Drug A", "Drug B", "Grade", "I", "II", "III", "Tumor Response", "Tx * Grade", "Drug B * II",
      "Drug B * III", "Tx * Tumor Response", "Drug B * Tumor Response", "Grade * Tumor Response",
      "II * Tumor Response", "III * Tumor Response", "Tx * Grade * Tumor Response",
      "Drug B * II * Tumor Response", "Drug B * III * Tumor Response")
  )
  expect_equal(
    df[[2]],
    c(NA, NA, "-0.61", NA, NA, "0.14", "4.5", "4.8", NA, "4.2", "-2.9", NA, "1.3", NA, "-4.4", "-0.56", NA, "1.3", "-5.3")
  )
  expect_equal(df[[3]][c(3, 10, 19)], c("-9.4, 8.2", "-8.4, 17", "-28, 17"))
  expect_equal(df[[4]][c(3, 6, 16)], c("0.9", ">0.9", ">0.9"))
  expect_equal(x$table_body$var_type[x$table_body$variable == "trt:grade"], rep("interaction", 3))
  expect_snapshot(snap_body(x))
})

test_that("intercept, reference estimates, conf.int and conf.level are honoured", {
  x <- tbl_regression(lm(age ~ marker, gtrial), intercept = TRUE)
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Characteristic**` = c("(Intercept)", "Marker Level (ng/mL)"), `**Beta**` = c("47", "-0.05"),
      `**95% CI**` = c("44, 50", "-2.5, 2.4"), `**p-value**` = c("<0.001", ">0.9"),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  y <- tbl_regression(glm(response ~ trt, gtrial, family = binomial()), add_estimate_to_reference_rows = TRUE, exponentiate = TRUE)
  expect_equal(
    df_tbl(y),
    data.frame(
      `**Characteristic**` = c("Chemotherapy Treatment", "Drug A", "Drug B"), `**OR**` = c(NA, "1.00", "1.21"),
      `**95% CI**` = c(NA, NA, "0.66, 2.24"), `**p-value**` = c(NA, NA, "0.5"),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  no_ci <- tbl_regression(lm(age ~ marker, gtrial), conf.int = FALSE)
  expect_equal(names(df_tbl(no_ci, col_labels = FALSE)), c("label", "estimate", "p.value"))
  expect_false(any(c("conf.low", "conf.high") %in% names(no_ci$table_body)))
  expect_equal(nrow(finalize_styling(no_ci)$abbreviation), 0L)
  h <- tbl_regression(lm(age ~ marker, gtrial), conf.level = 0.8)$table_styling$header
  expect_equal(h$label[h$column == "conf.low"], "**80% CI**")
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
  expect_equal(df[[4]], c("__0.091__", NA, "0.2", "0.9", "0.6"))
  expect_equal(add_n(tbl_regression(mod_logistic))$table_body$stat_n[1:3], c(183, 183, NA))
  # level rows count the observations at each level; continuous label rows keep the model N
  used <- gtrial[complete.cases(gtrial[c("response", "age", "stage")]), ]
  expect_equal(add_n(tbl_regression(mod_logistic), location = "level")$table_body$stat_n[1:3], c(183, NA, sum(used$stage == "T1")))
  expect_equal(inline_text(tbl_regression(mod_logistic, exponentiate = TRUE), variable = age), "1.02 (95% CI 1.00, 1.04; p=0.091)")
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
