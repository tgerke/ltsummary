# The schema is the contract that lets gtsummary examples run verbatim
# (decisions/0006); the values are simulated and differ from gtsummary's.

test_that("trial has the documented schema", {
  expect_s3_class(trial, "data.frame")
  expect_equal(dim(trial), c(200L, 8L))
  expect_equal(names(trial), c("trt", "age", "marker", "stage", "grade", "response", "death", "ttdeath"))
  expect_equal(
    vapply(trial, function(x) class(x)[1], character(1)),
    c(trt = "character", age = "numeric", marker = "numeric", stage = "factor", grade = "factor",
      response = "integer", death = "integer", ttdeath = "numeric")
  )
  expect_equal(
    vapply(trial, function(x) attr(x, "label"), character(1)),
    c(trt = "Chemotherapy Treatment", age = "Age", marker = "Marker Level (ng/mL)", stage = "T Stage",
      grade = "Grade", response = "Tumor Response", death = "Patient Died", ttdeath = "Months to Death/Censor")
  )
  expect_equal(levels(trial$stage), c("T1", "T2", "T3", "T4"))
  expect_equal(levels(trial$grade), c("I", "II", "III"))
  expect_equal(sort(unique(trial$trt)), c("Drug A", "Drug B"))
  expect_equal(colSums(is.na(trial)), c(trt = 0, age = 11, marker = 10, stage = 0, grade = 0, response = 7, death = 0, ttdeath = 0))
  expect_true(all(trial$response %in% c(0L, 1L, NA)))
  expect_true(all(trial$death %in% c(0L, 1L)))
  expect_true(all(trial$ttdeath > 0 & trial$ttdeath <= 24))
  expect_true(all(trial$age >= 18 & trial$age <= 90, na.rm = TRUE))
})

test_that("trial matches the schema of gtsummary::trial", {
  skip_on_cran()
  skip_if_not_installed("gtsummary", "2.7.0")
  gtrial <- gtsummary::trial
  expect_equal(names(trial), names(gtrial))
  expect_equal(lapply(trial, class), lapply(gtrial, class))
  expect_equal(lapply(trial, function(x) attr(x, "label")), lapply(gtrial, function(x) attr(x, "label")))
  expect_equal(lapply(trial, levels), lapply(gtrial, levels))
  expect_false(identical(trial$age, gtrial$age))
})
