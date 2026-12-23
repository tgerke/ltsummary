tbl <- tbl_summary(trial, by = trt, include = c(age, grade, response)) |> add_p()

test_that("add_q() adjusts the p-values with p.adjust()", {
  x <- add_q(tbl)
  p <- tbl$table_body$p.value
  expect_equal(x$table_body$q.value, p.adjust(p, method = "fdr"))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "q.value"], "**q-value**")
  expect_false(h$hide[h$column == "q.value"])
  f <- finalize_styling(x)
  expect_equal(f$footnote_header$footnote[f$footnote_header$column == "q.value"], "False discovery rate correction for multiple testing")
  # formatted with the p-value column's function
  expect_equal(as.data.frame(x, col_labels = FALSE)$q.value[1], style_pvalue(p.adjust(p, "fdr")[1]))
  expect_equal(names(x$call_list), c("tbl_summary", "add_p", "add_q"))
  y <- add_q(tbl, method = "bonferroni", pvalue_fun = label_style_pvalue(digits = 3))
  expect_equal(y$table_body$q.value, p.adjust(p, method = "bonferroni"))
  expect_equal(as.data.frame(y, col_labels = FALSE)$q.value[1], style_pvalue(p.adjust(p, "bonferroni")[1], digits = 3))
  fh <- finalize_styling(y)$footnote_header
  expect_equal(fh$footnote[fh$column == "q.value"], "Bonferroni correction for multiple testing")
  expect_equal(add_q_method_label("BH"), "Benjamini & Hochberg correction for multiple testing")
  expect_equal(add_q_method_label("BY"), "Benjamini & Yekutieli correction for multiple testing")
  expect_equal(add_q_method_label("none"), "No correction for multiple testing")
  expect_equal(add_q(tbl, method = "none")$table_body$q.value, p)
})

test_that("add_q() reads the package-wide p-value function of the theme", {
  shown <- function(x) as.data.frame(x, col_labels = FALSE)$q.value
  q <- p.adjust(tbl$table_body$p.value, method = "fdr")
  theme <- list("pkgwide-fn:pvalue_fun" = label_style_pvalue(digits = 3))
  expect_equal(shown(with_ltsummary_theme(theme, add_q(tbl))), style_pvalue(q, digits = 3))
  # an explicit function wins
  expect_equal(shown(with_ltsummary_theme(theme, add_q(tbl, pvalue_fun = label_style_pvalue(digits = 2)))), style_pvalue(q, digits = 2))
})

test_that("add_q() works on regression tables and validates its input", {
  x <- glm(response ~ age + grade + trt, trial, family = binomial) |>
    tbl_regression(exponentiate = TRUE) |>
    add_global_p() |>
    add_q()
  p <- x$table_body$p.value
  expect_equal(x$table_body$q.value, p.adjust(p, "fdr"))
  expect_equal(cols_to_show(x), c("label", "estimate", "conf.low", "p.value", "q.value"))
  expect_snapshot(add_q(tbl_summary(trial, include = age)), error = TRUE)
  expect_snapshot(add_q(tbl, method = "fancy"), error = TRUE)
  expect_snapshot(add_q(tbl, pvalue_fun = "style_pvalue"), error = TRUE)
  expect_snapshot(add_q(mtcars), error = TRUE)
})

test_that("add_q() labels every p.adjust() method", {
  p <- tbl$table_body$p.value
  labels <- c(
    holm = "Holm correction for multiple testing",
    hochberg = "Hochberg correction for multiple testing",
    hommel = "Hommel correction for multiple testing"
  )
  for (m in names(labels)) {
    x <- add_q(tbl, method = m)
    expect_equal(x$table_body$q.value, p.adjust(p, method = m))
    fh <- finalize_styling(x)$footnote_header
    expect_equal(fh$footnote[fh$column == "q.value"], unname(labels[m]))
  }
})
