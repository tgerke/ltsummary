skip_if_not_installed("survival")
library(survival)

test_that("glance_model() returns broom's statistics for lm, glm and coxph", {
  m <- lm(age ~ marker + grade, trial)
  g <- glance_model(m)
  s <- summary(m)
  expect_equal(
    names(g),
    c("r.squared", "adj.r.squared", "sigma", "statistic", "p.value", "df", "logLik", "AIC", "BIC", "deviance", "df.residual", "nobs")
  )
  expect_equal(g$r.squared, s$r.squared)
  expect_equal(g$adj.r.squared, s$adj.r.squared)
  expect_equal(g$sigma, s$sigma)
  expect_equal(g$statistic, unname(s$fstatistic["value"]))
  expect_equal(g$p.value, unname(pf(s$fstatistic["value"], s$fstatistic["numdf"], s$fstatistic["dendf"], lower.tail = FALSE)))
  expect_equal(g$df, 3)
  expect_equal(g$logLik, as.numeric(logLik(m)))
  expect_equal(g$AIC, AIC(m))
  expect_equal(g$BIC, BIC(m))
  expect_equal(g$deviance, deviance(m))
  expect_equal(g$df.residual, df.residual(m))
  expect_equal(g$nobs, nobs(m))
  expect_type(g$nobs, "integer")
  b <- glm(response ~ age + grade, trial, family = binomial)
  gb <- glance_model(b)
  expect_equal(names(gb), c("null.deviance", "df.null", "logLik", "AIC", "BIC", "deviance", "df.residual", "nobs"))
  expect_equal(gb$null.deviance, b$null.deviance)
  expect_equal(gb$deviance, deviance(b))
  expect_equal(gb$df.null, b$df.null)
  cm <- coxph(Surv(ttdeath, death) ~ age + grade, trial)
  gc <- glance_model(cm)
  sc <- summary(cm)
  expect_equal(
    names(gc),
    c("n", "nevent", "statistic.log", "p.value.log", "statistic.sc", "p.value.sc", "statistic.wald", "p.value.wald",
      "statistic.robust", "p.value.robust", "r.squared", "r.squared.max", "concordance", "std.error.concordance",
      "logLik", "AIC", "BIC", "nobs")
  )
  expect_equal(gc$n, cm$n)
  expect_equal(gc$nevent, cm$nevent)
  expect_equal(gc$statistic.log, unname(sc$logtest["test"]))
  expect_equal(gc$p.value.wald, unname(sc$waldtest["pvalue"]))
  expect_equal(gc$concordance, unname(sc$concordance[1]))
  expect_true(is.na(gc$statistic.robust))
  skip_if_not_installed("broom")
  expect_equal(g, as.data.frame(broom::glance(m)), ignore_attr = TRUE)
  expect_equal(gb, as.data.frame(broom::glance(b)), ignore_attr = TRUE)
  expect_equal(gc, as.data.frame(broom::glance(cm)), ignore_attr = TRUE)
})

test_that("glance_fun_s3() returns the base-R function, or broom::glance()", {
  expect_identical(glance_fun_s3(lm(age ~ marker, trial)), glance_model)
  expect_identical(glance_fun_s3(coxph(Surv(ttdeath, death) ~ age, trial)), glance_model)
  skip_if_not_installed("broom")
  nls_fit <- nls(mpg ~ a + b * wt, mtcars, start = list(a = 30, b = -5))
  expect_identical(glance_fun_s3(nls_fit), broom::glance)
})

test_that("add_glance_table() appends labelled, formatted rows with a line above", {
  m <- lm(age ~ trt, trial)
  x <- tbl_regression(m) |> add_glance_table()
  b <- x$table_body
  g <- glance_model(m)
  expect_equal(b$row_type[-(1:3)], rep("glance_statistic", 12))
  expect_equal(b$variable[-(1:3)], names(g))
  expect_equal(
    b$label[-(1:3)],
    c("R²", "Adjusted R²", "Sigma", "Statistic", "p-value", "df", "Log-likelihood", "AIC", "BIC", "Deviance", "Residual df", "No. Obs.")
  )
  expect_equal(b$estimate[-(1:3)], unname(unlist(g)))
  df <- as.data.frame(x, col_labels = FALSE)
  expect_equal(
    df$estimate[-(1:3)],
    c(style_sigfig(g$r.squared, digits = 3), style_sigfig(g$adj.r.squared, digits = 3), style_sigfig(g$sigma, digits = 3),
      style_sigfig(g$statistic, digits = 3), style_pvalue(g$p.value), style_number(g$df), style_sigfig(g$logLik, digits = 3),
      style_sigfig(g$AIC, digits = 3), style_sigfig(g$BIC, digits = 3), style_sigfig(g$deviance, digits = 3),
      style_number(g$df.residual), style_number(g$nobs))
  )
  expect_true(all(is.na(df$conf.low[-(1:3)])))
  f <- finalize_styling(x)
  expect_equal(f$horizontal_line_above, 4L)
  calls <- as_lt(x, return_calls = TRUE)
  expect_equal(calls$lt_style_line$rows, 4L)
  expect_equal(calls$lt_style_line$borderTop, "1px solid #888")
  expect_equal(names(x$call_list), c("tbl_regression", "add_glance_table"))
  expect_snapshot(snap_lt(x, include = c(lt_label, lt_style_line)))
})

test_that("add_glance_table() takes include, label, fmt_fun and glance_fun", {
  m <- glm(response ~ age + grade, trial, family = binomial)
  x <- tbl_regression(m, exponentiate = TRUE) |>
    add_glance_table(include = c(nobs, AIC, deviance), label = list(nobs ~ "N", AIC = "Akaike IC"),
                     fmt_fun = list(AIC ~ label_style_number(digits = 2), deviance ~ label_style_sigfig(digits = 4)))
  df <- as.data.frame(x, col_labels = FALSE)
  g <- glance_model(m)
  glance_rows <- x$table_body$row_type == "glance_statistic"
  expect_equal(df$label[glance_rows], c("N", "Akaike IC", "Deviance"))
  expect_equal(
    df$estimate[glance_rows],
    c(style_number(g$nobs), style_number(g$AIC, digits = 2), style_sigfig(g$deviance, digits = 4))
  )
  expect_equal(finalize_styling(x)$horizontal_line_above, which(x$table_body$variable == "nobs"))
  custom <- function(x) data.frame(events = sum(x$y), rmse = sqrt(mean(residuals(x, type = "response")^2)))
  y <- tbl_regression(m) |> add_glance_table(glance_fun = custom)
  expect_equal(y$table_body$label[y$table_body$row_type == "glance_statistic"], c("events", "rmse"))
  expect_equal(as.data.frame(y, col_labels = FALSE)$estimate[y$table_body$variable == "events"], style_sigfig(sum(m$y), digits = 3))
  expect_equal(unique(filter_p(tbl_regression(m) |> add_global_p() |> add_glance_table(include = nobs), t = 1)$table_body$row_type), c("label", "level"))
})

test_that("add_glance_source_note() writes the statistics as a source note", {
  m <- lm(age ~ trt, trial)
  g <- glance_model(m)
  x <- tbl_regression(m) |> add_glance_source_note(include = c(r.squared, nobs, p.value))
  note <- x$table_styling$source_note
  expect_equal(note$source_note, paste0("R² = ", style_sigfig(g$r.squared, digits = 3), "; No. Obs. = ", style_number(g$nobs), "; p-value = ", style_pvalue(g$p.value)))
  expect_equal(note$text_interpret, "md")
  y <- tbl_regression(m) |> add_glance_source_note(include = nobs, label = nobs ~ "<b>N</b>", sep1 = ": ", text_interpret = "html")
  expect_equal(y$table_styling$source_note$source_note, paste0("<b>N</b>: ", style_number(g$nobs)))
  expect_equal(y$table_styling$source_note$text_interpret, "html")
  expect_equal(nrow(x$table_body), 3L)
  expect_equal(names(x$call_list), c("tbl_regression", "add_glance_source_note"))
  expect_equal(as.character(as_lt(x, return_calls = TRUE)$lt_note_2[[3]]), note$source_note)
})

test_that("the glance functions validate their input", {
  m <- lm(age ~ trt, trial)
  expect_snapshot(add_glance_table(tbl_summary(trial, include = age)), error = TRUE)
  expect_snapshot(add_glance_table(tbl_regression(m), include = nope), error = TRUE)
  expect_snapshot(add_glance_table(tbl_regression(m), label = list(nobs ~ 1)), error = TRUE)
  expect_snapshot(add_glance_table(tbl_regression(m), fmt_fun = list(nobs ~ "round")), error = TRUE)
  expect_snapshot(add_glance_table(tbl_regression(m), glance_fun = function(x) data.frame(a = 1:2)), error = TRUE)
  expect_snapshot(add_glance_source_note(tbl_regression(m), sep1 = 1), error = TRUE)
  expect_snapshot(add_glance_source_note(tbl_regression(m), text_interpret = "none"), error = TRUE)
  expect_snapshot(add_glance_table(tbl_uvregression(trial, y = age, include = marker, method = lm)), error = TRUE)
})

test_that("add_glance_table() needs at least one statistic", {
  expect_error(
    add_glance_table(tbl_regression(lm(age ~ marker, trial)), include = starts_with("zz")),
    "`include` argument cannot be empty"
  )
})
