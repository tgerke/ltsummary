# Report statistics from a table in text

Extracts a single formatted cell, or a custom combination of statistics,
from a table for use in the prose of a report, e.g. with inline R code
in Quarto:
`` `r inline_text(tbl, variable = "age", column = "Drug A")` ``.

## Usage

``` r
inline_text(
  x,
  variable,
  column = NULL,
  level = NULL,
  pattern = NULL,
  pvalue_fun = label_style_pvalue(prepend_p = TRUE),
  ...
)
```

## Arguments

- x:

  (`ltsummary`)  
  An ltsummary object.

- variable:

  ([selector](https://tgerke.github.io/ltsummary/reference/selectors.md))  
  A single variable of the table.

- column:

  ([selector](https://tgerke.github.io/ltsummary/reference/selectors.md))  
  The column to report: a column of `x$table_body` such as `stat_1` or
  `p.value`, or for tables with a `by` variable one of its levels, e.g.
  `"Drug A"`. Defaults to the overall column `stat_0` when it exists.

- level:

  (`string`)  
  For categorical variables, the level to report.

- pattern:

  (`string`)  
  Template with statistic names in braces. With `column`, the statistics
  computed for that cell can be used, e.g. `"{median} ({p25}, {p75})"`
  or `"{n} / {N} ({p}%)"`; without `column`, the columns of the table
  row can be used, e.g. `"{stat_1} vs. {stat_2}"`.

- pvalue_fun:

  (`function`)  
  Function that formats p-values; by default `"p=0.12"` style.

- ...:

  Not used.

## Value

A string.

## See also

Other output:
[`as.data.frame.ltsummary()`](https://tgerke.github.io/ltsummary/reference/as.data.frame.ltsummary.md),
[`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md),
[`as_ltsummary()`](https://tgerke.github.io/ltsummary/reference/as_ltsummary.md),
[`modify_table_body()`](https://tgerke.github.io/ltsummary/reference/modify_table_body.md),
[`modify_table_styling()`](https://tgerke.github.io/ltsummary/reference/modify_table_styling.md),
[`print.ltsummary()`](https://tgerke.github.io/ltsummary/reference/print.ltsummary.md)

## Examples

``` r
tbl <- tbl_summary(trial, by = trt, include = c(age, grade)) |> add_p()

inline_text(tbl, variable = age, column = "Drug A")
#> [1] "59 (51, 66)"
inline_text(tbl, variable = grade, level = "II", column = "Drug B")
#> [1] "43 (41%)"
inline_text(tbl, variable = age, column = p.value)
#> [1] "p=0.043"
inline_text(tbl, variable = age, column = "Drug A", pattern = "{median} ({p25}-{p75})")
#> [1] "59 (51-66)"
inline_text(tbl, variable = grade, level = "I", pattern = "{stat_1} vs. {stat_2}, {p.value}")
#> [1] "25 (26%) vs. 37 (35%), NA"
```
