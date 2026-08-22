# inline_text() tutorial

## Introduction

This article follows gtsummary’s article of the same name.

A reproducible report quotes its tables in the text, and the numbers in
the text must match the numbers in the table.
[`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
returns a formatted statistic from an ltsummary table as a string, so a
sentence written with inline R code in a Quarto or R Markdown document
updates when the data change.

## Setup

``` r

# pak::pak("tgerke/ltsummary")
library(ltsummary)
```

The examples use the `trial` data set, 200 patients who received one of
two chemotherapies (Drug A or Drug B), with tumor response and death as
the outcomes.

## Inline results from tbl_summary()

First build a summary table with
[`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
(the [tbl_summary()
tutorial](https://tgerke.github.io/ltsummary/articles/tbl_summary.md)
covers the function in detail).

``` r

tab1 <- tbl_summary(trial, by = trt, include = c(marker, stage))
tab1
```

To report the median (Q1, Q3) of the marker level in each group, write
the following inline:

> The median (IQR) marker level in the Drug A and Drug B groups are
> `` `r inline_text(tab1, variable = marker, column = "Drug A")` `` and
> `` `r inline_text(tab1, variable = marker, column = "Drug B")` ``,
> respectively.

Here is how the line appears in the report:

> The median (IQR) marker level in the Drug A and Drug B groups are 0.72
> (0.39, 1.19) and 0.68 (0.29, 1.25), respectively.

The `column` argument takes a level of the `by` variable, as above, or
the name of a column of the table body such as `stat_1`. When the table
has an overall column (from
[`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md),
or a table without `by`), `column` defaults to it.

For a categorical variable, add the `level` argument:

> `` `r inline_text(tab1, variable = stage, level = "T1", column = "Drug B")` ``
> resolves to “24 (23%)”

## P-values

After
[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md), the
p-value of a variable is available through `column = "p.value"`. It is
formatted with `pvalue_fun`, which by default prepends “p”:

``` r

tab2 <- tab1 |> add_p()

inline_text(tab2, variable = marker, column = "p.value")
#> [1] "p=0.5"
inline_text(tab2, variable = stage, column = "p.value", pvalue_fun = label_style_pvalue(digits = 2))
#> [1] "0.22"
```

> The marker levels did not differ between arms
> (`` `r inline_text(tab2, variable = marker, column = "p.value")` ``)
> resolves to “The marker levels did not differ between arms (p=0.5)”.

## Patterns

A cell shows one arrangement of the statistics computed for it;
`pattern` lets you quote them in another. With `column` set, the pattern
draws on the statistics behind that cell: those named in
`tbl_summary(statistic =)` plus the missing-value counts `N_obs`,
`N_miss`, `N_nonmiss`, `p_miss` and `p_nonmiss`.

``` r

inline_text(tab1, variable = marker, column = "Drug A", pattern = "{median} ng/mL (IQR {p25} to {p75}), {N_miss} missing")
#> [1] "0.72 ng/mL (IQR 0.39 to 1.19), 8 missing"
inline_text(tab1, variable = stage, level = "T1", column = "Drug B", pattern = "{n} of {N} patients ({p}%)")
#> [1] "24 of 105 patients (23%)"
```

The statistics are formatted with the same digits as the table. To quote
a statistic that the table does not compute, such as the mean of a
variable shown as a median, include it in `tbl_summary(statistic =)`;
[`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
refuses statistics it does not have rather than computing them on the
side.

Without `column`, the pattern draws on the columns of the table row
instead, which is the way to quote both arms and the p-value in one
phrase. The p-value sits on the variable’s label row, so pair it with
`variable` rather than `level`:

``` r

inline_text(tab2, variable = marker, pattern = "{stat_1} vs. {stat_2} ({p.value})")
#> [1] "0.72 (0.39, 1.19) vs. 0.68 (0.29, 1.25) (p=0.5)"
inline_text(tab2, variable = stage, level = "T4", pattern = "{stat_1} and {stat_2}")
#> [1] "18 (19%) and 32 (30%)"
inline_text(tab2, variable = stage, pattern = "{p.value} across stages")
#> [1] "p=0.2 across stages"
```

## Tips

- Variable and column names can be given bare or as strings:
  `inline_text(tab1, variable = marker, column = "Drug A")` and
  `inline_text(tab1, variable = "marker", column = stat_1)` are both
  fine.
- [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  reads the formatted table, so changes made with
  [`modify_fmt_fun()`](https://tgerke.github.io/ltsummary/reference/modify_fmt_fun.md)
  or `tbl_summary(digits =)` carry through to the text.
- In Quarto, inline code is `` `r inline_text(...)` `` with the knitr
  engine. Keep a table object in a chunk near the top of the document
  and refer to it throughout the text, so every number comes from one
  computation.
