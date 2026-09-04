styled_tbl <- function() {
  x <- tbl_summary(trial, by = trt, include = c(age, grade))
  x <- .modify_table_styling(x, "label", rows = rows_predicate(quote(row_type == "label")), text_format = "bold")
  x <- .modify_table_styling(x, "label", rows = rows_predicate(quote(row_type == "level")), text_format = "italic")
  x <- .modify_table_styling(x, c("stat_1", "stat_2"), spanning_header = "**Treatment**")
  x <- .modify_table_styling(x, "stat_1", rows = rows_predicate(quote(row_type == "missing")), footnote = "Cell note")
  x <- .modify_table_styling(x, "stat_2", footnote_abbrev = "IQR = interquartile range")
  x <- .modify_table_styling(x, "stat_1", footnote_abbrev = "CI = confidence interval")
  x$table_styling$caption <- structure("Table 1", text_interpret = "md")
  x <- append_styling(x, "source_note", data.frame(id = 1L, source_note = "Source: *trial*", text_interpret = "md", remove = FALSE))
  x
}

test_that("as_lt() returns an lt table built from named calls", {
  x <- styled_tbl()
  tbl <- as_lt(x)
  expect_s3_class(tbl, "lt_tbl")
  expect_equal(names(tbl$data), c("label", "stat_1", "stat_2"))
  expect_false(anyNA(unlist(tbl$data)))
  calls <- as_lt(x, return_calls = TRUE)
  expect_type(calls, "list")
  expect_true(all(vapply(calls, is.call, logical(1))))
  expect_equal(
    names(calls),
    c("lt", "lt_label", "lt_align", "lt_align_2", "lt_spanner", "lt_header", "lt_footnote",
      "lt_footnote_2", "lt_note", "lt_note_2", "lt_indent", "lt_style", "lt_style_2")
  )
  expect_snapshot(snap_lt(x))
})

test_that("each styling feature reaches the lt spec", {
  x <- tbl_summary(trial, by = trt, include = c(age, grade), missing = "no")
  # spanner footnote, a footnote on a spanner that exists
  expect_snapshot(snap_lt(
    modify_spanning_header(x, all_stat_cols() ~ "**Arm**") |>
      modify_footnote_spanning_header("Randomized", columns = stat_1) |>
      modify_column_hide(stat_2),
    include = c(lt_spanner, starts_with("lt_footnote"))
  ))
  # missing symbol and merged columns are applied to the data, not as ops
  merged <- add_p(x) |>
    modify_column_unhide(statistic) |>
    modify_column_merge("{statistic} ({p.value})", rows = !is.na(statistic)) |>
    modify_missing_symbol("—", columns = statistic, rows = row_type == "level")
  expect_snapshot(snap_lt(merged, include = lt_label))
  # html and verbatim text, and a stylesheet
  expect_snapshot(snap_lt(
    modify_header(x, label = "<em>Variable</em>", text_interpret = "html") |>
      modify_footnote_header("**not markdown**", columns = stat_1, text_interpret = "none") |>
      modify_source_note("<b>raw</b>", text_interpret = "html") |>
      modify_abbreviation("N = number", text_interpret = "none"),
    include = c(lt_label, starts_with("lt_footnote"), starts_with("lt_note"), lt_css),
    css = "https://example.com/tables.css"
  ))
})

test_that("labels with HTML characters are escaped once", {
  d <- data.frame(`x&y` = c("p<q", "p<q", "r"), check.names = FALSE)
  attr(d$`x&y`, "label") <- "Less < more & co"
  x <- tbl_summary(d, include = `x&y`) |>
    modify_header(stat_0 = "**N = {N} & co**") |>
    modify_caption("Cap <i>tion</i> & co") |>
    modify_footnote_header("a < b", columns = stat_0)
  spec <- format(as_lt(x), assets = FALSE)
  # body cells are raw: lt escapes them when it renders
  expect_equal(as_lt(x)$data$label, c("Less < more & co", "p<q", "r"))
  expect_equal(lengths(regmatches(spec, gregexpr("N = 3 &amp; co", spec, fixed = TRUE))), 1L)
  expect_false(grepl("&amp;amp;", spec, fixed = TRUE))
  expect_true(grepl("Cap &lt;i&gt;tion&lt;/i&gt; &amp; co", spec, fixed = TRUE))
  expect_true(grepl("a &lt; b", spec, fixed = TRUE))
  html <- modify_caption(x, "Cap <i>tion</i>", text_interpret = "html")
  expect_true(grepl("Cap <i>tion</i>", format(as_lt(html), assets = FALSE), fixed = TRUE))
})

test_that("as_lt() include= subsets the calls and css= adds a stylesheet", {
  x <- styled_tbl()
  expect_equal(names(as_lt(x, include = lt_label, return_calls = TRUE)), c("lt", "lt_label"))
  expect_equal(names(as_lt(x, include = c("lt_style", "lt_note"), return_calls = TRUE)), c("lt", "lt_note", "lt_style"))
  plain <- as_lt(x, include = "lt")
  expect_equal(length(plain$ops), 0L)
  expect_null(plain$header)
  calls <- as_lt(x, css = "https://example.com/style.css", return_calls = TRUE)
  expect_true("lt_css" %in% names(calls))
  expect_snapshot(as_lt(mtcars), error = TRUE)
})

test_that("spanners are split into contiguous runs in display order", {
  x <- tbl_summary(trial, by = grade, include = age)
  x <- .modify_table_styling(x, c("stat_1", "stat_3"), spanning_header = "Outer")
  calls <- as_lt(x, return_calls = TRUE)
  spanners <- calls[grepl("^lt_spanner", names(calls))]
  expect_length(spanners, 2L)
  expect_equal(spanners[[1]]$columns, "stat_1")
  expect_equal(spanners[[2]]$columns, "stat_3")
})

test_that("flatten_table_body() applies formatting, merges, symbols, and markers", {
  body <- data.frame(
    label = c("A", "B", "C"),
    est = c(1.23456, NA, 3.5),
    lo = c(0.5, NA, 2),
    hi = c(2, NA, 5),
    stringsAsFactors = FALSE
  )
  x <- new_ltsummary(body)
  x <- .modify_table_styling(x, c("est", "lo", "hi"), hide = FALSE, fmt_fun = label_style_sigfig())
  x <- .modify_table_styling(x, "est", rows = rows_predicate(quote(label == "C")), fmt_fun = label_style_number(digits = 2))
  x <- .modify_table_styling(x, "est", rows = rows_predicate(quote(!is.na(est))),
                             cols_merge_pattern = "{est} ({lo}, {hi})")
  x <- .modify_table_styling(x, "est", missing_symbol = "---")
  x <- .modify_table_styling(x, "label", rows = rows_predicate(quote(label == "A")), text_format = "bold")
  x <- .modify_table_styling(x, "est", rows = rows_predicate(quote(label == "B")), text_format = "italic")
  x <- .modify_table_styling(x, "est", rows = rows_predicate(quote(label == "C")), indent = 4L)
  styling <- finalize_styling(x)
  plain <- flatten_table_body(x, styling)
  expect_equal(plain$est, c("1.2 (0.50, 2.0)", "---", "3.50 (2.0, 5.0)"))
  expect_equal(plain$label, c("A", "B", "C"))
  md <- flatten_table_body(x, styling, markdown_format = TRUE)
  expect_equal(md$label, c("__A__", "B", "C"))
  expect_equal(md$est[2], "_---_")
  lt_body <- flatten_table_body(x, styling, indent = TRUE)
  expect_equal(lt_body$est[3], paste0(strrep("\u00a0", 4), "3.50 (2.0, 5.0)"))
  no_symbol <- flatten_table_body(x, styling, fmt_missing = FALSE)
  expect_equal(no_symbol$est[2], NA_character_)
})

test_that("post formatting runs after formatting and missing symbols", {
  body <- data.frame(label = c("A", "B"), p = c(0.0234, NA), stringsAsFactors = FALSE)
  x <- new_ltsummary(body)
  x <- .modify_table_styling(x, "p", hide = FALSE, fmt_fun = label_style_pvalue())
  x <- append_styling(x, "post_fmt_fun", styling_rows("p", rows = NULL, fmt_fun = function(v) paste0("[", v, "]")))
  expect_equal(flatten_table_body(x)$p, c("[0.023]", "[NA]"))
})

test_that("as.data.frame() mirrors gtsummary's as_tibble()", {
  x <- styled_tbl()
  df <- as.data.frame(x)
  expect_s3_class(df, "data.frame")
  expect_equal(names(df), c("**Characteristic**", "**Drug A**  \nN = 95", "**Drug B**  \nN = 105"))
  expect_equal(df[[1]], c("__Age__", "Unknown", "__Grade__", "_I_", "_II_", "_III_"))
  expect_true(is.na(df[[2]][3]))
  expect_equal(names(as.data.frame(x, col_labels = FALSE)), c("label", "stat_1", "stat_2"))
  y <- .modify_table_styling(x, "stat_1", missing_symbol = "-")
  expect_equal(as.data.frame(y, fmt_missing = TRUE)[[2]][3], "-")
  expect_snapshot(as.data.frame(x, col_labels = "yes"), error = TRUE)
})

test_that("no NA cell reaches lt, whatever lt shows for missing values", {
  # lt 0.4 shows an em dash for NA cells by default; flatten_table_body()
  # blanks them first, so label rows and reference rows stay empty
  x <- tbl_summary(trial, by = trt, include = c(age, grade)) |> add_p()
  expect_false(anyNA(unlist(as_lt(x)$data)))
  m <- tbl_regression(lm(age ~ grade + marker, trial))
  expect_true(anyNA(m$table_body$estimate))
  expect_false(anyNA(unlist(as_lt(m)$data)))
})
