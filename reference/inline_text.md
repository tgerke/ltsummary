# Report statistics from tables inline

Extracts and returns statistics from a
[`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md),
[`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md)
or
[`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md)
table for inline reporting in a Quarto or R Markdown document, so the
sentence "The median age was
`` `r inline_text(tbl, variable = age, column = "Drug A")` `` years"
updates with the data. See the [inline_text()
tutorial](https://tgerke.github.io/ltsummary/articles/inline_text.html)
for detailed examples.

## Usage

``` r
inline_text(
  x,
  variable,
  column = NULL,
  level = NULL,
  pattern = NULL,
  pvalue_fun = label_style_pvalue(prepend_p = TRUE),
  estimate_fun = NULL,
  ...
)
```

## Arguments

- x:

  (`ltsummary`)  
  A table created with
  [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md),
  [`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md)
  or
  [`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md).

- variable:

  ([selector](https://tgerke.github.io/ltsummary/reference/select_helpers.md))  
  A single variable of the table.

- column:

  ([selector](https://tgerke.github.io/ltsummary/reference/select_helpers.md))  
  For `tbl_summary` tables, the column of `x$table_body` to return, e.g.
  `stat_1` or `p.value`. The level of the `by` variable can be passed
  instead of the column name, e.g. `"Drug A"`. Defaults to the overall
  column `stat_0` when the table has one.

- level:

  (`string`)  
  For categorical variables, the level to report.

- pattern:

  (`string`)  
  A glue-style pattern with statistic names in curly braces. For
  `tbl_summary` tables with `column`, the statistics computed for that
  cell are available, e.g. `"{median} ({p25}, {p75})"` or
  `"{n}/{N} ({p}%)"`. Without `column`, the columns of the table row are
  available instead, e.g. `"{stat_1} vs. {stat_2} ({p.value})"`. For
  regression tables the columns of the row are available, plus
  `conf.level`; the default pattern is
  `"{estimate} ({conf.level*100}% CI {conf.low}, {conf.high}; {p.value})"`.

- pvalue_fun:

  (`function`)  
  Function that formats p-values. Default is
  `label_style_pvalue(prepend_p = TRUE)`, which gives `"p=0.12"` and
  `"p<0.001"`.

- estimate_fun:

  (`function`)  
  For regression tables, the function that formats the estimate and
  confidence limits. Default is the function the table was built with.

- ...:

  Not used.

## Value

A string.

## See also

Other output:
[`as.data.frame.ltsummary()`](https://tgerke.github.io/ltsummary/reference/as.data.frame.ltsummary.md),
[`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md),
[`print.ltsummary()`](https://tgerke.github.io/ltsummary/reference/print.ltsummary.md)

## Examples

``` r
t1 <- trial |>
  tbl_summary(by = trt, include = c(age, grade)) |>
  add_p()

# Example 1 ----------------------------------
# a cell of the table, by level of `by` or by column name
inline_text(t1, variable = age, column = "Drug A")
#> [1] "59 (51, 66)"
inline_text(t1, variable = grade, level = "I", column = stat_2)
#> [1] "37 (35%)"
inline_text(t1, variable = grade, column = "p.value")
#> [1] "p=0.3"

# Example 2 ----------------------------------
# a pattern of the statistics behind a cell
inline_text(t1, variable = grade, level = "I", column = "Drug A", pattern = "{n}/{N} ({p}%)")
#> [1] "25/95 (26%)"
inline_text(t1, variable = age, column = "Drug B", pattern = "median {median} (IQR {p25} to {p75})")
#> [1] "median 62 (IQR 54 to 71)"

# Example 3 ----------------------------------
# a pattern of the columns of a row
inline_text(t1, variable = age, pattern = "{stat_1} vs. {stat_2} ({p.value})")
#> [1] "59 (51, 66) vs. 62 (54, 71) (p=0.043)"

# Example 4 ----------------------------------
# a regression table: the estimate, interval and p-value of a term
t2 <- glm(response ~ age + grade, trial, family = binomial) |>
  tbl_regression(exponentiate = TRUE)
inline_text(t2, variable = age)
#> [1] "1.00 (95% CI 0.97, 1.03; p=0.9)"
inline_text(t2, variable = grade, level = "III", pattern = "OR {estimate}; {p.value}")
#> [1] "OR 2.45; p=0.058"
```
