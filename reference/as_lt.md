# Convert an ltsummary table to an lt table

Converts an ltsummary object to an `"lt_tbl"` object, that is, a table
created with [`lt::lt()`](https://rdrr.io/pkg/lt/man/lt.html). The
function runs in the background when a table is printed or knit. Call it
yourself to add the formatting available in the [lt
package](https://github.com/yihui/lt): the result accepts any
`lt::lt_*()` function, for example
[`lt::lt_width()`](https://rdrr.io/pkg/lt/man/lt_width.html) to set the
table width or
[`lt::lt_export()`](https://rdrr.io/pkg/lt/man/lt_export.html) to save
the table as HTML, PDF or PNG.

The conversion translates the table body and every styling instruction
(header labels, spanning headers, footnotes, source notes,
abbreviations, bold and italic text, indentation, missing-value symbols,
merged columns) into a sequence of lt calls.
`as_lt(return_calls = TRUE)` returns that sequence, and `include` drops
calls from it.

## Usage

``` r
as_lt(x, include = everything(), return_calls = FALSE, css = NULL, ...)
```

## Arguments

- x:

  (`ltsummary`)  
  An ltsummary object.

- include:

  ([selector](https://tgerke.github.io/ltsummary/reference/select_helpers.md))  
  The lt calls to include, selected by name, e.g. `include = -lt_align`
  to keep lt's default alignment. The `"lt"` call is always included.
  Run `names(as_lt(x, return_calls = TRUE))` to see the names. Default
  is `everything()`.

- return_calls:

  (`scalar logical`)  
  When `TRUE`, the list of unevaluated lt calls is returned instead of
  the table. Default is `FALSE`.

- css:

  (`character`)  
  Optional paths or URLs of stylesheets, passed to
  [`lt::lt_css()`](https://rdrr.io/pkg/lt/man/lt_css.html).

- ...:

  Not used.

## Value

An `lt_tbl` object, or a named list of calls when `return_calls = TRUE`.

## See also

The [Quarto and R Markdown
article](https://tgerke.github.io/ltsummary/articles/quarto.html) for
output formats and saving tables.

Other output:
[`as.data.frame.ltsummary()`](https://tgerke.github.io/ltsummary/reference/as.data.frame.ltsummary.md),
[`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md),
[`print.ltsummary()`](https://tgerke.github.io/ltsummary/reference/print.ltsummary.md)

## Examples

``` r
# Example 1 ----------------------------------
tbl <- trial |>
  tbl_summary(by = trt, include = c(age, grade, response))
as_lt(tbl)

# Example 2 ----------------------------------
# keep customizing with lt functions
as_lt(tbl) |>
  lt::lt_width("60%") |>
  lt::lt_note("Data are simulated")

# Example 3 ----------------------------------
# the lt calls behind the table, and dropping one of them
names(as_lt(tbl, return_calls = TRUE))
#> [1] "lt"          "lt_label"    "lt_align"    "lt_align_2"  "lt_footnote"
#> [6] "lt_indent"  
as_lt(tbl, include = -lt_align)
```
