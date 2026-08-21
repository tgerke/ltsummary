tbl <- tbl_summary(trial, by = trt, include = c(age, grade, response)) |> add_p() |> add_overall()

test_that("inline_text() returns formatted cells by column, by level, and by default", {
  expect_equal(inline_text(tbl, variable = age, column = "Drug A"), "59 (51, 66)")
  expect_equal(inline_text(tbl, variable = "age", column = stat_1), "59 (51, 66)")
  expect_equal(inline_text(tbl, variable = age, column = "Drug B"), "62 (54, 71)")
  expect_equal(inline_text(tbl, variable = age), "60 (53, 68)")
  expect_equal(inline_text(tbl, variable = grade, level = "II", column = "Drug B"), "43 (41%)")
  expect_equal(inline_text(tbl, variable = response, column = "Drug A"), "22 (24%)")
  expect_equal(inline_text(tbl, variable = grade, column = "p.value"), "p=0.3")
  expect_equal(
    inline_text(tbl, variable = age, column = p.value, pvalue_fun = label_style_pvalue(digits = 3)),
    "0.043"
  )
  expect_equal(inline_text(tbl_summary(trial, include = age), variable = age), "60 (53, 68)")
})

test_that("inline_text() patterns use cell statistics or row columns", {
  expect_equal(
    inline_text(tbl, variable = age, column = "stat_0", pattern = "{median} [{p25}-{p75}]; n={N_nonmiss}"),
    "60 [53-68]; n=189"
  )
  expect_equal(inline_text(tbl, variable = grade, level = "II", column = "Drug A", pattern = "{n} of {N} ({p}%)"), "40 of 95 (42%)")
  expect_equal(inline_text(tbl, variable = age, column = "Drug A", pattern = "{median}; {p.value}"), "59; p=0.043")
  # without a level, a categorical cell exposes the variable-level statistics only
  expect_equal(inline_text(tbl, variable = grade, column = "Drug A", pattern = "{N_obs} ({N_miss} missing)"), "95 (0 missing)")
  two_col <- tbl_summary(trial, by = trt, include = c(age, grade)) |> add_p()
  expect_equal(
    inline_text(two_col, variable = age, pattern = "{stat_1} vs {stat_2}; {p.value}"),
    "59 (51, 66) vs 62 (54, 71); p=0.043"
  )
  expect_equal(inline_text(two_col, variable = grade, level = "I", pattern = "{stat_1} vs {stat_2}"), "25 (26%) vs 37 (35%)")
  expect_equal(inline_text(two_col, variable = age, pattern = "{label}: {stat_1}"), "Age: 59 (51, 66)")
})

test_that("inline_text() works with non-syntactic variable names", {
  d <- data.frame(`my var` = c(1, 2, 3, 10), `2020` = c("a", "a", "b", "b"), check.names = FALSE)
  x <- tbl_summary(d, by = `2020`, include = `my var`, type = `my var` ~ "continuous")
  expect_equal(inline_text(x, variable = `my var`, column = "a"), "1.50 (1.00, 2.00)")
  expect_equal(inline_text(x, variable = "my var", column = "b", pattern = "{median} of {N_nonmiss}"), "6.50 of 2")
})

test_that("inline_text() validates its input", {
  two_col <- tbl_summary(trial, by = trt, include = c(age, grade))
  expect_snapshot(inline_text(two_col, variable = age), error = TRUE)
  expect_snapshot(inline_text(tbl, variable = grade, level = "IV", column = "Drug A"), error = TRUE)
  expect_snapshot(inline_text(tbl, variable = age, column = "Drug A", pattern = "{nope}"), error = TRUE)
  expect_snapshot(inline_text(tbl, variable = nope, column = "Drug A"), error = TRUE)
  expect_snapshot(inline_text(tbl, variable = c(age, grade), column = "Drug A"), error = TRUE)
  expect_snapshot(inline_text(tbl, variable = age, column = c(stat_1, stat_2)), error = TRUE)
  expect_snapshot(inline_text(tbl, column = "Drug A"), error = TRUE)
  expect_snapshot(inline_text(tbl, variable = age, column = "Drug C"), error = TRUE)
  expect_snapshot(inline_text(tbl, variable = grade, level = "II", column = "p.value", pattern = "{n}"), error = TRUE)
  expect_snapshot(inline_text(tbl, variable = grade, level = "IV", column = "Drug A", pattern = "{n}"), error = TRUE)
  expect_snapshot(inline_text(tbl, variable = grade, level = "II", column = "label", pattern = "{n}"), error = TRUE)
  expect_snapshot(inline_text(tbl, variable = age, level = "II", column = "Drug A", pattern = "{median}"), error = TRUE)
  expect_snapshot(inline_text(mtcars, variable = mpg), error = TRUE)
  # a variable that appears twice: the first label row is used, with a message
  doubled <- modify_table_body(two_col, function(body) rbind(body, body[body$variable == "age", ]))
  expect_snapshot(out <- inline_text(doubled, variable = age, column = "Drug A"))
  expect_equal(out, "59 (51, 66)")
  duplicated_level <- modify_table_body(two_col, function(body) rbind(body, body[body$label == "II", ]))
  expect_snapshot(inline_text(duplicated_level, variable = grade, level = "II", column = "Drug A"), error = TRUE)
})
