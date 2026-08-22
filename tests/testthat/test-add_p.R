tbl <- tbl_summary(trial, by = trt, include = c(age, grade, response))

test_that("add_p() adds p-values with the default tests", {
  x <- add_p(tbl)
  b <- x$table_body
  expect_equal(names(b)[1:2], c("variable", "test_name"))
  expect_true("p.value" %in% names(b))
  expect_equal(b$test_name[b$row_type == "label"], c("wilcox.test", "chisq.test.no.correct", "chisq.test.no.correct"))
  expect_equal(
    b$p.value[b$variable == "age" & b$row_type == "label"],
    wilcox.test(age ~ trt, data = trial)$p.value
  )
  expect_equal(
    b$p.value[b$variable == "grade" & b$row_type == "label"],
    chisq.test(trial$grade, trial$trt, correct = FALSE)$p.value
  )
  expect_true(all(is.na(b$p.value[b$row_type != "label"])))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "p.value"], "**p-value**")
  expect_false(h$hide[h$column == "p.value"])
  expect_true(all(h$hide[h$column %in% c("statistic", "parameter")]))
  expect_equal(cols_to_show(x), c("label", "stat_1", "stat_2", "p.value"))
  fh <- finalize_styling(x)$footnote_header
  expect_equal(fh$footnote[fh$column == "p.value"], "Wilcoxon rank sum test; Pearson's Chi-squared test")
  expect_equal(as.data.frame(x, col_labels = FALSE)$p.value[1], style_pvalue(wilcox.test(age ~ trt, data = trial)$p.value))
  expect_equal(names(x$stats), c("tbl_summary", "add_p"))
  expect_equal(names(x$call_list), c("tbl_summary", "add_p"))
  # the Hodges-Lehmann interval from wilcox.test() is found numerically, so
  # its last digits are not portable and are left out of the snapshot
  expect_snapshot(snap_body(modify_table_body(x, function(b) b[setdiff(names(b), c("estimate", "conf.low", "conf.high"))])))
})

test_that("add_p() picks Kruskal-Wallis for 3+ groups and Fisher's test for sparse tables", {
  x <- add_p(tbl_summary(trial, by = grade, include = c(age, response)))
  expect_equal(x$table_body$test_name[x$table_body$row_type == "label"], c("kruskal.test", "chisq.test.no.correct"))
  expect_equal(
    x$table_body$p.value[1],
    kruskal.test(trial$age, trial$grade)$p.value
  )
  sparse <- data.frame(g = rep(c("a", "b"), each = 6), x = c(rep("u", 5), "v", rep("u", 6)))
  y <- add_p(tbl_summary(sparse, by = g))
  expect_equal(y$table_body$test_name[1], "fisher.test")
  expect_equal(y$table_body$p.value[1], fisher.test(sparse$x, sparse$g)$p.value)
  expect_equal(finalize_styling(y)$footnote_header$footnote[3], "Fisher's exact test")
})

test_that("tests can be chosen by name, by function, and with extra arguments", {
  x <- add_p(
    tbl,
    test = list(age ~ "t.test", grade ~ "fisher.test", response ~ "prop.test"),
    test.args = list(age ~ list(var.equal = TRUE)),
    pvalue_fun = label_style_pvalue(digits = 3)
  )
  b <- x$table_body
  expect_equal(b$test_name[b$row_type == "label"], c("t.test", "fisher.test", "prop.test"))
  expect_equal(b$p.value[1], t.test(age ~ trt, data = trial, var.equal = TRUE)$p.value)
  expect_equal(b$p.value[b$variable == "grade"][1], fisher.test(trial$grade, trial$trt)$p.value)
  counts <- table(trial$trt[!is.na(trial$response)], trial$response[!is.na(trial$response)])
  expect_equal(b$p.value[b$variable == "response"][1], prop.test(counts[, "1"], rowSums(counts))$p.value)
  expect_equal(as.data.frame(x, col_labels = FALSE)$p.value[1], style_pvalue(b$p.value[1], digits = 3))
  expect_equal(
    finalize_styling(x)$footnote_header$footnote[3],
    "Two Sample t-test; Fisher's exact test; 2-sample test for equality of proportions with continuity correction"
  )
  expect_true("estimate" %in% names(b))
  expect_true(x$table_styling$header$hide[x$table_styling$header$column == "estimate"])

  y <- add_p(tbl, include = age, test = age ~ t.test)
  expect_equal(y$table_body$test_name[1], "t.test")
  expect_equal(y$table_body$test_name[y$table_body$variable == "grade"][1], NA_character_)
  expect_true(is.na(y$table_body$p.value[y$table_body$variable == "grade"][1]))

  z <- add_p(tbl_summary(trial, by = trt, include = c(age, marker)),
             test = list(age ~ "mood.test", marker ~ "oneway.test"))
  expect_equal(z$table_body$p.value[1], mood.test(age ~ trt, data = trial)$p.value)
  expect_equal(z$table_body$p.value[3], oneway.test(marker ~ trt, data = trial)$p.value)
})

test_that("custom test functions are supported", {
  my_test <- function(data, variable, by, ...) {
    res <- t.test(data[[variable]] ~ as.factor(data[[by]]))
    list(p.value = res$p.value, method = "Student's t-test")
  }
  x <- add_p(tbl, include = age, test = age ~ my_test)
  expect_equal(x$table_body$p.value[1], t.test(age ~ trt, data = trial)$p.value)
  expect_true(is.na(x$table_body$test_name[1]))
  expect_equal(finalize_styling(x)$footnote_header$footnote[3], "Student's t-test")
  y <- add_p(tbl, include = age, test = age ~ "my_test")
  expect_equal(y$table_body$p.value[1], x$table_body$p.value[1])
  df_test <- function(data, variable, by, ...) data.frame(p.value = 0.5, estimate = 1)
  z <- add_p(tbl, include = age, test = age ~ df_test)
  expect_equal(z$table_body$p.value[1], 0.5)
  expect_equal(z$table_body$estimate[1], 1)
  expect_equal(nrow(finalize_styling(z)$footnote_header), 2L)
  with_se <- function(data, variable, by, ...) data.frame(p.value = 0.5, estimate = 1.2345, std.error = 0.56789)
  w <- add_p(tbl, include = age, test = age ~ with_se)
  h <- w$table_styling$header
  expect_equal(h$label[h$column == "std.error"], "**SE**")
  expect_true(h$hide[h$column == "std.error"])
  expect_equal(as.data.frame(modify_column_unhide(w, std.error), col_labels = FALSE)$std.error[1], "0.568")
  expect_equal(finalize_styling(modify_column_unhide(w, std.error))$abbreviation$abbreviation, "SE = Standard Error")
})

test_that("paired tests use the group argument", {
  set.seed(3)
  paired <- data.frame(
    id = rep(1:30, 2), time = rep(c("pre", "post"), each = 30),
    score = c(rnorm(30, 10), rnorm(30, 11)), resp = rbinom(60, 1, 0.4)
  )
  x <- tbl_summary(paired, by = time, include = c(score, resp)) |>
    add_p(group = id, test = list(score ~ "paired.t.test", resp ~ "mcnemar.test"))
  # by levels sort alphabetically, so "post" is the first sample of the pair
  wide_post <- paired[paired$time == "post", ]
  wide_pre <- paired[paired$time == "pre", ]
  expect_equal(x$table_body$p.value[1], t.test(wide_post$score, wide_pre$score, paired = TRUE)$p.value)
  expect_equal(x$table_body$p.value[2], mcnemar.test(table(wide_post$resp, wide_pre$resp))$p.value)
  y <- tbl_summary(paired, by = time, include = score) |> add_p(group = id, test = score ~ "paired.wilcox.test")
  expect_equal(y$table_body$p.value[1], wilcox.test(wide_post$score, wide_pre$score, paired = TRUE)$p.value)
  # a test that cannot run is reported and leaves NA, as in gtsummary
  expect_snapshot(w <- tbl_summary(paired, by = time, include = score) |> add_p(test = score ~ "paired.t.test"))
  expect_true(is.na(w$table_body$p.value[1]))
  unbalanced <- paired[-1, ]
  expect_snapshot(z <- tbl_summary(unbalanced, by = time, include = score) |> add_p(group = id, test = score ~ "paired.t.test"))
})

test_that("warnings and errors from tests are reported and leave NA p-values", {
  sparse <- data.frame(g = rep(c("a", "b"), each = 5), x = c(rep("u", 4), "v", rep("u", 5)))
  expect_snapshot(x <- tbl_summary(sparse, by = g) |> add_p(test = x ~ "chisq.test"))
  expect_equal(x$table_body$test_name[1], "chisq.test")
  failing <- function(data, variable, by, ...) stop("boom")
  expect_snapshot(y <- add_p(tbl, include = age, test = age ~ failing))
  expect_true(is.na(y$table_body$p.value[1]))
  expect_equal(y$stats$add_p$error[1], "boom")
  bad_shape <- function(data, variable, by, ...) data.frame(p.value = c(0.1, 0.2))
  expect_snapshot(z <- add_p(tbl, include = age, test = age ~ bad_shape))
  expect_true(is.na(z$table_body$p.value[1]))
  no_p <- function(data, variable, by, ...) stop("nothing to report")
  expect_snapshot(v <- add_p(tbl, include = age, test = age ~ no_p))
  expect_true(is.na(v$table_body$p.value[1]))
  # a failed test leaves every statistic missing, as in gtsummary
  expect_equal(unique(v$stats$add_p$error), "nothing to report")
  expect_equal(v$stats$add_p$stat_name, c("estimate", "std.error", "parameter", "statistic", "conf.low", "conf.high", "p.value"))
  expect_true(all(c("estimate", "conf.low", "p.value") %in% names(v$table_body)))
})

test_that("all_tests() selects variables by the test used", {
  x <- add_p(tbl)
  expect_equal(
    eval_select(quote(all_tests("wilcox.test")), unique(x$table_body$variable), meta = table_meta(x)),
    "age"
  )
  y <- add_p(tbl, test = list(all_categorical() ~ "fisher.test"),
             test.args = all_tests("fisher.test") ~ list(simulate.p.value = TRUE, B = 200))
  expect_equal(y$table_body$test_name[y$table_body$row_type == "label"], c("wilcox.test", "fisher.test", "fisher.test"))
})

test_that("add_p() validates its input", {
  expect_snapshot(add_p(tbl_summary(trial, include = age)), error = TRUE)
  # adj.vars has no default test for a categorical variable
  expect_snapshot(add_p(tbl, adj.vars = "age"), error = TRUE)
  expect_snapshot(add_p(tbl, test = age ~ "nope.test"), error = TRUE)
  expect_snapshot(add_p(tbl, test = age ~ 1), error = TRUE)
  expect_snapshot(add_p(tbl, test.args = age ~ list(1)), error = TRUE)
  expect_snapshot(add_p(tbl, pvalue_fun = "style_pvalue"), error = TRUE)
  expect_snapshot(add_p(tbl, group = c(age, marker)), error = TRUE)
  expect_snapshot(three <- add_p(tbl_summary(trial, by = grade, include = age), test = age ~ "t.test"))
  expect_true(is.na(three$table_body$p.value[1]))
  expect_snapshot(add_p(tbl, group = death), error = TRUE)
  expect_snapshot(add_p(add_p(tbl)), error = TRUE)
  expect_snapshot(add_p(mtcars), error = TRUE)
})

test_that("the test registry resolves names, functions and base functions", {
  expect_equal(attr(resolve_test("t.test", "age", environment()), "test_name"), "t.test")
  expect_equal(attr(resolve_test(stats::chisq.test, "age", environment()), "test_name"), "chisq.test")
  expect_equal(attr(resolve_test(kruskal.test, "age", environment()), "test_name"), "kruskal.test")
  fn <- function(data, variable, by, ...) NULL
  expect_true(is.na(attr(resolve_test(fn, "age", environment()), "test_name")))
  expect_true(is.na(attr(resolve_test("mean", "age", environment()), "test_name")))
  expect_equal(normalise_method("Fisher's Exact Test for Count Data"), "Fisher's exact test")
  expect_equal(normalise_method("Kruskal-Wallis rank sum test"), "Kruskal-Wallis rank sum test")
  expect_equal(default_test(trial, "age", "trt", NULL, "continuous"), "wilcox.test")
  expect_equal(default_test(trial, "age", "grade", NULL, "continuous"), "kruskal.test")
  expect_equal(default_test(trial, "grade", "trt", NULL, "categorical"), "chisq.test.no.correct")
  expect_null(default_test(trial, "age", "trt", "death", "continuous"))
})
