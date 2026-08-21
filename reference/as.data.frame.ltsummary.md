# Convert an ltsummary table to a data frame

Returns the formatted table as a plain data frame: formatting functions,
merged columns and hidden columns are applied, bold and italic cells are
wrapped in markdown markers (`__bold__`, `_italic_`), and the column
names are the header labels, as
[`gtsummary::as_tibble()`](https://tibble.tidyverse.org/reference/as_tibble.html)
does.

## Usage

``` r
# S3 method for class 'ltsummary'
as.data.frame(
  x,
  row.names = NULL,
  optional = FALSE,
  ...,
  col_labels = TRUE,
  fmt_missing = FALSE
)
```

## Arguments

- x:

  (`ltsummary`)  
  An ltsummary object.

- row.names, optional:

  Not used.

- ...:

  Not used.

- col_labels:

  (`scalar logical`)  
  Whether to name the columns with their header labels (`TRUE`) or keep
  the `table_body` column names.

- fmt_missing:

  (`scalar logical`)  
  Whether to replace missing values with the symbols set by
  [`modify_missing_symbol()`](https://tgerke.github.io/ltsummary/reference/modify_column.md).

## Value

A data frame.

## See also

Other output:
[`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md),
[`as_ltsummary()`](https://tgerke.github.io/ltsummary/reference/as_ltsummary.md),
[`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md),
[`modify_table_body()`](https://tgerke.github.io/ltsummary/reference/modify_table_body.md),
[`modify_table_styling()`](https://tgerke.github.io/ltsummary/reference/modify_table_styling.md),
[`print.ltsummary()`](https://tgerke.github.io/ltsummary/reference/print.ltsummary.md)

## Examples

``` r
tbl_summary(trial, by = trt, include = c(age, grade)) |>
  as.data.frame()
#>   **Characteristic** **Drug A**  \nN = 95 **Drug B**  \nN = 105
#> 1                Age          59 (51, 66)           62 (54, 71)
#> 2            Unknown                    4                     7
#> 3              Grade                 <NA>                  <NA>
#> 4                  I             25 (26%)              37 (35%)
#> 5                 II             40 (42%)              43 (41%)
#> 6                III             30 (32%)              25 (24%)
```
