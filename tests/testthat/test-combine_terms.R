test_that("combine_terms() collapses terms with the LRT p-value", {
  df <- na.omit(trial[c("response", "marker", "grade")])
  full <- glm(response ~ marker + I(marker^2) + grade, df, family = binomial)
  x <- tbl_regression(full, exponentiate = TRUE) |>
    combine_terms(. ~ . - marker - I(marker^2), label = "Marker (non-linear terms)", test = "LRT")
  # LRT oracle: deviance difference against the chi-square
  reduced <- glm(response ~ grade, df, family = binomial)
  p_oracle <- pchisq(deviance(reduced) - deviance(full),
                     df = df.residual(reduced) - df.residual(full), lower.tail = FALSE)
  b <- x$table_body
  expect_equal(b$label[1], "Marker (non-linear terms)")
  expect_equal(b$row_type[1], "label")
  expect_true(is.na(b$estimate[1]) && is.na(b$conf.low[1]) && is.na(b$conf.high[1]))
  expect_equal(b$p.value[1], p_oracle, tolerance = 1e-12)
  expect_equal(b$variable[-1], rep("grade", 4))
  expect_equal(names(x$call_list), c("tbl_regression", "combine_terms"))
  expect_snapshot(snap_body(x))
})

test_that("combine_terms() computes the F-test for lm and keeps the first collapsed label", {
  # grade and stage are complete, so both fits use the same rows
  full <- lm(age ~ grade + stage, trial)
  x <- tbl_regression(full) |> combine_terms(. ~ . - grade)
  # F oracle from the residual sums of squares
  reduced <- lm(age ~ stage, trial)
  rss_f <- sum(residuals(full)^2)
  rss_r <- sum(residuals(reduced)^2)
  d1 <- df.residual(reduced) - df.residual(full)
  d2 <- df.residual(full)
  p_oracle <- pf(((rss_r - rss_f) / d1) / (rss_f / d2), d1, d2, lower.tail = FALSE)
  b <- x$table_body
  expect_equal(b$label[1:2], c("Grade", "T Stage"))
  expect_equal(b$p.value[1], p_oracle, tolerance = 1e-12)
  # the formatted cell follows the table's p-value function
  expect_equal(as.data.frame(x)[["**p-value**"]][1], style_pvalue(p_oracle))
})

test_that("combine_terms() works for coxph", {
  skip_if_not_installed("survival")
  df <- na.omit(trial[c("ttdeath", "death", "marker", "grade")])
  full <- survival::coxph(survival::Surv(ttdeath, death) ~ marker + grade, df)
  x <- tbl_regression(full) |> combine_terms(. ~ . - grade)
  # likelihood-ratio oracle; grade contributes two coefficients
  reduced <- survival::coxph(survival::Surv(ttdeath, death) ~ marker, df)
  p_oracle <- pchisq(2 * (as.numeric(logLik(full)) - as.numeric(logLik(reduced))),
                     df = 2, lower.tail = FALSE)
  expect_equal(x$table_body$p.value[2], p_oracle, tolerance = 1e-8)
})

test_that("combine_terms() works on tables built with conf.int = FALSE", {
  x <- tbl_regression(lm(age ~ grade + stage, trial), conf.int = FALSE) |>
    combine_terms(. ~ . - grade)
  expect_equal(x$table_body$label[1:2], c("Grade", "T Stage"))
  expect_false("conf.low" %in% names(x$table_body))
})

test_that("combine_terms() validates and reports errors", {
  x <- tbl_regression(lm(age ~ marker + grade, trial))
  expect_snapshot(combine_terms(x), error = TRUE)
  expect_snapshot(combine_terms(x, "nope"), error = TRUE)
  expect_snapshot(combine_terms(trial, . ~ . - marker), error = TRUE)
  # marker has missing values, so dropping it changes the estimation sample
  expect_snapshot(combine_terms(x, . ~ . - marker), error = TRUE)
  # anova(test = "Cp") reports no p-value column
  df <- na.omit(trial[c("response", "marker", "grade")])
  xg <- tbl_regression(glm(response ~ marker + grade, df, family = binomial))
  expect_snapshot(combine_terms(xg, . ~ . - marker, test = "Cp"), error = TRUE)
})

test_that("combine_terms() adds a p-value column when the table has none", {
  df <- na.omit(trial[c("response", "marker", "grade")])
  full <- glm(response ~ marker + I(marker^2) + grade, df, family = binomial)
  x <- tbl_regression(full) |> modify_table_body(function(b) {
    b$p.value <- NULL
    b
  })
  expect_false("p.value" %in% names(x$table_body))
  y <- combine_terms(x, . ~ . - marker - I(marker^2), test = "LRT")
  reduced <- glm(response ~ grade, df, family = binomial)
  p_oracle <- pchisq(deviance(reduced) - deviance(full),
                     df = df.residual(reduced) - df.residual(full), lower.tail = FALSE)
  b <- y$table_body
  expect_equal(b$p.value[1], p_oracle)
  expect_true(all(is.na(b$p.value[-1])))
  h <- y$table_styling$header
  expect_equal(h$label[h$column == "p.value"], "**p-value**")
  expect_false(h$hide[h$column == "p.value"])
})
