skip_if_not_installed("survival")
library(survival)
used <- trial[complete.cases(trial[c("response", "age", "grade")]), ]
m <- glm(response ~ age + grade, used, family = binomial)

test_that("add_nevent() reports events on label and level rows", {
  x <- add_nevent(tbl_regression(m))
  b <- x$table_body
  expect_equal(names(b)[match("stat_nevent", names(b)) + 1], "estimate")
  expect_equal(b$stat_nevent, c(sum(used$response), sum(used$response), NA, NA, NA))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "stat_nevent"], "**Event N**")
  expect_false(h$hide[h$column == "stat_nevent"])
  expect_equal(as.data.frame(x, col_labels = FALSE)$stat_nevent[1], style_number(sum(used$response)))
  expect_equal(names(x$call_list), c("tbl_regression", "add_nevent"))
  by_level <- add_nevent(tbl_regression(m), location = "level")
  expect_equal(by_level$table_body$stat_nevent, c(sum(used$response), NA, unname(tapply(used$response, used$grade, sum))))
  both <- add_nevent(tbl_regression(m), location = c("label", "level"))
  expect_equal(both$table_body$stat_nevent, c(sum(used$response), sum(used$response), unname(tapply(used$response, used$grade, sum))))
  cox <- coxph(Surv(ttdeath, death) ~ grade, trial)
  expect_equal(add_nevent(tbl_regression(cox), location = "level")$table_body$stat_nevent, c(NA, unname(tapply(trial$death, trial$grade, sum))))
  expect_equal(add_nevent(tbl_regression(cox))$table_body$stat_nevent[1], sum(trial$death))
})

test_that("add_nevent() is refused for models without events and invalid locations", {
  expect_snapshot(add_nevent(tbl_regression(lm(age ~ grade, trial))), error = TRUE)
  expect_snapshot(add_nevent(tbl_regression(m), location = "total"), error = TRUE)
  expect_snapshot(add_nevent(tbl_summary(trial, include = age)), error = TRUE)
  expect_snapshot(add_nevent(mtcars), error = TRUE)
})
