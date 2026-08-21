tbl <- tbl_summary(trial, by = trt, include = c(age, grade, response)) |> add_p() |> add_overall()
body <- tbl$table_body

test_that("inline_text() returns formatted cells by column, by level, and by default", {
  expect_equal(inline_text(tbl, variable = age, column = "Drug A"), body$stat_1[1])
  expect_equal(inline_text(tbl, variable = "age", column = stat_1), body$stat_1[1])
  expect_equal(inline_text(tbl, variable = age, column = "Drug B"), body$stat_2[1])
  expect_equal(inline_text(tbl, variable = age), body$stat_0[1])
  expect_equal(inline_text(tbl, variable = grade, level = "II", column = "Drug B"), body$stat_2[body$label == "II"])
  expect_equal(inline_text(tbl, variable = response, column = "Drug A"), body$stat_1[body$variable == "response"][1])
  expect_equal(inline_text(tbl, variable = grade, column = "p.value"), style_pvalue(body$p.value[body$variable == "grade"][1], prepend_p = TRUE))
  expect_equal(
    inline_text(tbl, variable = age, column = p.value, pvalue_fun = label_style_pvalue(digits = 3)),
    style_pvalue(body$p.value[1], digits = 3)
  )
  no_by <- tbl_summary(trial, include = age)
  expect_equal(inline_text(no_by, variable = age), no_by$table_body$stat_0[1])
})

test_that("inline_text() patterns use cell statistics or row columns", {
  expect_equal(
    inline_text(tbl, variable = age, column = "stat_0", pattern = "{median} [{p25}-{p75}]; n={N_nonmiss}"),
    "60 [53-68]; n=189"
  )
  expect_equal(inline_text(tbl, variable = grade, level = "II", column = "Drug A", pattern = "{n} of {N} ({p}%)"), "40 of 95 (42%)")
  expect_equal(
    inline_text(tbl, variable = age, column = "Drug A", pattern = "{median}; {p.value}"),
    paste0(sub(" .*", "", body$stat_1[1]), "; ", style_pvalue(body$p.value[1], prepend_p = TRUE))
  )
  two_col <- tbl_summary(trial, by = trt, include = c(age, grade)) |> add_p()
  expect_equal(
    inline_text(two_col, variable = age, pattern = "{stat_1} vs {stat_2}; {p.value}"),
    paste0(body$stat_1[1], " vs ", body$stat_2[1], "; ", style_pvalue(body$p.value[1], prepend_p = TRUE))
  )
  expect_equal(
    inline_text(two_col, variable = grade, level = "I", pattern = "{stat_1} vs {stat_2}"),
    paste0(body$stat_1[body$label == "I"], " vs ", body$stat_2[body$label == "I"])
  )
  expect_equal(inline_text(two_col, variable = age, pattern = "{label}: {stat_1}"), paste0("Age: ", body$stat_1[1]))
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
  expect_snapshot(inline_text(mtcars, variable = mpg), error = TRUE)
})
