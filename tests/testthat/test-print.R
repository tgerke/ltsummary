test_that("print() renders through lt and returns the object invisibly", {
  x <- tbl_summary(trial, include = c(age, grade))
  withr::local_options(viewer = function(url, ...) invisible(NULL))
  expect_invisible(print(x))
  expect_identical(print(x), x)
  expect_snapshot(print(x, print_engine = "data.frame"))
  withr::local_options(ltsummary.print_engine = "data.frame")
  expect_snapshot(print(x))
  expect_snapshot(print(x, print_engine = "gt"), error = TRUE)
})

test_that("print() writes the HTML into the document while knitting", {
  skip_if_not_installed("knitr")
  x <- tbl_summary(trial, include = c(age, grade))
  withr::local_options(knitr.in.progress = TRUE, viewer = function(url, ...) stop("viewer opened"))
  out <- capture.output(res <- print(x))
  expect_identical(res, x)
  expect_match(paste(out, collapse = "\n"), "window.LT", fixed = TRUE)
})

test_that("format() returns the HTML", {
  x <- tbl_summary(trial, include = age)
  html <- format(x, assets = FALSE)
  expect_type(unclass(html), "character")
  expect_match(html, "<script>", fixed = TRUE)
  expect_match(html, "Characteristic", fixed = TRUE)
  expect_false(grepl("lt.js", html, fixed = TRUE))
})

test_that("knit_print(), record_print(), and pkgdown_print() methods return renderable output", {
  skip_if_not_installed("knitr")
  x <- tbl_summary(trial, include = age)
  expect_s3_class(knitr::knit_print(x), "knit_asis")
  out <- pkgdown_print.ltsummary(x)
  expect_s3_class(out, "html")
  expect_true(isTRUE(attr(out, "html")))
  expect_match(as.character(out), "<script>", fixed = TRUE)
  expect_invisible(pkgdown_print.ltsummary(x, visible = FALSE))
})
