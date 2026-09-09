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
beyond base R: lt and xfun. Installing gtsummary pulls in 62, because it
renders through gt, which needs sass, V8 and htmlwidgets. In a validated
computing environment every package in that tree is a risk assessment to
write and an upgrade to keep under change control, so the difference
outlasts install time. Every statistic in ltsummary is computed in base
R and tested against the matching `stats::` call or hand arithmetic
executed in the test suite, and parity with gtsummary 2.6.1 is verified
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
goes beyond gtsummary:
[`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md)
follows the design vocabulary of Konrad Stopsack’s
[rifttable](https://stopsack.github.io/rifttable/) package, again as an
independent implementation that reproduces none of rifttable’s code or
documentation.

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
functions mirror gtsummary 2.6.1, and their signatures are not expected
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

Regression models get the same treatment:
[`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md)
summarizes a fitted `lm`, `glm` or `coxph` model, and
[`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md)
fits and stacks one model per variable.

``` r

tbl2 <- glm(response ~ age + grade + trt, trial, family = binomial) |>
  tbl_regression(exponentiate = TRUE) |>
  add_global_p() |>
  bold_labels()
```

![](reference/figures/README-regression.png)

## Output formats

HTML is the native format: in a knitr, Quarto or litedown document the
table renders as is. For Word, PDF or typst output, set
`options(lt.lt_static = list(fragment = TRUE, css = FALSE))` at the top
of a Quarto document and Quarto converts the table to a native one
(indentation and bold cells are lost in the conversion).
[`lt::lt_export()`](https://rdrr.io/pkg/lt/man/lt_export.html) writes a
table to an HTML, PDF or PNG file, and
[`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md)
returns the lt object itself, so the lt verbs keep working after the
ltsummary ones:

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

- [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
  with the `by`, `label`, `statistic`, `digits`, `type`, `value`,
  `missing`, `missing_text`, `missing_stat`, `sort`, `percent` and
  `include` arguments;
- [`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md),
  [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md),
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md),
  [`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md),
  [`add_difference_row()`](https://tgerke.github.io/ltsummary/reference/add_difference_row.md),
  [`add_ci()`](https://tgerke.github.io/ltsummary/reference/add_ci.md),
  [`add_stat()`](https://tgerke.github.io/ltsummary/reference/add_stat.md)
  and
  [`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md),
  and
  [`separate_p_footnotes()`](https://tgerke.github.io/ltsummary/reference/separate_p_footnotes.md);
- [`tbl_continuous()`](https://tgerke.github.io/ltsummary/reference/tbl_continuous.md)
  with its
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md),
  [`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md)
  and
  [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  methods;
- [`tbl_cross()`](https://tgerke.github.io/ltsummary/reference/tbl_cross.md)
  with its
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md) and
  [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  methods;
- [`tbl_hierarchical()`](https://tgerke.github.io/ltsummary/reference/tbl_hierarchical.md)
  and
  [`tbl_hierarchical_count()`](https://tgerke.github.io/ltsummary/reference/tbl_hierarchical.md)
  for adverse-event-style nested tables, with
  [`sort_hierarchical()`](https://tgerke.github.io/ltsummary/reference/sort_hierarchical.md),
  [`filter_hierarchical()`](https://tgerke.github.io/ltsummary/reference/filter_hierarchical.md),
  [`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md)
  and
  [`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md);
- [`tbl_likert()`](https://tgerke.github.io/ltsummary/reference/tbl_likert.md)
  (with
  [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md)),
  [`tbl_wide_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_wide_summary.md),
  and
  [`tbl_custom_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_custom_summary.md)
  with the
  [`ratio_summary()`](https://tgerke.github.io/ltsummary/reference/ratio_summary.md)
  and
  [`proportion_summary()`](https://tgerke.github.io/ltsummary/reference/proportion_summary.md)
  helpers;
- [`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md)
  for `survfit` objects, lists of them, or a data frame, with
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md),
  [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md) and
  [`add_nevent()`](https://tgerke.github.io/ltsummary/reference/add_nevent.md);
- [`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md),
  a results table built from a rifttable-style design (counts, risks,
  rates, survival, and risk ratios and differences, odds, rate and
  hazard ratios, mean differences and survival contrasts by exposure
  level, with strata, joint models and a trend column), with the
  `rift_*()` estimators behind it exported for use in
  [`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md)
  and
  [`tbl_custom_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_custom_summary.md);
- [`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md)
  for `lm`, `glm` and `coxph` models (and any model with a tidier) and
  [`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md),
  with
  [`add_global_p()`](https://tgerke.github.io/ltsummary/reference/add_global_p.md),
  [`add_nevent()`](https://tgerke.github.io/ltsummary/reference/add_nevent.md),
  [`add_glance_table()`](https://tgerke.github.io/ltsummary/reference/add_glance_table.md),
  [`add_glance_source_note()`](https://tgerke.github.io/ltsummary/reference/add_glance_table.md),
  [`combine_terms()`](https://tgerke.github.io/ltsummary/reference/combine_terms.md),
  [`add_significance_stars()`](https://tgerke.github.io/ltsummary/reference/add_significance_stars.md)
  and
  [`add_vif()`](https://tgerke.github.io/ltsummary/reference/add_vif.md);
- [`tbl_stack()`](https://tgerke.github.io/ltsummary/reference/tbl_stack.md),
  [`tbl_merge()`](https://tgerke.github.io/ltsummary/reference/tbl_merge.md),
  [`tbl_strata()`](https://tgerke.github.io/ltsummary/reference/tbl_strata.md),
  [`tbl_strata2()`](https://tgerke.github.io/ltsummary/reference/tbl_strata.md)
  and
  [`tbl_strata_nested_stack()`](https://tgerke.github.io/ltsummary/reference/tbl_strata_nested_stack.md)
  to combine tables, and
  [`tbl_split_by_rows()`](https://tgerke.github.io/ltsummary/reference/tbl_split_by_rows.md)
  and
  [`tbl_split_by_columns()`](https://tgerke.github.io/ltsummary/reference/tbl_split_by_rows.md)
  to split them;
- [`add_q()`](https://tgerke.github.io/ltsummary/reference/add_q.md),
  [`sort_p()`](https://tgerke.github.io/ltsummary/reference/sort_p.md)
  and
  [`filter_p()`](https://tgerke.github.io/ltsummary/reference/sort_p.md);
- the `modify_*()` family for headers, spanning headers, footnotes,
  abbreviations, captions, source notes, column visibility, alignment,
  indentation, merging and formatting;
- [`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
  [`bold_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
  [`italicize_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
  [`italicize_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md)
  and
  [`bold_p()`](https://tgerke.github.io/ltsummary/reference/bold_p.md),
  with
  [`remove_row_type()`](https://tgerke.github.io/ltsummary/reference/remove_row_type.md),
  [`add_variable_group_header()`](https://tgerke.github.io/ltsummary/reference/add_variable_group_header.md)
  and
  [`tbl_butcher()`](https://tgerke.github.io/ltsummary/reference/tbl_butcher.md);
- the `style_*()` formatters and
  [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md);
- themes:
  [`set_ltsummary_theme()`](https://tgerke.github.io/ltsummary/reference/set_ltsummary_theme.md),
  [`with_ltsummary_theme()`](https://tgerke.github.io/ltsummary/reference/set_ltsummary_theme.md)
  and
  [`without_ltsummary_theme()`](https://tgerke.github.io/ltsummary/reference/set_ltsummary_theme.md),
  and the `theme_ltsummary_*()` constructors (compact, journal
  conventions, mean and SD, exploratory statistics, and seventeen
  languages);
- [`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md)
  with print, knitr and data frame methods.

That is the whole gtsummary 2.6.1 surface except the survey and ARD
families and a few functions that need packages outside base R; the
[migration
article](https://tgerke.github.io/ltsummary/articles/migrating-from-gtsummary.html)
lists them.
[`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md)
and the `rift_*()` estimators sit beyond that surface: they have no
gtsummary counterpart and mask nothing when gtsummary or rifttable is
attached.

## Differences from gtsummary

Function names, arguments, defaults and output strings follow gtsummary
2.6.1. Functions that gtsummary has deprecated (`modify_footnote()`,
`modify_column_indent()`, `tbl_split()`, `continuous_summary()`) are not
mirrored. Beyond that:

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
- The theme functions carry the ltsummary name: `set_gtsummary_theme()`
  is
  [`set_ltsummary_theme()`](https://tgerke.github.io/ltsummary/reference/set_ltsummary_theme.md),
  `theme_gtsummary_compact()` is
  [`theme_ltsummary_compact()`](https://tgerke.github.io/ltsummary/reference/theme_ltsummary.md),
  and so on. The element names inside a theme are gtsummary’s, so a
  theme list written for gtsummary carries over. A few defaults can also
  be set with options; the [tbl_summary()
  tutorial](https://tgerke.github.io/ltsummary/articles/tbl_summary.html#options)
  lists them, and a theme outranks them.
- [`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md)
  and the `rift_*()` estimators are an addition, not a mirror. The
  [tbl_rift()
  tutorial](https://tgerke.github.io/ltsummary/articles/tbl_rift.html)
  describes the design vocabulary and where the numbers differ from
  rifttable’s.

## Design notes

Decisions that are not obvious from the code (why base R, how the object
model mirrors gtsummary, the testing policy, which gtsummary version is
the reference) are recorded in
[`decisions/`](https://github.com/tgerke/ltsummary/tree/main/decisions).
