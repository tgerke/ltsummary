# Migrating from gtsummary

ltsummary mirrors gtsummary 2.7.0 on purpose: the same function names,
the same argument names and defaults, the same output strings. Most
gtsummary code runs after changing the
[`library()`](https://rdrr.io/r/base/library.html) call, and
[`as_gt()`](https://www.danieldsjoberg.com/gtsummary/reference/as_gt.html)
becomes
[`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md). This
article shows the same table built with both packages, lists the few
functions that stay out of scope, and explains the few places where
behavior differs.

``` r

library(ltsummary)
library(gtsummary)
```

Both packages ship a `trial` data set with the same columns, but the
simulated values differ, so the examples below use gtsummary’s data for
both tables. Both packages also export
[`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md),
[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md) and
the rest, so the calls are namespaced here; in your own scripts you
would load one package or the other.

``` r

trial <- gtsummary::trial

lt_tbl <- trial |>
  ltsummary::tbl_summary(by = trt, include = c(age, grade, response)) |>
  ltsummary::add_overall() |>
  ltsummary::add_p() |>
  ltsummary::bold_labels()

gt_tbl <- trial |>
  gtsummary::tbl_summary(by = trt, include = c(age, grade, response)) |>
  gtsummary::add_overall() |>
  gtsummary::add_p() |>
  gtsummary::bold_labels()
```

The formatted cells are the same, down to the markdown markers that
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) adds for
bold text:

``` r

identical(as.data.frame(lt_tbl), as.data.frame(gt_tbl))
#> [1] TRUE
all.equal(lt_tbl$table_body$p.value, unname(gt_tbl$table_body$p.value))
#> [1] TRUE
```

And the rendered tables look alike. ltsummary:

``` r

lt_tbl
```

gtsummary:

``` r

gt_tbl
```

[TABLE]

The test suite checks this agreement over a matrix of
[`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
settings, the `add_*()` functions, the `style_*()` formatters and
[`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
whenever gtsummary and broom are installed, so differences are treated
as bugs unless a change in gtsummary is deliberate.

## What carries over

The functions below exist in both packages with the same arguments.
Arguments that gtsummary has deprecated are dropped rather than
mirrored.

| gtsummary | ltsummary |
|----|----|
| [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md) | same |
| [`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md), [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md), [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md), [`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md), [`add_stat()`](https://tgerke.github.io/ltsummary/reference/add_stat.md) | same |
| [`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md), [`add_difference_row()`](https://tgerke.github.io/ltsummary/reference/add_difference_row.md), [`add_ci()`](https://tgerke.github.io/ltsummary/reference/add_ci.md) | same, with the methods that can be computed in base R; see [`?tests`](https://tgerke.github.io/ltsummary/reference/tests.md) and [`?add_ci`](https://tgerke.github.io/ltsummary/reference/add_ci.md) |
| [`tbl_continuous()`](https://tgerke.github.io/ltsummary/reference/tbl_continuous.md) and its [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md), [`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md) and [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md) methods | same, with the tests that can be computed in base R; see [`?add_p_continuous`](https://tgerke.github.io/ltsummary/reference/add_p_continuous.md) |
| [`tbl_cross()`](https://tgerke.github.io/ltsummary/reference/tbl_cross.md) and its [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md) and [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md) methods | same |
| [`tbl_hierarchical()`](https://tgerke.github.io/ltsummary/reference/tbl_hierarchical.md), [`tbl_hierarchical_count()`](https://tgerke.github.io/ltsummary/reference/tbl_hierarchical.md), [`sort_hierarchical()`](https://tgerke.github.io/ltsummary/reference/sort_hierarchical.md), [`filter_hierarchical()`](https://tgerke.github.io/ltsummary/reference/filter_hierarchical.md) and their [`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md) and [`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md) methods | same, counted directly in base R |
| [`tbl_likert()`](https://tgerke.github.io/ltsummary/reference/tbl_likert.md) and its [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md) method | same |
| [`tbl_wide_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_wide_summary.md) | same |
| [`tbl_custom_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_custom_summary.md), [`ratio_summary()`](https://tgerke.github.io/ltsummary/reference/ratio_summary.md), [`proportion_summary()`](https://tgerke.github.io/ltsummary/reference/proportion_summary.md) | same; the deprecated [`continuous_summary()`](https://www.danieldsjoberg.com/gtsummary/reference/continuous_summary.html) is not mirrored |
| [`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md) and its [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md), [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md), [`add_nevent()`](https://tgerke.github.io/ltsummary/reference/add_nevent.md) and [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md) methods | same, as one plain function for `survfit` objects, lists and data frames |
| [`modify_header()`](https://tgerke.github.io/ltsummary/reference/modify_header.md), [`modify_spanning_header()`](https://tgerke.github.io/ltsummary/reference/modify_header.md), [`remove_spanning_header()`](https://tgerke.github.io/ltsummary/reference/modify_header.md), [`show_header_names()`](https://tgerke.github.io/ltsummary/reference/modify_header.md) | same |
| [`modify_footnote_header()`](https://tgerke.github.io/ltsummary/reference/modify_footnote_header.md), [`modify_footnote_body()`](https://tgerke.github.io/ltsummary/reference/modify_footnote_header.md), [`modify_footnote_spanning_header()`](https://tgerke.github.io/ltsummary/reference/modify_footnote_header.md) and the `remove_footnote_*()` functions | same |
| [`modify_abbreviation()`](https://tgerke.github.io/ltsummary/reference/modify_abbreviation.md), [`remove_abbreviation()`](https://tgerke.github.io/ltsummary/reference/modify_abbreviation.md) | same |
| [`modify_caption()`](https://tgerke.github.io/ltsummary/reference/modify_caption.md), [`modify_source_note()`](https://tgerke.github.io/ltsummary/reference/modify_source_note.md), [`remove_source_note()`](https://tgerke.github.io/ltsummary/reference/modify_source_note.md) | same |
| [`modify_column_hide()`](https://tgerke.github.io/ltsummary/reference/modify_column_hide.md), [`modify_column_unhide()`](https://tgerke.github.io/ltsummary/reference/modify_column_hide.md), [`modify_column_alignment()`](https://tgerke.github.io/ltsummary/reference/modify_column_alignment.md), [`modify_indent()`](https://tgerke.github.io/ltsummary/reference/modify_indent.md), [`modify_column_merge()`](https://tgerke.github.io/ltsummary/reference/modify_column_merge.md), [`remove_column_merge()`](https://tgerke.github.io/ltsummary/reference/modify_column_merge.md), [`modify_fmt_fun()`](https://tgerke.github.io/ltsummary/reference/modify_fmt_fun.md), [`modify_post_fmt_fun()`](https://tgerke.github.io/ltsummary/reference/modify_post_fmt_fun.md), [`modify_missing_symbol()`](https://tgerke.github.io/ltsummary/reference/modify_missing_symbol.md) | same |
| [`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md), [`bold_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md), [`italicize_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md), [`italicize_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md), [`bold_p()`](https://tgerke.github.io/ltsummary/reference/bold_p.md), [`modify_bold()`](https://tgerke.github.io/ltsummary/reference/modify_bold_italic.md), [`modify_italic()`](https://tgerke.github.io/ltsummary/reference/modify_bold_italic.md), [`remove_bold()`](https://tgerke.github.io/ltsummary/reference/modify_bold_italic.md), [`remove_italic()`](https://tgerke.github.io/ltsummary/reference/modify_bold_italic.md) | same |
| [`remove_row_type()`](https://tgerke.github.io/ltsummary/reference/remove_row_type.md), [`add_variable_group_header()`](https://tgerke.github.io/ltsummary/reference/add_variable_group_header.md), [`separate_p_footnotes()`](https://tgerke.github.io/ltsummary/reference/separate_p_footnotes.md), [`tbl_butcher()`](https://tgerke.github.io/ltsummary/reference/tbl_butcher.md) | same |
| [`tbl_stack()`](https://tgerke.github.io/ltsummary/reference/tbl_stack.md), [`tbl_merge()`](https://tgerke.github.io/ltsummary/reference/tbl_merge.md) | same |
| [`tbl_split_by_rows()`](https://tgerke.github.io/ltsummary/reference/tbl_split_by_rows.md), [`tbl_split_by_columns()`](https://tgerke.github.io/ltsummary/reference/tbl_split_by_rows.md) | same; the split list has class `"ltsummary_split"` (also `"tbl_split"`) |
| [`tbl_strata()`](https://tgerke.github.io/ltsummary/reference/tbl_strata.md), [`tbl_strata2()`](https://tgerke.github.io/ltsummary/reference/tbl_strata.md), [`tbl_strata_nested_stack()`](https://tgerke.github.io/ltsummary/reference/tbl_strata_nested_stack.md) | same, for data frames; the deprecated `.quiet` is not mirrored |
| [`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md), [`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md) | same, for `lm`, `glm` and `coxph` models; other classes through `tidy_fun` or [`broom::tidy()`](https://generics.r-lib.org/reference/tidy.html) |
| [`add_global_p()`](https://tgerke.github.io/ltsummary/reference/add_global_p.md), [`add_nevent()`](https://tgerke.github.io/ltsummary/reference/add_nevent.md), [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md) on regression tables, [`add_glance_table()`](https://tgerke.github.io/ltsummary/reference/add_glance_table.md), [`add_glance_source_note()`](https://tgerke.github.io/ltsummary/reference/add_glance_table.md), [`glance_fun_s3()`](https://tgerke.github.io/ltsummary/reference/glance_fun_s3.md), [`add_significance_stars()`](https://tgerke.github.io/ltsummary/reference/add_significance_stars.md), [`add_vif()`](https://tgerke.github.io/ltsummary/reference/add_vif.md) | same; the variance inflation factors are computed in base R |
| [`add_q()`](https://tgerke.github.io/ltsummary/reference/add_q.md), [`sort_p()`](https://tgerke.github.io/ltsummary/reference/sort_p.md), [`filter_p()`](https://tgerke.github.io/ltsummary/reference/sort_p.md), [`combine_terms()`](https://tgerke.github.io/ltsummary/reference/combine_terms.md) | same; [`combine_terms()`](https://tgerke.github.io/ltsummary/reference/combine_terms.md)’s deprecated `quiet` is not mirrored |
| [`all_interaction()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md), [`all_intercepts()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md), [`all_contrasts()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md) | same |
| [`style_number()`](https://tgerke.github.io/ltsummary/reference/style_number.md), [`style_percent()`](https://tgerke.github.io/ltsummary/reference/style_percent.md), [`style_pvalue()`](https://tgerke.github.io/ltsummary/reference/style_pvalue.md), [`style_sigfig()`](https://tgerke.github.io/ltsummary/reference/style_sigfig.md), [`style_ratio()`](https://tgerke.github.io/ltsummary/reference/style_ratio.md) and the `label_style_*()` factories | same |
| [`all_continuous()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md), [`all_continuous2()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md), [`all_categorical()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md), [`all_dichotomous()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md), [`all_stat_cols()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md), [`all_tests()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md) | same |
| [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md) | same |
| [`as_gt()`](https://www.danieldsjoberg.com/gtsummary/reference/as_gt.html) | [`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md) |
| [`as_tibble()`](https://tibble.tidyverse.org/reference/as_tibble.html), [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) | [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) |
| [`modify_table_body()`](https://tgerke.github.io/ltsummary/reference/modify_table_body.md), [`modify_table_styling()`](https://tgerke.github.io/ltsummary/reference/modify_table_styling.md), [`as_gtsummary()`](https://www.danieldsjoberg.com/gtsummary/reference/as_gtsummary.html) | same; [`as_gtsummary()`](https://www.danieldsjoberg.com/gtsummary/reference/as_gtsummary.html) is [`as_ltsummary()`](https://tgerke.github.io/ltsummary/reference/as_ltsummary.md) |
| [`modify_footnote()`](https://www.danieldsjoberg.com/gtsummary/reference/deprecated_modify_footnote.html), [`modify_column_indent()`](https://www.danieldsjoberg.com/gtsummary/reference/deprecated.html), [`tbl_split()`](https://www.danieldsjoberg.com/gtsummary/reference/deprecated.html), [`continuous_summary()`](https://www.danieldsjoberg.com/gtsummary/reference/continuous_summary.html) (deprecated in gtsummary) | not mirrored; use the replacements gtsummary recommends |

Every other function of gtsummary 2.7.0 exists here with the same
arguments, apart from the ones listed next and one argument:
[`assign_summary_type()`](https://tgerke.github.io/ltsummary/reference/assign_summary_type.md)
does not have `dichotomous_values`.

Not available:

- Survey data:
  [`tbl_svysummary()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_svysummary.html),
  [`tbl_svycontinuous()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_svycontinuous.html)
  and the survey methods of the other functions.
- Tables built from an ARD: the `tbl_ard_*()` functions,
  [`gather_ard()`](https://www.danieldsjoberg.com/gtsummary/reference/gather_ard.html),
  [`update_header_stats()`](https://www.danieldsjoberg.com/gtsummary/reference/update_header_stats.html),
  and the `brdg_*()` and `pier_*()` functions behind them.
- Comparison methods that need emmeans or lme4: `emmeans`, `lme4` and
  `ancova_lme4`.
- Regression models that need lme4, mice or other packages to tidy, and
  the functions that prepare them:
  [`pool_and_tidy_mice()`](https://www.danieldsjoberg.com/gtsummary/reference/custom_tidiers.html),
  [`tidy_robust()`](https://www.danieldsjoberg.com/gtsummary/reference/custom_tidiers.html),
  [`tidy_bootstrap()`](https://www.danieldsjoberg.com/gtsummary/reference/custom_tidiers.html),
  [`tidy_gam()`](https://www.danieldsjoberg.com/gtsummary/reference/custom_tidiers.html),
  [`tidy_standardize()`](https://www.danieldsjoberg.com/gtsummary/reference/custom_tidiers.html)
  and
  [`tidy_wald_test()`](https://www.danieldsjoberg.com/gtsummary/reference/custom_tidiers.html).
- Conversion to other table packages:
  [`as_flex_table()`](https://www.danieldsjoberg.com/gtsummary/reference/as_flex_table.html),
  [`save_flex_docx()`](https://www.danieldsjoberg.com/gtsummary/reference/save_flex_docx.html),
  [`as_hux_table()`](https://www.danieldsjoberg.com/gtsummary/reference/as_hux_table.html),
  [`as_hux_xlsx()`](https://www.danieldsjoberg.com/gtsummary/reference/as_hux_table.html),
  [`as_kable()`](https://www.danieldsjoberg.com/gtsummary/reference/as_kable.html)
  and
  [`as_kable_extra()`](https://www.danieldsjoberg.com/gtsummary/reference/as_kable_extra.html).
- Footnote symbols:
  [`modify_footnote_symbol()`](https://www.danieldsjoberg.com/gtsummary/reference/modify_footnote_symbol.html)
  and
  [`remove_footnote_symbol()`](https://www.danieldsjoberg.com/gtsummary/reference/modify_footnote_symbol.html).
- Helpers for writing extensions:
  [`assign_tests()`](https://www.danieldsjoberg.com/gtsummary/reference/assign_tests.html),
  [`scope_header()`](https://www.danieldsjoberg.com/gtsummary/reference/scoping_gtsummary.html)
  and
  [`scope_table_body()`](https://www.danieldsjoberg.com/gtsummary/reference/scoping_gtsummary.html).
- The dplyr functions that gtsummary makes available: `%>%`,
  [`mutate()`](https://dplyr.tidyverse.org/reference/mutate.html),
  [`select()`](https://dplyr.tidyverse.org/reference/select.html),
  [`vars()`](https://dplyr.tidyverse.org/reference/vars.html) and
  [`as_tibble()`](https://tibble.tidyverse.org/reference/as_tibble.html).
  Load dplyr if your code uses them.

Beyond gtsummary:
[`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md)
and the `rift_*()` estimators build results tables of risks, rates,
ratios and differences by exposure level from a design in the manner of
the rifttable package. They have no gtsummary counterpart, their names
collide with nothing in gtsummary or rifttable, and the [tbl_rift()
tutorial](https://tgerke.github.io/ltsummary/articles/tbl_rift.md)
describes them.

## Where behavior differs

**Rendering.** lt builds the HTML table in the browser from a JSON
specification, with a 16 KB JavaScript file. CSS styles the table. There
is no LaTeX output, and lt 1.0’s RTF files leave out the footnotes;
[`lt::lt_export()`](https://rdrr.io/pkg/lt/man/lt_export.html) writes
static HTML, PDF or PNG files through a headless browser, and Quarto can
turn lt’s static HTML into Word and PDF tables. The [Quarto and R
Markdown article](https://tgerke.github.io/ltsummary/articles/quarto.md)
covers each output format.

**Spanning headers.** The current lt release renders a single row of
spanning headers. `modify_spanning_header(level = 2)` is accepted and
stored, with a message, but only level 1 is shown. A footnote added with
[`modify_footnote_spanning_header()`](https://tgerke.github.io/ltsummary/reference/modify_footnote_header.md)
is listed after the other footnotes, and the spanning header shows no
number for it; gtsummary numbers it first and marks the header.

**Combined tables.**
[`tbl_stack()`](https://tgerke.github.io/ltsummary/reference/tbl_stack.md)’s
group headers render as full-width lt separator rows, the counterpart of
gt’s row groups, and
[`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md)
on such a table puts the bold on the label column (in gtsummary it
targets the hidden group column and nothing visible changes).
[`tbl_merge()`](https://tgerke.github.io/ltsummary/reference/tbl_merge.md)
writes its spanning headers at level 1, replacing any level-1 spanner
the inputs carried, so they render within lt’s single spanner row.
[`tbl_strata()`](https://tgerke.github.io/ltsummary/reference/tbl_strata.md)
accepts data frames, not survey designs.

**Markdown.** gtsummary passes header and footnote text through gt’s
markdown renderer. ltsummary converts a subset: `**bold**`, `_italic_`
or `*italic*`, and line breaks. Every default header in gtsummary falls
within the subset. For links, code or anything else, pass HTML and set
`text_interpret = "html"`; `text_interpret = "none"` shows the text
verbatim.

**Regression models.** gtsummary tidies models with broom.helpers;
ltsummary tidies `lm`, `glm` and `coxph` models in base R and reproduces
broom.helpers’ rules for variables, levels, reference rows and
interactions. The intervals are the ones broom reports: t-based for
`lm`, profile likelihood for `glm`
([`stats::confint()`](https://rdrr.io/r/stats/confint.html), from MASS
on R older than 4.4) and Wald for `coxph`.
[`add_global_p()`](https://tgerke.github.io/ltsummary/reference/add_global_p.md)
computes `car::Anova(type = "III")`’s tests in base R, and
[`add_glance_table()`](https://tgerke.github.io/ltsummary/reference/add_glance_table.md)
computes
[`broom::glance()`](https://generics.r-lib.org/reference/glance.html)’s
statistics in base R for the three model classes. Other model classes
are tidied by
[`broom::tidy()`](https://generics.r-lib.org/reference/tidy.html) when
broom is installed, or by a `tidy_fun` you supply, and get one row per
coefficient when the class has no model matrix.
[`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md),
[`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md)
and
[`glance_fun_s3()`](https://tgerke.github.io/ltsummary/reference/glance_fun_s3.md)
are plain functions rather than S3 generics, so that gtsummary’s
generics of the same names keep working when both packages are attached.

**Column selection.** gtsummary uses tidyselect. ltsummary implements
the common forms in base R: bare names, strings,
[`c()`](https://rdrr.io/r/base/c.html) including mixed selections such
as `c(age:grade, -marker)`, `-` for exclusion, ranges, character vectors
held in a variable, the `all_*()` selectors and
[`everything()`](https://tidyselect.r-lib.org/reference/everything.html),
[`all_of()`](https://tidyselect.r-lib.org/reference/all_of.html),
[`any_of()`](https://tidyselect.r-lib.org/reference/all_of.html),
[`starts_with()`](https://tidyselect.r-lib.org/reference/starts_with.html),
[`ends_with()`](https://tidyselect.r-lib.org/reference/starts_with.html),
[`contains()`](https://tidyselect.r-lib.org/reference/starts_with.html),
[`matches()`](https://tidyselect.r-lib.org/reference/starts_with.html),
[`where()`](https://tidyselect.r-lib.org/reference/where.html) and
[`last_col()`](https://tidyselect.r-lib.org/reference/everything.html).
Boolean operators (`!`, `&`, `|`),
[`num_range()`](https://tidyselect.r-lib.org/reference/starts_with.html)
and [`one_of()`](https://tidyselect.r-lib.org/reference/one_of.html) are
not supported.

**Themes and languages.** The theme functions exist with `ltsummary` in
their names. Together with
[`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md) and
[`as_ltsummary()`](https://tgerke.github.io/ltsummary/reference/as_ltsummary.md)
they are the only functions whose names differ between the packages:

| gtsummary | ltsummary |
|----|----|
| [`set_gtsummary_theme()`](https://www.danieldsjoberg.com/gtsummary/reference/set_gtsummary_theme.html), [`get_gtsummary_theme()`](https://www.danieldsjoberg.com/gtsummary/reference/set_gtsummary_theme.html), [`reset_gtsummary_theme()`](https://www.danieldsjoberg.com/gtsummary/reference/set_gtsummary_theme.html), [`check_gtsummary_theme()`](https://www.danieldsjoberg.com/gtsummary/reference/set_gtsummary_theme.html), [`with_gtsummary_theme()`](https://www.danieldsjoberg.com/gtsummary/reference/set_gtsummary_theme.html), [`without_gtsummary_theme()`](https://www.danieldsjoberg.com/gtsummary/reference/set_gtsummary_theme.html) | [`set_ltsummary_theme()`](https://tgerke.github.io/ltsummary/reference/set_ltsummary_theme.md) and so on; the deprecated `quiet` argument is not mirrored |
| [`theme_gtsummary_compact()`](https://www.danieldsjoberg.com/gtsummary/reference/theme_gtsummary.html), [`theme_gtsummary_journal()`](https://www.danieldsjoberg.com/gtsummary/reference/theme_gtsummary.html), [`theme_gtsummary_language()`](https://www.danieldsjoberg.com/gtsummary/reference/theme_gtsummary.html), [`theme_gtsummary_continuous2()`](https://www.danieldsjoberg.com/gtsummary/reference/theme_gtsummary.html), [`theme_gtsummary_mean_sd()`](https://www.danieldsjoberg.com/gtsummary/reference/theme_gtsummary.html), [`theme_gtsummary_eda()`](https://www.danieldsjoberg.com/gtsummary/reference/theme_gtsummary.html) | [`theme_ltsummary_compact()`](https://tgerke.github.io/ltsummary/reference/theme_ltsummary.md) and so on |
| [`theme_gtsummary_printer()`](https://www.danieldsjoberg.com/gtsummary/reference/theme_gtsummary.html) | not mirrored; use `options(ltsummary.print_engine =)` or the `pkgwide-str:print_engine` element |

The element names inside a theme are gtsummary’s
(`"tbl_summary-arg:statistic"`, `"pkgwide-str:language"`, …), so a theme
list written for gtsummary passes to
[`set_ltsummary_theme()`](https://tgerke.github.io/ltsummary/reference/set_ltsummary_theme.md)
element by element; elements for functions ltsummary does not have (the
survey family, the print-engine `addl_cmds`) and elements gtsummary has
deprecated are rejected by name, and `"as_lt-lst:table_style"` styles
the rendered table in their place. See
[decisions/0015](https://github.com/tgerke/ltsummary/blob/main/decisions/0015-theme-system.md)
for the accepted list.

A few defaults can also be set with options (`ltsummary.big.mark`,
`ltsummary.decimal.mark`, `ltsummary.cat_threshold`,
`ltsummary.default_con_type`, `ltsummary.print_engine`); the
[tbl_summary()
tutorial](https://tgerke.github.io/ltsummary/articles/tbl_summary.html#options)
lists them. A theme outranks the options, and an argument passed
explicitly outranks both.

**Comparison methods.** The built-in tests come from the stats package,
and three groups of gtsummary’s methods are re-implemented in base R:
`ancova` (an [`lm()`](https://rdrr.io/r/stats/lm.html) fit, so
`add_p(adj.vars =)` and `add_difference(adj.vars =)` work), `smd`, which
reproduces
[`smd::smd()`](https://bsaul.github.io/smd/reference/smd.html) including
its standard error, and the effect sizes `cohens_d`, `hedges_g`,
`paired_cohens_d` and `paired_hedges_g`, which reproduce the estimates
and noncentral t intervals of effectsize. The standardized mean
difference uses `conf.level`, where gtsummary always reports 95% limits.
The methods that need emmeans or lme4 are not available; see
[`?tests`](https://tgerke.github.io/ltsummary/reference/tests.md) for
the full list.

**Survival tables.**
[`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md)
is one function rather than a generic. The formula and data of each
[`survfit()`](https://rdrr.io/pkg/survival/man/survfit.html) call are
evaluated where
[`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md)
is called, so a formula stored in a variable works and a data frame
local to the calling function is found, where gtsummary evaluates them
from its own namespace.
[`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md)
counts `sum(x$n)` from the `survfit` object rather than the rows of
[`model.frame()`](https://rdrr.io/r/stats/model.frame.html), which is
the same number unless the call used `subset`.

**Statistic labels.** In `add_stat_label(label =)`, a named vector for a
`"continuous2"` variable updates the lines it names, by the label shown
or by the statistic string, as in gtsummary. A name that matches neither
is an error here. gtsummary 2.7.0 ignores the names of such a vector
when it has one label per line, applies the labels by position and warns
that this is deprecated, which can put the wrong label on a statistic.

**Footnote symbols.** gtsummary 2.6.0 adds
[`modify_footnote_symbol()`](https://www.danieldsjoberg.com/gtsummary/reference/modify_footnote_symbol.html),
[`remove_footnote_symbol()`](https://www.danieldsjoberg.com/gtsummary/reference/modify_footnote_symbol.html)
and the `pkgwide-chr:footnote_symbol` theme element. lt numbers
footnotes itself, so there is no equivalent, and the element is rejected
by name.

**Custom tests.** A custom test function may return a one-row data
frame, as in gtsummary, or a list with scalar elements.

## Objects

An ltsummary object is a list with the same shape as a gtsummary object:
`table_body` is a data frame of formatted cells with `variable`,
`var_type`, `row_type` and `label` columns, and `table_styling` is a
list of data frames recording headers, footnotes, formatting and so on.
Code that inspects `x$table_body` works unchanged. The ARD that
gtsummary stores in `x$cards` is replaced by `x$stats`, a list holding
one simpler long-format data frame per function that computed something,
which is what
[`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
and
[`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md)
read.

Objects from both packages share the `tbl_summary` class. Each package
dispatches its methods through its own generics, so loading both at
once, as this article does, is safe.
