nms <- c("age", "marker", "grade")
meta <- data.frame(name = nms, var_type = c("continuous", "continuous", "categorical"))

test_that("resolve_formula_list() accepts NULL, a formula, lists, and named lists", {
  expect_equal(resolve_formula_list(NULL, nms), list())
  expect_equal(resolve_formula_list(age ~ "Age", nms), list(age = "Age"))
  expect_equal(
    resolve_formula_list(list(age ~ "Age", grade ~ "Grade"), nms),
    list(age = "Age", grade = "Grade")
  )
  expect_equal(resolve_formula_list(list(age = "Age", grade = "Grade"), nms), list(age = "Age", grade = "Grade"))
  expect_equal(resolve_formula_list(list(age = "Age", grade ~ "Grade"), nms), list(age = "Age", grade = "Grade"))
})

test_that("resolve_formula_list() resolves selectors and strings on the left-hand side", {
  expect_equal(
    resolve_formula_list(list(all_continuous() ~ "{mean}"), nms, meta = meta),
    list(age = "{mean}", marker = "{mean}")
  )
  expect_equal(
    resolve_formula_list(list(c("age", "grade") ~ 1), nms),
    list(age = 1, grade = 1)
  )
  expect_equal(resolve_formula_list(list(everything() ~ 2L), nms), list(age = 2L, marker = 2L, grade = 2L))
  expect_equal(resolve_formula_list(~2L, nms), list(age = 2L, marker = 2L, grade = 2L))
  expect_equal(resolve_formula_list(list(~"x", age ~ "A"), nms), list(age = "A", marker = "x", grade = "x"))
  expect_equal(resolve_formula_list(list(c(age, marker) ~ c(1, 2)), nms), list(age = c(1, 2), marker = c(1, 2)))
})

test_that("later entries win and unknown names are ignored", {
  expect_equal(
    resolve_formula_list(list(age ~ "A", everything() ~ "B"), nms),
    list(age = "B", marker = "B", grade = "B")
  )
  expect_equal(
    resolve_formula_list(list(everything() ~ "B", age ~ "A"), nms),
    list(age = "A", marker = "B", grade = "B")
  )
  expect_equal(resolve_formula_list(list(nope = "x", age = "A"), nms), list(age = "A"))
})

test_that("right-hand sides are evaluated in the formula environment", {
  lbl <- "Age (years)"
  expect_equal(resolve_formula_list(list(age ~ lbl), nms), list(age = "Age (years)"))
  f <- resolve_formula_list(list(age ~ label_style_number(1)), nms)
  expect_type(f$age, "closure")
  expect_equal(f$age(1.25), "1.3")
  expect_equal(resolve_formula_list(list(age ~ NULL), nms), list(age = NULL))
})

test_that("resolve_formula_list() rejects malformed input", {
  expect_snapshot(resolve_formula_list("Age", nms, arg = "label"), error = TRUE)
  expect_snapshot(resolve_formula_list(list("Age"), nms, arg = "label"), error = TRUE)
  expect_snapshot(resolve_formula_list(list(nope ~ "Age"), nms, arg = "label"), error = TRUE)
})

test_that("check_formula_list_values() and fill_formula_defaults() work", {
  x <- list(age = "A", grade = 1)
  expect_snapshot(check_formula_list_values(x, "label", is.character, "a string"), error = TRUE)
  expect_invisible(check_formula_list_values(list(age = "A"), "label", is.character, "a string"))
  expect_equal(fill_formula_defaults(list(grade = "G"), nms, "D"), list(age = "D", marker = "D", grade = "G"))
  expect_equal(
    fill_formula_defaults(list(), nms, function(nm) toupper(nm)),
    list(age = "AGE", marker = "MARKER", grade = "GRADE")
  )
  expect_equal(fill_formula_defaults(list(age = NULL, marker = 1), nms, 0), list(age = 0, marker = 1, grade = 0))
})
