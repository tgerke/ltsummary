test_that("extract_braces() returns the names inside braces", {
  expect_equal(extract_braces("{median} ({p25}, {p75})"), list(c("median", "p25", "p75")))
  expect_equal(extract_braces("{n} ({p}%)"), list(c("n", "p")))
  expect_equal(extract_braces(c("{a}", "none")), list("a", character()))
  expect_equal(extract_braces("{stats::mad}"), list("stats::mad"))
})

test_that("sub_braces() substitutes literally and shows NA as text", {
  expect_equal(
    sub_braces("{median} ({p25}, {p75})", list(median = "46", p25 = "37", p75 = "59")),
    "46 (37, 59)"
  )
  expect_equal(sub_braces("{n} ({p}%)", list(n = "12", p = "34", p25 = "x")), "12 (34%)")
  expect_equal(sub_braces("{mean} ({sd})", list(mean = NA, sd = "1.2")), "NA (1.2)")
  expect_equal(sub_braces("{mean}", list(mean = numeric())), "")
  expect_equal(sub_braces("no braces", list(a = "1")), "no braces")
})

test_that("glue_lite() evaluates expressions against data with an enclosure", {
  expect_equal(glue_lite("**{level}**  \nN = {n}", list(level = "Drug A", n = 98)), "**Drug A**  \nN = 98")
  expect_equal(glue_lite("N = {style_number(N)}", list(N = 1234)), "N = 1,234")
  cutoff <- 2
  expect_equal(glue_lite("{n * cutoff}", list(n = 3), env = environment()), "6")
  expect_equal(glue_lite("plain", list()), "plain")
  expect_equal(glue_lite(c("{a}", "{b}"), list(a = 1, b = "x")), c("1", "x"))
  expect_equal(glue_lite(NA_character_, list()), NA_character_)
})

test_that("glue_lite() surfaces evaluation errors", {
  expect_error(glue_lite("{nope}", list(a = 1)), "nope")
})
