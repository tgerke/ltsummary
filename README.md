
<!-- README.md is generated from README.Rmd. Please edit that file -->

# ltsummary

<!-- badges: start -->

[![R-CMD-check](https://github.com/tgerke/ltsummary/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/tgerke/ltsummary/actions/workflows/R-CMD-check.yaml)
[![pkgdown](https://github.com/tgerke/ltsummary/actions/workflows/pkgdown.yaml/badge.svg)](https://tgerke.github.io/ltsummary/)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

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
renders through gt, which needs sass, V8 and htmlwidgets. In a validated
computing environment every package in that tree is a risk assessment to
write and an upgrade to keep under change control, so the difference
outlasts install time. Every statistic in ltsummary is computed in base
R and tested against the matching `stats::` call or hand arithmetic
executed in the test suite, and parity with gtsummary 2.7.0 is verified
cell for cell whenever gtsummary and broom are installed. The
[validation
article](https://tgerke.github.io/ltsummary/articles/validation.html)
collects the evidence for a package risk assessment.

ltsummary is an independent re-implementation of the interface designed
by Daniel D. Sjoberg and the gtsummary authors. Function names,
arguments, defaults and output strings follow gtsummary deliberately,
and so do the wording of the reference pages and the structure of the
articles, so that gtsummary’s documentation applies here too. ltsummary
is not affiliated with or endorsed by the gtsummary project. One family
goes beyond gtsummary: `tbl_rift()` follows the design vocabulary of
Konrad Stopsack’s [rifttable](https://stopsack.github.io/rifttable/)
package, again as an independent implementation that reproduces none of
rifttable’s code or documentation.

## Installation

ltsummary is not on CRAN yet. Install it from GitHub with pak or
remotes; R 4.1 or later is required, because every example uses the
native pipe.

``` r
# install.packages("pak")
pak::pak("tgerke/ltsummary")

# or
# install.packages("remotes")
remotes::install_github("tgerke/ltsummary")
```

The package keeps the experimental badge until it reaches CRAN. Its
functions mirror gtsummary 2.7.0, and their signatures are not expected
to move.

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

<img src="man/figures/README-table.png" alt="" width="100%" />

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

Regression models get the same treatment: `tbl_regression()` summarizes
a fitted `lm`, `glm` or `coxph` model, and `tbl_uvregression()` fits and
stacks one model per variable.

``` r
tbl2 <- glm(response ~ age + grade + trt, trial, family = binomial) |>
  tbl_regression(exponentiate = TRUE) |>
  add_global_p() |>
  bold_labels()
```

<img src="man/figures/README-regression.png" alt="" width="100%" />

## Output formats

HTML is the native format: in a knitr, Quarto or litedown document the
table renders as is. For Word, PDF or typst output, set
`options(lt.lt_static = list(fragment = TRUE, css = FALSE))` at the top
of a Quarto document and Quarto converts the table to a native one
(indentation and bold cells are lost in the conversion).
`lt::lt_export()` writes a table to an HTML, PDF or PNG file, and
`as_lt()` returns the lt object itself, so the lt verbs keep working
after the ltsummary ones:

``` r
as_lt(tbl) |>
  lt::lt_width("70%") |>
  lt::lt_export("table1.pdf")
```

The [Quarto and R Markdown
article](https://tgerke.github.io/ltsummary/articles/quarto.html) covers
each format, and the [validation
article](https://tgerke.github.io/ltsummary/articles/validation.html)
measures the PDF routes against FDA’s PDF specifications for
submissions.

## What is implemented

The package covers descriptive, continuous, cross, survival,
hierarchical and regression tables, and the functions that combine them:

- `tbl_summary()` with the `by`, `label`, `statistic`, `digits`, `type`,
  `value`, `missing`, `missing_text`, `missing_stat`, `sort`, `percent`
  and `include` arguments;
- `add_overall()`, `add_n()`, `add_p()`, `add_difference()`,
  `add_difference_row()`, `add_ci()`, `add_stat()` and
  `add_stat_label()`, and `separate_p_footnotes()`;
- `tbl_continuous()` with its `add_p()`, `add_overall()` and
  `inline_text()` methods;
- `tbl_cross()` with its `add_p()` and `inline_text()` methods;
- `tbl_hierarchical()` and `tbl_hierarchical_count()` for
  adverse-event-style nested tables, with `sort_hierarchical()`,
  `filter_hierarchical()`, `add_overall()` and `add_difference()`;
- `tbl_likert()` (with `add_n()`), `tbl_wide_summary()`, and
  `tbl_custom_summary()` with the `ratio_summary()` and
  `proportion_summary()` helpers;
- `tbl_survfit()` for `survfit` objects, lists of them, or a data frame,
  with `add_p()`, `add_n()` and `add_nevent()`;
- `tbl_rift()`, a results table built from a rifttable-style design
  (counts, risks, rates, survival, and risk ratios and differences,
  odds, rate and hazard ratios, mean differences and survival contrasts
  by exposure level, with strata, joint models and a trend column), with
  the `rift_*()` estimators behind it exported for use in
  `add_difference()` and `tbl_custom_summary()`;
- `tbl_regression()` for `lm`, `glm` and `coxph` models (and any model
  with a tidier) and `tbl_uvregression()`, with `add_global_p()`,
  `add_nevent()`, `add_glance_table()`, `add_glance_source_note()`,
  `combine_terms()`, `add_significance_stars()` and `add_vif()`;
- `tbl_stack()`, `tbl_merge()`, `tbl_strata()`, `tbl_strata2()` and
  `tbl_strata_nested_stack()` to combine tables, and
  `tbl_split_by_rows()` and `tbl_split_by_columns()` to split them;
- `add_q()`, `sort_p()` and `filter_p()`;
- the `modify_*()` family for headers, spanning headers, footnotes,
  abbreviations, captions, source notes, column visibility, alignment,
  indentation, merging and formatting;
- `bold_labels()`, `bold_levels()`, `italicize_labels()`,
  `italicize_levels()` and `bold_p()`, with `remove_row_type()`,
  `add_variable_group_header()` and `tbl_butcher()`;
- the `style_*()` formatters and `inline_text()`;
- themes: `set_ltsummary_theme()`, `with_ltsummary_theme()` and
  `without_ltsummary_theme()`, and the `theme_ltsummary_*()`
  constructors (compact, journal conventions, mean and SD, exploratory
  statistics, and seventeen languages);
- `as_lt()` with print, knitr and data frame methods.

That is the whole gtsummary 2.7.0 surface except the survey and ARD
families and a few functions that need packages outside base R; the
[migration
article](https://tgerke.github.io/ltsummary/articles/migrating-from-gtsummary.html)
lists them. `tbl_rift()` and the `rift_*()` estimators sit beyond that
surface: they have no gtsummary counterpart and mask nothing when
gtsummary or rifttable is attached.

## Differences from gtsummary

Function names, arguments, defaults and output strings follow gtsummary
2.7.0. Functions that gtsummary has deprecated (`modify_footnote()`,
`modify_column_indent()`, `tbl_split()`, `continuous_summary()`) are not
mirrored. Beyond that:

- `as_lt()` replaces `as_gt()`, and there are no converters for
  flextable, huxtable or kable.
- Header and footnote text supports a markdown subset (`**bold**`,
  `_italic_`, line breaks) instead of full markdown. Pass HTML with
  `text_interpret = "html"` for anything else.
- Column selection uses a base R implementation of the common tidyselect
  forms (`c(age, grade)`, `-trt`, `starts_with("a")`,
  `all_continuous()`) rather than tidyselect itself.
- The theme functions carry the ltsummary name: `set_gtsummary_theme()`
  is `set_ltsummary_theme()`, `theme_gtsummary_compact()` is
  `theme_ltsummary_compact()`, and so on. The element names inside a
  theme are gtsummary’s, so a theme list written for gtsummary carries
  over. A few defaults can also be set with options; the [tbl_summary()
  tutorial](https://tgerke.github.io/ltsummary/articles/tbl_summary.html#options)
  lists them, and a theme outranks them.
- `tbl_rift()` and the `rift_*()` estimators are an addition, not a
  mirror. The [tbl_rift()
  tutorial](https://tgerke.github.io/ltsummary/articles/tbl_rift.html)
  describes the design vocabulary and where the numbers differ from
  rifttable’s.

## Design notes

Decisions that are not obvious from the code (why base R, how the object
model mirrors gtsummary, the testing policy, which gtsummary version is
the reference) are recorded in
[`decisions/`](https://github.com/tgerke/ltsummary/tree/main/decisions).
