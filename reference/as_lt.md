# Convert an ltsummary table to an lt table

Translates the table body and every styling instruction (header labels,
spanning headers, footnotes, source notes, bold and italic text,
indentation, missing-value symbols, merged columns) into `lt` function
calls. The result is an `lt_tbl` object, so further `lt::lt_*()`
functions can be piped onto it, for example
[`lt::lt_width()`](https://rdrr.io/pkg/lt/man/lt_width.html) or
[`lt::lt_export()`](https://rdrr.io/pkg/lt/man/lt_export.html). This is
the function behind the print method.

## Usage

``` r
as_lt(x, include = everything(), return_calls = FALSE, css = NULL, ...)
```

## Arguments

- x:

  (`ltsummary`)  
  An ltsummary object.

- include:

  ([selector](https://tgerke.github.io/ltsummary/reference/selectors.md))  
  Names of the lt calls to include, e.g. `c("lt", "lt_label")`. The
  `"lt"` call is always included. Run
  `names(as_lt(x, return_calls = TRUE))` to see the available names.

- return_calls:

  (`scalar logical`)  
  When `TRUE`, the list of unevaluated lt calls is returned instead of
  the table.

- css:

  (`character`)  
  Optional stylesheet paths or URLs passed to
  [`lt::lt_css()`](https://rdrr.io/pkg/lt/man/lt_css.html).

- ...:

  Not used.

## Value

An `lt_tbl` object, or a named list of calls when `return_calls = TRUE`.

## See also

Other output:
[`as.data.frame.ltsummary()`](https://tgerke.github.io/ltsummary/reference/as.data.frame.ltsummary.md),
[`as_ltsummary()`](https://tgerke.github.io/ltsummary/reference/as_ltsummary.md),
[`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md),
[`modify_table_body()`](https://tgerke.github.io/ltsummary/reference/modify_table_body.md),
[`modify_table_styling()`](https://tgerke.github.io/ltsummary/reference/modify_table_styling.md),
[`print.ltsummary()`](https://tgerke.github.io/ltsummary/reference/print.ltsummary.md)

## Examples

``` r
tbl <- tbl_summary(trial, by = trt, include = c(age, grade))
as_lt(tbl)

# keep customising with lt
as_lt(tbl) |> lt::lt_width("60%")

names(as_lt(tbl, return_calls = TRUE))
#> [1] "lt"          "lt_label"    "lt_align"    "lt_align_2"  "lt_footnote"
#> [6] "lt_indent"  
```
