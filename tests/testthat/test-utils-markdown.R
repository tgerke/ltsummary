test_that("escape_html() escapes the four special characters", {
  expect_equal(escape_html("a < b & c > \"d\""), "a &lt; b &amp; c &gt; &quot;d&quot;")
})

test_that("md_to_html() converts the supported subset", {
  expect_equal(md_to_html("**Characteristic**"), "<strong>Characteristic</strong>")
  expect_equal(md_to_html("**Drug A**  \nN = 98"), "<strong>Drug A</strong><br>N = 98")
  expect_equal(md_to_html("**N = 200**"), "<strong>N = 200</strong>")
  expect_equal(md_to_html("_Median_ (IQR)"), "<em>Median</em> (IQR)")
  expect_equal(md_to_html("*Median* (IQR)"), "<em>Median</em> (IQR)")
  expect_equal(md_to_html("line one\nline two"), "line one<br>line two")
})

test_that("md_to_html() leaves underscores inside words and stray asterisks alone", {
  expect_equal(md_to_html("N_miss and p_value"), "N_miss and p_value")
  expect_equal(md_to_html("2 * 3 * 4"), "2 * 3 * 4")
  expect_equal(md_to_html("n (%)"), "n (%)")
})

test_that("md_to_html() escapes before converting", {
  expect_equal(md_to_html("**a < b**"), "<strong>a &lt; b</strong>")
  expect_equal(md_to_html("<b>raw</b>"), "&lt;b&gt;raw&lt;/b&gt;")
})

test_that("strip_markdown() removes the same subset", {
  expect_equal(strip_markdown("**Drug A**  \nN = 98"), "Drug A N = 98")
  expect_equal(strip_markdown("_Median_ and *IQR*"), "Median and IQR")
  expect_equal(strip_markdown("N_miss"), "N_miss")
})

test_that("interpret_text() wraps HTML output in I()", {
  expect_s3_class(interpret_text("**a**", "md"), "AsIs")
  expect_equal(as.character(interpret_text("**a**", "md")), "<strong>a</strong>")
  expect_equal(as.character(interpret_text("<b>a</b>", "html")), "<b>a</b>")
  expect_identical(interpret_text("**a**", "none"), "**a**")
  expect_null(interpret_text(NULL, "md"))
})
