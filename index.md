# ltsummary

ltsummary builds the summary tables that clinical and epidemiological
papers open with: descriptive statistics by treatment arm, with
p-values, overall columns and footnotes. It follows the interface of
[gtsummary](https://www.danieldsjoberg.com/gtsummary/), so
`tbl_summary(trial, by = trt) |> add_p() |> bold_labels()` works the way
you expect, and it renders the result with
[lt](https://github.com/yihui/lt), Yihui Xie’s lightweight grammar of
tables.

The point is the footprint. Installing ltsummary pulls in two packages
beyond base R: lt and xfun. Installing gtsummary pulls in 68, because it
renders through gt, which needs sass, V8 and htmlwidgets. Every
statistic in ltsummary is computed in base R, and the formatted output
is checked against gtsummary 2.5.1 in the test suite.

## Installation

``` r

# install.packages("pak")
pak::pak("tgerke/ltsummary")
```

## Example

``` r

library(ltsummary)

tbl <- trial |>
  tbl_summary(by = trt, include = c(age, marker, grade, response)) |>
  add_overall() |>
  add_p() |>
  bold_labels() |>
  modify_caption("**Table 1. Patient characteristics**")
```

![](reference/figures/README-table.png)

In a knitr, Quarto or litedown document the table is rendered directly;
the image above is for GitHub, which does not run JavaScript. The object
behind the table is a data frame of formatted cells plus a list of
styling instructions, so any cell can be pulled into the text of a
report:

``` r

inline_text(tbl, variable = age, column = "Drug A")
#> [1] "59 (51, 66)"
inline_text(tbl, variable = grade, level = "II", column = "Drug B")
#> [1] "43 (41%)"
inline_text(tbl, variable = age, column = p.value)
#> [1] "p=0.043"
```

[`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md)
returns the lt object itself, so the lt verbs keep working after the
ltsummary ones:

``` r

as_lt(tbl) |>
  lt::lt_width("70%") |>
  lt::lt_export("table1.pdf")
```

## What is implemented

Version 0.1 covers descriptive tables:
[`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
with the `by`, `label`, `statistic`, `digits`, `type`, `value`,
`missing`, `sort`, `percent` and `include` arguments;
[`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md),
[`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md),
[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md) and
[`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md);
the `modify_*()` family for headers, spanning headers, footnotes,
abbreviations, captions, source notes, column visibility, alignment,
indentation, merging and formatting;
[`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
[`bold_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
[`italicize_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
[`italicize_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md)
and
[`bold_p()`](https://tgerke.github.io/ltsummary/reference/bold_p.md);
[`remove_row_type()`](https://tgerke.github.io/ltsummary/reference/remove_row_type.md);
the `style_*()` formatters;
[`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md);
and [`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md)
with print, knitr and data frame methods.

Regression tables (`tbl_regression()`, `tbl_uvregression()`), cross
tables, survival tables and the stack/merge/strata functions are planned
for later releases, in that order.

## Differences from gtsummary

Function names, arguments, defaults and output strings follow gtsummary
2.5.1. Functions that gtsummary has deprecated
([`modify_footnote()`](https://tgerke.github.io/ltsummary/reference/modify_footnote.md),
`modify_column_indent()`, `tbl_split()`) are not mirrored. Beyond that:

- [`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md)
  replaces `as_gt()`, and there are no converters for flextable,
  huxtable or kable.
- Header and footnote text supports a markdown subset (`**bold**`,
  `_italic_`, line breaks) instead of full markdown. Pass HTML with
  `text_interpret = "html"` for anything else.
- Column selection uses a base R implementation of the common tidyselect
  forms (`c(age, grade)`, `-trt`, `starts_with("a")`,
  [`all_continuous()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md))
  rather than tidyselect itself.
- Themes are not implemented yet. Decimal and big marks can be set with
  `options(ltsummary.decimal.mark = ",")`.

## Design notes

Decisions that are not obvious from the code (why base R, how the object
model mirrors gtsummary, the testing policy, which gtsummary version is
the reference) are recorded in
[`decisions/`](https://tgerke.github.io/ltsummary/decisions/).
