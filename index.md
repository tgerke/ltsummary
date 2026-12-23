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
beyond the ones that come with R: lt and xfun. Installing gtsummary
pulls in 68, many of them through gt, which needs sass, V8 and
htmlwidgets. In a validated computing environment every package in that
tree has to be installed, pinned, kept compatible with the others and
put through change control when it is upgraded, so the difference
outlasts install time.

The statistics are computed in base R, with the survival package (which
comes with R) for survival curves and Cox models. They are tested
against the matching `stats::` call or hand arithmetic executed in the
test suite, and parity with gtsummary 2.7.0 is verified cell for cell
whenever gtsummary and broom are installed. The [validation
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

![Table 1, patient characteristics: age, marker level, grade and tumor
response for all 200 patients, for Drug A and for Drug B, with a p-value
for each variable and footnotes that name the statistics and the
tests.](reference/figures/README-table.png)

In a knitr, Quarto or litedown document the table is rendered directly;
the images on this page are for GitHub, which does not run JavaScript.
The object behind the table is a data frame of formatted cells plus a
list of styling instructions, so any cell can be pulled into the text of
a report:

``` r

inline_text(tbl, variable = age, column = "Drug A")
#> [1] "59 (51, 66)"
inline_text(tbl, variable = grade, level = "II", column = "Drug B")
#> [1] "43 (41%)"
inline_text(tbl, variable = age, column = p.value)
#> [1] "p=0.043"
```

[`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md)
makes a table of a fitted `lm`, `glm` or `coxph` model, and
[`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md)
fits one model per variable and stacks the results.

``` r

tbl2 <- glm(response ~ age + grade + trt, trial, family = binomial) |>
  tbl_regression(exponentiate = TRUE) |>
  add_global_p() |>
  bold_labels()
```

![Regression table with the odds ratio and 95% confidence interval of
age, grade and treatment, a reference row for the first grade and for
Drug A, and one p-value per
variable.](reference/figures/README-regression.png)

[`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md)
puts counts, rates, survival and hazard ratios by treatment or exposure
in one table. A data frame describes the rows:

``` r

design <- data.frame(
  label = c(
    "Deaths/N",
    "Deaths per 100 person-months (95% CI)",
    "12-month survival (95% CI)",
    "Hazard ratio (95% CI)"
  ),
  type = c("events/total", "rate (ci)", "surv (ci)", "hr"),
  timepoint = c(NA, NA, 12, NA),
  time = "ttdeath",
  event = "death",
  exposure = "trt"
)
tbl3 <- tbl_rift(design, trial, factor = 100, risk_percent = TRUE)
```

![Table with one column for Drug A and one for Drug B. The rows are
deaths over patients, deaths per 100 person-months, 12-month survival
and the hazard ratio, with Drug A as the
reference.](reference/figures/README-rift.png)

## Documentation

- [Getting
  started](https://tgerke.github.io/ltsummary/articles/ltsummary.html)
  takes one table from the first draft to the sentence that quotes it.
- Tutorials cover
  [tbl_summary()](https://tgerke.github.io/ltsummary/articles/tbl_summary.html),
  [tbl_regression()](https://tgerke.github.io/ltsummary/articles/tbl_regression.html),
  [tbl_rift()](https://tgerke.github.io/ltsummary/articles/tbl_rift.html),
  [inline_text()](https://tgerke.github.io/ltsummary/articles/inline_text.html)
  and the [modifier
  functions](https://tgerke.github.io/ltsummary/articles/modify-functions.html).
- The [FAQ and
  gallery](https://tgerke.github.io/ltsummary/articles/gallery.html) has
  a recipe with its output for each common request.
- [Migrating from
  gtsummary](https://tgerke.github.io/ltsummary/articles/migrating-from-gtsummary.html)
  lists what carries over and what differs.

## Output formats

HTML is the native format: in a knitr, Quarto or litedown document the
table renders as is. For Word, PDF or typst output, set
`options(lt.lt_static = list(fragment = TRUE, css = FALSE))` at the top
of a Quarto document and Quarto converts the table to a native one. The
conversion loses the indentation and, in Word and LaTeX, the bold and
italic cells.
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

| Table | Functions |
|----|----|
| Descriptive statistics | [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md), [`tbl_continuous()`](https://tgerke.github.io/ltsummary/reference/tbl_continuous.md), [`tbl_wide_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_wide_summary.md), [`tbl_custom_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_custom_summary.md) |
| Cross tables and survey answers | [`tbl_cross()`](https://tgerke.github.io/ltsummary/reference/tbl_cross.md), [`tbl_likert()`](https://tgerke.github.io/ltsummary/reference/tbl_likert.md) |
| Adverse events and other nested counts | [`tbl_hierarchical()`](https://tgerke.github.io/ltsummary/reference/tbl_hierarchical.md), [`tbl_hierarchical_count()`](https://tgerke.github.io/ltsummary/reference/tbl_hierarchical.md) |
| Survival curves | [`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md) |
| Regression models | [`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md), [`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md) |
| Risks, rates and ratios by exposure | [`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md) |
| Combined and split tables | [`tbl_merge()`](https://tgerke.github.io/ltsummary/reference/tbl_merge.md), [`tbl_stack()`](https://tgerke.github.io/ltsummary/reference/tbl_stack.md), [`tbl_strata()`](https://tgerke.github.io/ltsummary/reference/tbl_strata.md), [`tbl_split_by_rows()`](https://tgerke.github.io/ltsummary/reference/tbl_split_by_rows.md), [`tbl_split_by_columns()`](https://tgerke.github.io/ltsummary/reference/tbl_split_by_rows.md) |

The `add_*()` functions add p-values, differences, confidence intervals,
overall columns and counts. The `modify_*()` functions change headers,
footnotes, captions and formatting.
[`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
quotes a cell in a sentence, and themes set journal conventions and one
of seventeen languages. The [reference
index](https://tgerke.github.io/ltsummary/reference/) lists every
function.

This is the interface of gtsummary 2.7.0 without the survey functions,
the functions that take an ARD, the converters to other table packages
and a few helpers; the [migration
article](https://tgerke.github.io/ltsummary/articles/migrating-from-gtsummary.html)
lists them.
[`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md)
and the `rift_*()` estimators behind it have no gtsummary counterpart,
and they mask nothing when gtsummary or rifttable is attached.

## Differences from gtsummary

Function names, arguments, defaults and output strings follow gtsummary
2.7.0. Functions that gtsummary has deprecated (`modify_footnote()`,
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
