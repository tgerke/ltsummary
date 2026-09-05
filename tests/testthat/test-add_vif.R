fit_vif <- lm(age ~ marker + ttdeath, trial)
fit_gvif <- lm(age ~ grade + marker, trial)
shown <- function(x) names(as.data.frame(x, col_labels = FALSE))

test_that("add_vif() reports the VIFs of single-coefficient terms", {
  x <- add_vif(tbl_regression(fit_vif))
  # two predictors: both VIFs are 1 / (1 - r^2), r their correlation on the
  # rows the model used
  d <- model.frame(fit_vif)
  vif <- 1 / (1 - cor(d$marker, d$ttdeath)^2)
  expect_equal(x$table_body$VIF, rep(vif, 2))
  expect_equal(x$stats$add_vif, data.frame(term = c("marker", "ttdeath"), VIF = rep(vif, 2), stringsAsFactors = FALSE))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "VIF"], "**VIF**")
  expect_false(h$hide[h$column == "VIF"])
  expect_equal(shown(x), c("label", "estimate", "conf.low", "p.value", "VIF"))
  expect_equal(as.data.frame(x, col_labels = FALSE)$VIF, style_sigfig(rep(vif, 2), digits = 2))
  expect_true("VIF = Variance Inflation Factor" %in% finalize_styling(x)$abbreviation$abbreviation)
  expect_equal(names(x$call_list), c("tbl_regression", "add_vif"))
  y <- add_vif(tbl_regression(fit_vif), estimate_fun = label_style_number(digits = 3))
  expect_equal(as.data.frame(y, col_labels = FALSE)$VIF, style_number(rep(vif, 2), digits = 3))
  expect_snapshot(snap_body(x))
})

test_that("add_vif() reports the generalized factors of multi-coefficient terms", {
  x <- add_vif(tbl_regression(fit_gvif))
  b <- x$table_body
  # the definition car::vif() implements: the determinant of a term's block
  # of the coefficient correlation matrix times that of the rest, over the whole
  R <- cov2cor(vcov(fit_gvif)[-1, -1])
  gvif <- function(i) det(as.matrix(R[i, i])) * det(as.matrix(R[-i, -i])) / det(R)
  expect_equal(b$GVIF[b$row_type == "label"], c(gvif(1:2), gvif(3)))
  expect_equal(b$aGVIF[b$row_type == "label"], c(gvif(1:2)^(1 / 4), gvif(3)^(1 / 2)))
  expect_true(all(is.na(b$GVIF[b$row_type != "label"])))
  expect_equal(x$stats$add_vif$term, c("grade", "marker"))
  expect_equal(x$stats$add_vif$df, c(2, 1))
  expect_equal(shown(x), c("label", "estimate", "conf.low", "p.value", "GVIF", "aGVIF"))
  h <- x$table_styling$header
  expect_equal(h$label[h$column %in% c("GVIF", "aGVIF")], c("**GVIF**", "**Adjusted GVIF**"))
  fh <- x$table_styling$footnote_header
  expect_equal(fh$footnote[fh$column == "aGVIF"], "GVIF^[1/(2*df)]")
  ab <- finalize_styling(x)$abbreviation$abbreviation
  expect_equal(sum(ab == "GVIF = Generalized Variance Inflation Factor"), 1L)
  # statistic chooses and orders the columns, and df is a whole number
  y <- add_vif(tbl_regression(fit_gvif), c("aGVIF", "df"))
  expect_equal(shown(y), c("label", "estimate", "conf.low", "p.value", "aGVIF", "df"))
  expect_equal(as.data.frame(y, col_labels = FALSE)$df[c(1, 5)], c("2", "1"))
  expect_true("df = degrees of freedom" %in% finalize_styling(y)$abbreviation$abbreviation)
  expect_snapshot(snap_body(x))
})

test_that("add_vif() matches car::vif() on lm, glm and coxph models", {
  skip_if_not_installed("car")
  skip_if_not_installed("survival")
  expect_car <- function(model) {
    res <- add_vif(tbl_regression(model))$stats$add_vif
    v <- suppressMessages(suppressWarnings(car::vif(model)))
    if (is.matrix(v)) {
      expect_equal(res$term, rownames(v))
      expect_equal(res$GVIF, unname(v[, 1]))
      expect_equal(res$df, unname(v[, 2]))
      expect_equal(res$aGVIF, unname(v[, 3]))
    } else {
      expect_equal(res$VIF, unname(v))
    }
  }
  expect_car(fit_vif)
  expect_car(fit_gvif)
  expect_car(glm(response ~ age + grade, trial, family = binomial))
  # no intercept: every coefficient counts, as car does
  expect_car(survival::coxph(survival::Surv(ttdeath, death) ~ grade + marker, trial))
  # an interaction is a term of its own
  expect_car(lm(age ~ marker * grade, trial))
})

test_that("add_vif() errors are clean", {
  expect_snapshot(add_vif(tbl_summary(trial, include = age)), error = TRUE)
  expect_snapshot(add_vif(tbl_uvregression(trial, y = age, include = c(marker, grade), method = lm)), error = TRUE)
  expect_snapshot(add_vif(tbl_regression(fit_gvif), "VIF"), error = TRUE)
  expect_snapshot(add_vif(tbl_regression(fit_vif), "GVIF"), error = TRUE)
  expect_snapshot(add_vif(tbl_regression(lm(age ~ marker, trial))), error = TRUE)
  expect_snapshot(add_vif(tbl_regression(fit_vif), estimate_fun = 1), error = TRUE)
})

test_that("add_vif() refuses aliased models", {
  expect_error(add_vif(tbl_regression(lm(age ~ marker + I(2 * marker), trial))), "aliased coefficients")
})
