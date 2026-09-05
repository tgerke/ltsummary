nms <- names(trial)
meta <- data.frame(
  name = nms,
  var_type = c("categorical", "continuous", "continuous", "categorical", "categorical",
               "dichotomous", "dichotomous", "continuous"),
  stringsAsFactors = FALSE
)
sel <- function(expr, ...) eval_select(substitute(expr), nms, env = parent.frame(), ...)

test_that("eval_select() handles names, strings, positions, and combinations", {
  expect_equal(sel(age), "age")
  expect_equal(sel("age"), "age")
  expect_equal(sel(2), "age")
  expect_equal(sel(c(grade, age)), c("grade", "age"))
  expect_equal(sel(c("grade", age, 3)), c("grade", "age", "marker"))
  expect_equal(sel(age:stage), c("age", "marker", "stage"))
  expect_equal(sel(c(age, grade, age)), c("age", "grade"))
  expect_equal(sel(NULL), character())
  expect_equal(sel(character()), character())
})

test_that("eval_select() supports negative selections", {
  expect_equal(sel(-trt), setdiff(nms, "trt"))
  expect_equal(sel(-c(trt, ttdeath, death, response)), c("age", "marker", "stage", "grade"))
  expect_equal(sel(c(-trt, -age)), setdiff(nms, c("trt", "age")))
})

test_that("c() applies mixed selections left to right, as tidyselect does", {
  # reference values: names(dplyr::select(trial, <expr>)) with tidyselect 1.2.1
  expect_equal(sel(c(age:grade, -marker)), c("age", "stage", "grade"))
  expect_equal(sel(c(everything(), -grade)), setdiff(nms, "grade"))
  expect_equal(sel(c(-grade, age)), setdiff(nms, "grade"))
  expect_equal(sel(c(age, -age)), character())
  expect_equal(sel(c(stage, age:marker)), c("stage", "age", "marker"))
  expect_equal(sel(c(age, -trt)), "age")
})

test_that("eval_select() resolves external vectors and variables", {
  v <- "trt"
  vars <- c("age", "grade")
  expect_equal(eval_select(quote(v), nms, env = environment()), "trt")
  expect_equal(eval_select(quote(vars), nms, env = environment()), c("age", "grade"))
  expect_equal(eval_select(quote(all_of(vars)), nms, env = environment()), c("age", "grade"))
  expect_equal(eval_select(quote(any_of(c("age", "nope"))), nms, env = environment()), "age")
  expect_equal(eval_select(vars, nms), c("age", "grade"))
  expect_equal(eval_select(c(age = 2L, 5L), nms), c("age", "grade"))
})

test_that("column names take precedence over variables in the calling environment", {
  age <- "trt"
  expect_equal(eval_select(quote(age), nms, env = environment()), "age")
})

test_that("eval_select() supports the tidyselect-style helpers", {
  expect_equal(sel(everything()), nms)
  expect_equal(sel(last_col()), "ttdeath")
  expect_equal(sel(last_col(1)), "death")
  expect_equal(sel(starts_with("t")), c("trt", "ttdeath"))
  expect_equal(sel(starts_with("T", ignore.case = FALSE)), character())
  expect_equal(sel(ends_with("e")), c("age", "stage", "grade", "response"))
  expect_equal(sel(contains("ea")), c("death", "ttdeath"))
  expect_equal(sel(matches("^(age|grade)$")), c("age", "grade"))
  expect_equal(sel(c(starts_with("mark"), "age")), c("marker", "age"))
  expect_equal(sel(where(is.factor), data = trial), c("stage", "grade"))
  expect_equal(sel(where(is.numeric), data = trial), c("age", "marker", "response", "death", "ttdeath"))
})

test_that("eval_select() resolves the all_*() selectors against metadata", {
  expect_equal(sel(all_continuous(), meta = meta), c("age", "marker", "ttdeath"))
  expect_equal(sel(all_categorical(), meta = meta), c("trt", "stage", "grade", "response", "death"))
  expect_equal(sel(all_categorical(dichotomous = FALSE), meta = meta), c("trt", "stage", "grade"))
  expect_equal(sel(all_dichotomous(), meta = meta), c("response", "death"))
  expect_equal(sel(all_continuous2(), meta = meta), character())
  expect_equal(sel(c(all_dichotomous(), "age"), meta = meta), c("response", "death", "age"))
  expect_equal(sel(-all_continuous(), meta = meta), c("trt", "stage", "grade", "response", "death"))
  selector <- all_continuous()
  expect_equal(eval_select(selector, nms, meta = meta), c("age", "marker", "ttdeath"))
  expect_equal(eval_select(quote(selector), nms, env = environment(), meta = meta), c("age", "marker", "ttdeath"))
})

test_that("all_stat_cols() and all_tests() select table columns", {
  cols <- c("variable", "label", "stat_0", "stat_1", "stat_2", "stat_1_1", "p.value")
  expect_equal(eval_select(quote(all_stat_cols()), cols), c("stat_0", "stat_1", "stat_2", "stat_1_1"))
  expect_equal(eval_select(quote(all_stat_cols(FALSE)), cols), c("stat_1", "stat_2", "stat_1_1"))
  meta_tests <- data.frame(name = c("age", "grade"), test_name = c("t.test", "chisq.test"))
  expect_equal(eval_select(quote(all_tests("t.test")), c("age", "grade"), meta = meta_tests), "age")
  expect_equal(eval_select(quote(all_tests(c("t.test", "chisq.test"))), c("age", "grade"), meta = meta_tests), c("age", "grade"))
})

test_that("selectors print and validate their arguments", {
  expect_snapshot(print(all_continuous()))
  expect_snapshot(all_continuous(continuous2 = NA), error = TRUE)
  expect_snapshot(all_tests(1), error = TRUE)
})

test_that("eval_select() errors are informative", {
  expect_snapshot(sel(nope), error = TRUE)
  expect_snapshot(sel(c(age, "nope", "also")), error = TRUE)
  expect_snapshot(sel(all_continuous()), error = TRUE)
  expect_snapshot(eval_select(quote(all_tests("t.test")), nms, meta = meta), error = TRUE)
  expect_snapshot(sel(!age), error = TRUE)
  expect_snapshot(sel(age & grade), error = TRUE)
  expect_snapshot(sel(where(is.numeric)), error = TRUE)
  expect_snapshot(sel(20), error = TRUE)
  expect_snapshot(sel(mean), error = TRUE)
  expect_snapshot(sel(c(TRUE, FALSE)), error = TRUE)
  expect_snapshot(eval_select(quote(all_of(c("age", "nope"))), nms), error = TRUE)
  expect_snapshot(eval_select(quote(stop("boom")), nms, arg = "include"), error = TRUE)
  expect_snapshot(sel(age | grade), error = TRUE)
  mixed <- c(1, -2)
  expect_snapshot(sel(mixed), error = TRUE)
  expect_snapshot(sel(c(mixed)), error = TRUE)
  with_na <- c(1, NA)
  expect_snapshot(sel(with_na), error = TRUE)
  expect_snapshot(sel(all_of(20)), error = TRUE)
  expect_snapshot(sel(any_of(1)), error = TRUE)
  expect_snapshot(everything(), error = TRUE)
})

test_that("a list of selections is flattened", {
  expect_equal(sel(list("age", 5)), c("age", "grade"))
})

test_that("a full-length logical vector selects columns as a mask", {
  mask <- seq_along(nms) %in% c(1, 3)
  expect_equal(sel(mask), nms[c(1, 3)])
  expect_equal(sel(c(mask)), nms[c(1, 3)])
  expect_equal(sel(c(TRUE, rep(FALSE, length(nms) - 1))), nms[1])
})

test_that("a column named like a helper does not break the helper", {
  cols <- c("c", "everything", "x")
  expect_equal(eval_select(quote(c(c, x)), cols), c("c", "x"))
  expect_equal(eval_select(quote(everything()), cols), cols)
  expect_equal(eval_select(quote(everything), cols), "everything")
})

test_that("the regression selectors pick terms by type and contrast", {
  meta <- data.frame(
    name = c("(Intercept)", "age", "grade", "trt", "age:trt"),
    var_type = c("intercept", "continuous", "categorical", "dichotomous", "interaction"),
    contrasts_type = c(NA, NA, "treatment", "sum", NA),
    stringsAsFactors = FALSE
  )
  pick <- function(expr) eval_select(substitute(expr), meta$name, meta = meta)
  expect_equal(pick(all_interaction()), "age:trt")
  expect_equal(pick(all_intercepts()), "(Intercept)")
  expect_equal(pick(all_contrasts()), c("grade", "trt"))
  expect_equal(pick(all_contrasts("treatment")), "grade")
  expect_equal(pick(all_contrasts(c("sum", "poly"))), "trt")
  expect_equal(pick(c(all_categorical(), -all_contrasts("sum"))), "grade")
  expect_equal(pick(all_continuous()), "age")
  expect_snapshot(all_contrasts("fancy"), error = TRUE)
  expect_snapshot(eval_select(quote(all_contrasts()), nms, meta = data.frame(name = nms)), error = TRUE)
  expect_snapshot(eval_select(quote(all_interaction()), nms), error = TRUE)
})

test_that("the selector stubs refuse to run outside a selection", {
  expect_error(all_of("age"), "inside an argument that selects columns")
  expect_error(any_of("age"), "inside an argument that selects columns")
})
