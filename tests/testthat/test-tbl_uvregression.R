# Known answers are gtsummary 2.5.1's snapshot strings for the same calls on
# gtsummary::trial.
skip_if_not_installed("gtsummary", "2.5.1")
skip_if_not_installed("survival")
gtrial <- gtsummary::trial
df_tbl <- function(x, ...) as.data.frame(x, ...)

test_that("tbl_uvregression(x =) fits one model per outcome", {
  x <- tbl_uvregression(gtrial, x = trt, include = c(marker, age), show_single_row = trt, method = lm)
  expect_s3_class(x, c("tbl_uvregression", "ltsummary"), exact = TRUE)
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Outcome**` = c("Marker Level (ng/mL)", "Age"), `**N**` = c("190", "189"), `**Beta**` = c("-0.20", "0.44"),
      `**95% CI**` = c("-0.44, 0.05", "-3.7, 4.6"), `**p-value**` = c("0.12", "0.8"),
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
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Characteristic**` = c("Marker Level (ng/mL)", "Grade", "I", "II", "III"),
      `**N**` = c("179", "189", NA, NA, NA), `**Beta**` = c("-0.05", NA, NA, "1.4", "2.0"),
      `**95% CI**` = c("-2.5, 2.4", NA, NA, "-3.6, 6.4", "-3.1, 7.0"), `**p-value**` = c(">0.9", NA, NA, "0.6", "0.4"),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  expect_equal(x$table_body$var_type, c("continuous", rep("categorical", 4)))
  expect_equal(x$inputs$y, "age")
  expect_equal(df_tbl(x, col_labels = FALSE)$stat_n, c("179", "189", NA, NA, NA))
  hidden <- tbl_uvregression(gtrial, y = age, include = c(marker, grade), method = lm, hide_n = TRUE)
  expect_false("stat_n" %in% names(hidden$table_body))
  expect_equal(cols_to_show(hidden), c("label", "estimate", "conf.low", "p.value"))
})

test_that("method, method.args, formula and the formatting arguments are passed on", {
  x <- tbl_uvregression(gtrial, y = response, include = trt, method = glm, method.args = list(family = binomial), conf.int = FALSE)
  expect_equal(
    df_tbl(x),
    data.frame(
      `**Characteristic**` = c("Chemotherapy Treatment", "Drug A", "Drug B"), `**N**` = c("193", NA, NA),
      `**log(OR)**` = c(NA, NA, "0.19"), `**p-value**` = c(NA, NA, "0.5"),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  )
  y <- tbl_uvregression(gtrial, y = age, method = "lm", include = c(marker, trt), estimate_fun = label_style_sigfig(digits = 4))
  expect_equal(
    df_tbl(y, col_labels = FALSE),
    data.frame(
      label = c("Marker Level (ng/mL)", "Chemotherapy Treatment", "Drug A", "Drug B"), stat_n = c("179", "189", NA, NA),
      estimate = c("-0.0545", NA, NA, "0.4380"), conf.low = c("-2.533, 2.424", NA, NA, "-3.683, 4.559"),
      p.value = c(">0.9", NA, NA, "0.8"), stringsAsFactors = FALSE
    )
  )
  z <- tbl_uvregression(gtrial, y = age, method = lm, include = c(marker, trt), pvalue_fun = label_style_pvalue(digits = 3))
  expect_equal(df_tbl(z, col_labels = FALSE)$p.value, c("0.965", NA, NA, "0.834"))
  cox <- tbl_uvregression(gtrial, y = "survival::Surv(ttdeath, death)", include = c(age, marker), method = survival::coxph, exponentiate = TRUE)
  expect_equal(
    df_tbl(cox),
    data.frame(
      `**Characteristic**` = c("Age", "Marker Level (ng/mL)"), `**N**` = c("189", "190"), `**HR**` = c("1.01", "0.91"),
      `**95% CI**` = c("0.99, 1.02", "0.72, 1.15"), `**p-value**` = c("0.3", "0.4"),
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
  expect_equal(
    df_tbl(tbl_uvregression(d, y = hp, method = lm)),
    data.frame(`**Characteristic**` = "M P G", `**N**` = "32", `**Beta**` = "-8.8", `**95% CI**` = "-12, -6.2",
               `**p-value**` = "<0.001", check.names = FALSE, stringsAsFactors = FALSE)
  )
  expect_equal(
    df_tbl(tbl_uvregression(d, x = hp, method = lm)),
    data.frame(`**Outcome**` = "M P G", `**N**` = "32", `**Beta**` = "-0.07", `**95% CI**` = "-0.09, -0.05",
               `**p-value**` = "<0.001", check.names = FALSE, stringsAsFactors = FALSE)
  )
  y <- tbl_uvregression(gtrial, y = age, include = all_continuous(), method = lm)
  expect_equal(names(y$tbls), c("marker", "ttdeath"))
  vars <- c("grade", "trt")
  expect_equal(names(tbl_uvregression(gtrial, y = age, include = all_of(vars), method = lm)$tbls), vars)
})

test_that("the add_* functions and inline_text() work on the stacked table", {
  x <- tbl_uvregression(gtrial, y = response, include = c(age, grade), method = glm, method.args = list(family = binomial), exponentiate = TRUE)
  expect_equal(inline_text(x, variable = grade, level = "III"), "1.10 (95% CI 0.52, 2.29; p=0.8)")
  expect_equal(inline_text(x, variable = age, pattern = "{estimate}"), "1.02")
  ev <- add_nevent(x)
  expect_equal(df_tbl(ev, col_labels = FALSE)$stat_nevent, c("58", "61", NA, NA, NA))
  g <- add_global_p(tbl_uvregression(gtrial, y = marker, include = c(age, grade), method = lm))
  expect_equal(
    df_tbl(g),
    data.frame(
      `**Characteristic**` = c("Age", "Grade", "I", "II", "III"), `**N**` = c("179", "190", NA, NA, NA),
      `**Beta**` = c("0.00", NA, NA, "-0.39", "-0.07"), `**95% CI**` = c("-0.01, 0.01", NA, NA, "-0.68, -0.09", "-0.37, 0.23"),
      `**p-value**` = c(">0.9", "0.025", NA, NA, NA),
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
