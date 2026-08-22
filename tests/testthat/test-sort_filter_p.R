tbl <- tbl_summary(trial, by = trt, include = c(age, marker, grade, response)) |> add_p()

test_that("sort_p() orders variables by their p-value, keeping their rows together", {
  x <- sort_p(tbl)
  b <- x$table_body
  p <- tapply(tbl$table_body$p.value, tbl$table_body$variable, min, na.rm = TRUE)
  expect_equal(unique(b$variable), names(sort(p)))
  expect_equal(b$row_type[b$variable == "grade"], c("label", "level", "level", "level"))
  expect_equal(names(x$call_list), c("tbl_summary", "add_p", "sort_p"))
  q <- add_q(tbl, method = "bonferroni")
  qv <- tapply(q$table_body$q.value, q$table_body$variable, min, na.rm = TRUE)[unique(q$table_body$variable)]
  # ties (q-values capped at 1) keep their original order
  expect_equal(unique(sort_p(q, q = TRUE)$table_body$variable), names(qv)[order(qv)])
  # variables without a p-value go last
  partial <- add_p(tbl_summary(trial, by = trt, include = c(age, marker)), include = marker)
  expect_equal(unique(sort_p(partial)$table_body$variable), c("marker", "age"))
})

test_that("filter_p() keeps the variables at or below the threshold", {
  p <- tapply(tbl$table_body$p.value, tbl$table_body$variable, min, na.rm = TRUE)
  x <- filter_p(tbl, t = 0.1)
  expect_equal(unique(x$table_body$variable), names(p)[p <= 0.1])
  expect_equal(nrow(filter_p(tbl, t = 0)$table_body), 0L)
  expect_equal(unique(filter_p(tbl, t = 1)$table_body$variable), unique(tbl$table_body$variable))
  boundary <- filter_p(tbl, t = unname(p["age"]))
  expect_true("age" %in% boundary$table_body$variable)
  expect_equal(names(x$call_list), c("tbl_summary", "add_p", "filter_p"))
  reg <- glm(response ~ age + grade + trt + marker, trial, family = binomial) |>
    tbl_regression() |>
    add_global_p()
  g <- global_pvalue_fun(reg$inputs$x)
  expect_equal(unique(filter_p(reg, t = 0.5)$table_body$variable), g$term[g$p.value <= 0.5])
})

test_that("sort_p() and filter_p() validate their input", {
  expect_snapshot(sort_p(tbl_summary(trial, include = age)), error = TRUE)
  expect_snapshot(sort_p(tbl, q = TRUE), error = TRUE)
  expect_snapshot(filter_p(tbl, t = "0.05"), error = TRUE)
  expect_snapshot(filter_p(tbl, q = 1), error = TRUE)
  expect_snapshot(sort_p(mtcars), error = TRUE)
})
