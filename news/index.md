# Changelog

## ltsummary (development version)

- A footnote added with
  [`modify_footnote_spanning_header()`](https://tgerke.github.io/ltsummary/reference/modify_footnote_header.md)
  is numbered before those of the column headers and the table body, and
  the spanning header shows its number, as in gtsummary. It was listed
  last, and the header had no number. When the columns selected are
  under several spanning headers, the footnote goes to the first of
  these, as in gtsummary; it went to all of them. See
  [decisions/0009](https://github.com/tgerke/ltsummary/blob/main/decisions/0009-single-spanner-row.md).
- Footnotes in the table body are numbered row by row, from left to
  right, as in gtsummary. They were numbered in the order they were
  added.
- [`assign_summary_type()`](https://tgerke.github.io/ltsummary/reference/assign_summary_type.md)
  gains the `dichotomous_values` argument of gtsummary 2.6.0: a named
  list of the levels to show, which takes the place of the rule for
  logical, `0/1` and yes/no variables.
- [`show_header_names()`](https://tgerke.github.io/ltsummary/reference/modify_header.md)
  prints a line break in a header as `\n`, the way it is typed in
  [`modify_header()`](https://tgerke.github.io/ltsummary/reference/modify_header.md).
  It printed `\\n`.

## ltsummary 0.10.0

- [`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md)
  builds a results table from a `design` data frame in the manner of the
  rifttable package: one row per estimand (counts, risks, rates, means,
  survival and cumulative incidence at a time point, median follow-up,
  and model-based risk ratios, risk differences, odds, rate and hazard
  ratios, mean differences and fold changes), one column per exposure
  level, with effect-modifier strata, joint models with a single
  reference, a per-unit trend column, an overall column, `nmin`
  suppression and rifttable’s rounding rules. A design written for
  [`rifttable::rifttable()`](https://stopsack.github.io/rifttable/reference/rifttable.html)
  (0.7.3) builds the same table, computed in base R plus survival; see
  [`?tbl_rift_design`](https://tgerke.github.io/ltsummary/reference/tbl_rift_design.md)
  for the vocabulary and
  [decisions/0022](https://github.com/tgerke/ltsummary/blob/main/decisions/0022-rift-tables.md)
  for what differs. This is the first family of functions in ltsummary
  without a gtsummary counterpart; the names collide with nothing in
  gtsummary or rifttable.
- [`rift_risk_ratio()`](https://tgerke.github.io/ltsummary/reference/rift_risk.md),
  [`rift_risk_difference()`](https://tgerke.github.io/ltsummary/reference/rift_risk.md),
  [`rift_survival_difference()`](https://tgerke.github.io/ltsummary/reference/rift_survival.md),
  [`rift_survival_ratio()`](https://tgerke.github.io/ltsummary/reference/rift_survival.md)
  and
  [`rift_rate()`](https://tgerke.github.io/ltsummary/reference/rift_rate.md)
  are the estimators behind those rows, exported on their own: marginal
  standardization after logistic regression with delta-method limits (or
  a log-binomial model, with Poisson starting values, or a Poisson model
  with the HC0 sandwich variance), Kaplan-Meier and Aalen-Johansen
  contrasts at a time point with MOVER limits (Zou and Donner, 2008),
  and incidence rates with normal-log, normal or exact limits. The risk
  functions are custom methods for
  [`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md),
  and all of them fit `tbl_custom_summary(stat_fns =)`.
- [`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md)
  gains a method for `tbl_rift` tables, and
  [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  reads their cells and the statistics behind them.
- [`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md)
  gains the `"cohens_d"`, `"hedges_g"`, `"paired_cohens_d"` and
  `"paired_hedges_g"` methods, the standardized mean differences
  gtsummary computes with effectsize, here in base R: the difference in
  means over the pooled standard deviation (or over the root mean of the
  two variances, with Welch’s degrees of freedom, when `test.args`
  passes `pooled_sd = FALSE`), the mean of the pair differences over
  their standard deviation for the paired forms, the noncentral t
  interval, and the exact small-sample correction for Hedges’ g.
  `test.args` also accepts `mu` and `alternative`; a name effectsize
  would ignore is an error here. The interval solves the noncentral t
  equations exactly where effectsize approximates them with
  [`optim()`](https://rdrr.io/r/stats/optim.html), so the limits agree
  to within 1e-6 and the formatted cells match. effectsize joins
  Suggests as the test oracle, as car does for
  [`add_vif()`](https://tgerke.github.io/ltsummary/reference/add_vif.md).
- The mirrored interface moves from gtsummary 2.6.1 to gtsummary 2.7.0,
  the CRAN release of 2026-11-28
  ([decisions/0024](https://github.com/tgerke/ltsummary/blob/main/decisions/0024-gtsummary-2-7-0-retarget.md)).
  No table default changed between the two. The next five bullets list
  what did.
- [`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md)
  takes a named vector for a `"continuous2"` variable and updates the
  lines it names, by the label shown or by the statistic string:
  `label = age ~ c("Min - Max" = "Range")` or
  `label = age ~ c("{min} - {max}" = "Range")`. Names were ignored
  before. A name that matches neither is an error, where gtsummary 2.7.0
  falls back to the order of the labels with a deprecation warning.
- `add_stat_label(location = "column")` labels the missing row `"n (%)"`
  for `missing_stat = "{N_miss} ({p_miss}%)"`, where it showed
  `"n (p%)"`.
- A `digits` list can combine unnamed and named values, as in
  `digits = age ~ list(2, p_miss = 1)`: the unnamed values go to the
  statistics in order, then each named one replaces the value of its
  statistic. The names were ignored before. This holds for
  [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
  and every function that shares its `digits` argument.
- [`tbl_split_by_rows()`](https://tgerke.github.io/ltsummary/reference/tbl_split_by_rows.md)
  splits a list of tables by `row_numbers` or `variable_level`, not only
  by `variables`.
- The theme element `"add_q-arg:pvalue_fun"`, deprecated in gtsummary
  2.7.0, is no longer accepted. Set `"pkgwide-fn:pvalue_fun"`, which
  [`add_q()`](https://tgerke.github.io/ltsummary/reference/add_q.md)
  also reads.
- [`tbl_custom_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_custom_summary.md)
  reports a warning raised inside a `stat_fns` function, as it already
  did an error; the warning was muffled without a report before.
- [`tbl_custom_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_custom_summary.md)
  no longer fails when a `stat_fns` function returns a text column and
  `digits` is a single value.
- The [Quarto and R Markdown
  article](https://tgerke.github.io/ltsummary/articles/quarto.html) now
  covers typst output and the two shapes of PDF that
  [`lt::lt_export()`](https://rdrr.io/pkg/lt/man/lt_export.html) writes,
  and the [validation
  article](https://tgerke.github.io/ltsummary/articles/validation.html)
  gains a section on tables in a submission document, measured against
  FDA’s PDF specifications. The output-format stance is recorded in
  [decisions/0023](https://github.com/tgerke/ltsummary/blob/main/decisions/0023-output-formats.md).
- lt 0.5 or later is required. Its `lt_export()` keeps a cropped PDF on
  one page and finds a stylesheet given to `as_lt(css =)` by a relative
  path. With lt 1.0 an exported table is set in a serif font unless a
  stylesheet names another; the Quarto article shows how.

## ltsummary 0.8.0

- The mirrored interface moves from gtsummary 2.5.1 to gtsummary 2.6.1,
  the CRAN release of 2026-09-04
  ([decisions/0021](https://github.com/tgerke/ltsummary/blob/main/decisions/0021-gtsummary-2-6-1-retarget.md)).
  The 2.6 releases change no table defaults and deprecate nothing; their
  additions are adopted below. lt 0.4 is supported as is: its new em
  dash for missing cells never shows because
  [`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md)
  blanks every missing cell before rendering, and spanning headers
  remain a single row.
- [`theme_ltsummary_language()`](https://tgerke.github.io/ltsummary/reference/theme_ltsummary.md)
  gains Bosnian (`"ba"`), and the embedded translation table is
  gtsummary 2.6.1’s: the French strings were revised there, so the
  p-value header reads “Valeur p” and the Welch and Student t-tests are
  named apart.
- [`modify_abbreviation()`](https://tgerke.github.io/ltsummary/reference/modify_abbreviation.md)
  follows the released form of gtsummary 2.6.0: `prefix` is two strings,
  singular and plural (`c("Key", "Keys")`; `c("", "")` drops the leading
  text and its separator), `prefix`, `sep1` and `sep2` default to the
  new theme elements `"modify_abbreviation-arg:prefix"`,
  `"modify_abbreviation-arg:sep1"` and `"modify_abbreviation-arg:sep2"`,
  only the default prefix is translated, and the values persist across
  calls. A single-string `prefix`, accepted since 0.2.0, is an error
  now.
- [`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md)
  gains `levels`, the two `by` levels to compare in the order
  `levels[1]` minus `levels[2]`: required when `by` has more than two
  levels, and a way to flip the direction when it has two. The table
  keeps every group’s column, and a header footnote names the pair, as
  in gtsummary 2.6.0.
- [`sort_hierarchical()`](https://tgerke.github.io/ltsummary/reference/sort_hierarchical.md)
  gains `by_level`, one level of the `by` variable whose counts alone
  rank the rows of a `"descending"` sort, as in gtsummary 2.6.0.
- [`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md)
  gains a method for
  [`tbl_hierarchical()`](https://tgerke.github.io/ltsummary/reference/tbl_hierarchical.md)
  tables: a “Rate Difference” column with the difference between the
  event rates of two `by` levels on every row, chosen and ordered with
  `levels`, shown through the `statistic` pattern and formatted by
  `estimate_fun`, with a footnote naming the pair, as in gtsummary
  2.6.0. gtsummary computes it on its cards ARD; ltsummary subtracts the
  stored rates, so sorted and filtered tables work too. See
  [`?add_difference_hierarchical`](https://tgerke.github.io/ltsummary/reference/add_difference_hierarchical.md).
- [`without_ltsummary_theme()`](https://tgerke.github.io/ltsummary/reference/set_ltsummary_theme.md)
  evaluates an expression with no theme active, the package defaults,
  and then restores the theme, the counterpart of gtsummary 2.6.0’s
  [`without_gtsummary_theme()`](https://www.danieldsjoberg.com/gtsummary/reference/set_gtsummary_theme.html).
- [`add_significance_stars()`](https://tgerke.github.io/ltsummary/reference/add_significance_stars.md)
  adds stars for small p-values next to the estimates of a regression
  table, or the p-values of any other table, with the `pattern`,
  `thresholds`, `hide_ci`, `hide_p` and `hide_se` arguments.
  `theme_ltsummary_journal("qjecon")` now applies it to regression
  tables, with the standard error under the estimate, so the journal
  theme is complete.
- [`add_vif()`](https://tgerke.github.io/ltsummary/reference/add_vif.md)
  adds the variance inflation factors of a regression model, or the
  generalized factors with their degrees of freedom and the adjusted
  form when a term has several coefficients, with the `statistic` and
  `estimate_fun` arguments. The factors are computed in base R from the
  coefficient covariance, as
  [`car::vif()`](https://rdrr.io/pkg/car/man/vif.html) does; car stays a
  test oracle in Suggests.

## ltsummary 0.7.0

- [`tbl_hierarchical()`](https://tgerke.github.io/ltsummary/reference/tbl_hierarchical.md)
  and
  [`tbl_hierarchical_count()`](https://tgerke.github.io/ltsummary/reference/tbl_hierarchical.md)
  build nested rate and count tables (adverse events by system organ
  class and preferred term, for example) with the `variables`, `id`,
  `denominator`, `by`, `include`, `statistic`, `overall_row`, `label`
  and `digits` arguments. Rates count each subject once per cell via
  `id`, and an ordered-factor last variable tabulates each subject at
  its highest level. gtsummary computes these tables on its cards ARD
  stack; ltsummary counts directly in base R, and the outputs match cell
  for cell in the parity suite
  ([decisions/0020](https://github.com/tgerke/ltsummary/blob/main/decisions/0020-hierarchical-tables.md)).
  Two upstream failures are fixed rather than mirrored: an ordered
  factor in a count table (upstream crashes), and a count-table
  `statistic` using `{N}` or `{p}` (a clean error here).
- [`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md)
  gains methods for both hierarchical classes; the overall column of a
  rate table counts each subject once across the whole data, and a count
  table without a denominator gets a plain `"**Overall**"` header.
- [`sort_hierarchical()`](https://tgerke.github.io/ltsummary/reference/sort_hierarchical.md)
  reorders the sections of a hierarchical table descending by their
  summed counts (ties keep their order, and sorting a variable outside
  `include` sums its children’s rates with a message) or
  alphanumerically, per variable.
  [`filter_hierarchical()`](https://tgerke.github.io/ltsummary/reference/filter_hierarchical.md)
  keeps the rows of a target variable whose statistics satisfy an
  expression over `n`, `N` and `p` across the columns, the `by` values,
  per-column `n_1`-style statistics and the `*_overall` sums, with the
  `var`, `keep_empty` and `quiet` arguments; emptied sections lose their
  summary rows unless `keep_empty`, and the overall row always stays.
- [`tbl_likert()`](https://tgerke.github.io/ltsummary/reference/tbl_likert.md)
  builds a wide table of factor variables that share the same levels,
  one column per level, with the `statistic`, `label`, `digits`,
  `include` and `sort` arguments. Only `{n}`, `{N}` and `{p}` are
  available, the percentage denominator is each variable’s non-missing
  count, and the table carries no footnote, as in gtsummary.
  [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md)
  works on the table with its
  [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
  interface.
- [`tbl_wide_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_wide_summary.md)
  places summary statistics wide, one column per element of the
  `statistic` character vector, with the `label`, `digits`, `type`,
  `value`, `sort` and `include` arguments. All variables must be of one
  summary kind, continuous or categorical/dichotomous, and the table
  carries no footnote and no missing rows, as in gtsummary. See
  [decisions/0019](https://github.com/tgerke/ltsummary/blob/main/decisions/0019-likert-wide-custom-summaries.md)
  for the design of the three new summary builders.
- [`tbl_custom_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_custom_summary.md)
  computes each cell with a function you supply, called per cell with
  `x`, `data`, `full_data`, `variable`, `by` and `strata` exactly as
  gtsummary 2.5.1 calls it (the `type` and `stat_display` arguments its
  documentation promises are not passed there either). `overall_row`
  adds a row summarizing all observations, and
  [`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md),
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md),
  [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md),
  [`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md),
  [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  and the styling functions work as on
  [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md).
  [`ratio_summary()`](https://tgerke.github.io/ltsummary/reference/ratio_summary.md)
  and
  [`proportion_summary()`](https://tgerke.github.io/ltsummary/reference/proportion_summary.md)
  build ready-made `stat_fns` functions, the Poisson-test ratio and the
  base-R proportion intervals of
  [`add_ci()`](https://tgerke.github.io/ltsummary/reference/add_ci.md).
  [`continuous_summary()`](https://www.danieldsjoberg.com/gtsummary/reference/continuous_summary.html)
  is hard-deprecated in gtsummary 2.5.1 and is not mirrored.
- [`tbl_split_by_rows()`](https://tgerke.github.io/ltsummary/reference/tbl_split_by_rows.md)
  and
  [`tbl_split_by_columns()`](https://tgerke.github.io/ltsummary/reference/tbl_split_by_rows.md)
  split one table into a list of tables: after selected variables, after
  row numbers, at each value of a body column, or by groups of columns
  repeated next to the `keys` columns. The `footnotes` and `caption`
  arguments place the abbreviations, source notes and caption on the
  first, the last, or every table. The list prints one table after
  another, renders in knitr, litedown and pkgdown documents, and its
  class is `c("ltsummary_split", "tbl_split", "list")` so it never
  collides with gtsummary’s print method; see
  [decisions/0018](https://github.com/tgerke/ltsummary/blob/main/decisions/0018-split-tables.md).
  [`print()`](https://rdrr.io/r/base/print.html) arguments such as
  `print_engine` reach each table, and a `groups` column that does not
  exist raises a clean error naming it (upstream errors without a
  message).
- [`add_variable_group_header()`](https://tgerke.github.io/ltsummary/reference/add_variable_group_header.md)
  inserts a header row above a group of variables and indents the group,
  with the `header`, `variables` and `indent` arguments. The inserted
  row has `row_type = "variable_group"`, so
  [`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md)
  bolds the group’s variable labels but not the header, as in gtsummary.
- [`combine_terms()`](https://tgerke.github.io/ltsummary/reference/combine_terms.md)
  collapses the terms a formula update removes from a regression model
  into one row, with a p-value from
  [`stats::anova()`](https://rdrr.io/r/stats/anova.html) and the `label`
  and `...` (passed to [`anova()`](https://rdrr.io/r/stats/anova.html))
  arguments. Two situations that error in gtsummary work here: tables
  built with `conf.int = FALSE`, and models whose data lives in a
  calling function’s environment (the reduced model is refit in the
  formula’s environment).
- [`separate_p_footnotes()`](https://tgerke.github.io/ltsummary/reference/separate_p_footnotes.md)
  replaces the combined
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md) or
  [`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md)
  footnote with individual footnotes naming the test behind each
  p-value.
- [`tbl_butcher()`](https://tgerke.github.io/ltsummary/reference/tbl_butcher.md)
  removes every element of a table except those needed to print it, plus
  any element named in `include`. Functions that add or modify
  statistics no longer run on the butchered table;
  [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  cell quoting still works.

## ltsummary 0.6.0

- [`add_difference_row()`](https://tgerke.github.io/ltsummary/reference/add_difference_row.md)
  adds rows below each variable comparing every other level of the `by`
  variable against a `reference` level, with the `statistic`, `test`,
  `group`, `header`, `adj.vars`, `test.args`, `conf.level`, `include`,
  `pvalue_fun` and `estimate_fun` arguments. Each comparison runs on the
  two levels’ subset with the reference level first, so the estimate is
  reference minus compared, shown in the compared level’s column; the
  reference column shows an em dash. Two upstream bugs are fixed rather
  than mirrored: a statistic the method does not return raises a clean
  error naming the statistic and the method, and a numeric `reference`
  on a numeric `by` is accepted. See the addendum to
  [decisions/0012](https://github.com/tgerke/ltsummary/blob/main/decisions/0012-comparison-methods.md).
- Testing policy: quantitative expectations are now anchored to
  independent oracles computed in the tests (`stats::`/`survival::`
  calls or hand arithmetic) instead of values pasted from gtsummary
  runs; formatting rules are hand-derived from the documented rounding
  cascades. Parity with gtsummary 2.5.1 is verified live in the parity
  suite, which gains the `style_*()` functions, the Poisson family and
  [`add_difference_row()`](https://tgerke.github.io/ltsummary/reference/add_difference_row.md).
  See
  [decisions/0016](https://github.com/tgerke/ltsummary/blob/main/decisions/0016-test-oracles.md).

## ltsummary 0.5.0

- Themes.
  [`set_ltsummary_theme()`](https://tgerke.github.io/ltsummary/reference/set_ltsummary_theme.md)
  activates a named list of theme elements that changes the package’s
  defaults, with
  [`get_ltsummary_theme()`](https://tgerke.github.io/ltsummary/reference/set_ltsummary_theme.md),
  [`reset_ltsummary_theme()`](https://tgerke.github.io/ltsummary/reference/set_ltsummary_theme.md),
  [`check_ltsummary_theme()`](https://tgerke.github.io/ltsummary/reference/set_ltsummary_theme.md)
  and the scoped
  [`with_ltsummary_theme()`](https://tgerke.github.io/ltsummary/reference/set_ltsummary_theme.md).
  The element names are gtsummary’s (`"tbl_summary-arg:statistic"`,
  `"pkgwide-str:language"`, …), so a theme list written for gtsummary
  carries over; the functions carry the ltsummary name, the one
  deliberate naming difference between the packages. An explicit
  argument beats the theme, and the theme beats the `ltsummary.*`
  options. See
  [decisions/0015](https://github.com/tgerke/ltsummary/blob/main/decisions/0015-theme-system.md).

- Theme constructors:
  [`theme_ltsummary_compact()`](https://tgerke.github.io/ltsummary/reference/theme_ltsummary.md)
  (smaller font and cell padding, through the new
  `"as_lt-lst:table_style"` element),
  [`theme_ltsummary_journal()`](https://tgerke.github.io/ltsummary/reference/theme_ltsummary.md)
  (JAMA, NEJM, The Lancet and, in part, The Quarterly Journal of
  Economics),
  [`theme_ltsummary_language()`](https://tgerke.github.io/ltsummary/reference/theme_ltsummary.md)
  (sixteen languages, with gtsummary 2.5.1’s translation table
  embedded),
  [`theme_ltsummary_continuous2()`](https://tgerke.github.io/ltsummary/reference/theme_ltsummary.md),
  [`theme_ltsummary_mean_sd()`](https://tgerke.github.io/ltsummary/reference/theme_ltsummary.md)
  and
  [`theme_ltsummary_eda()`](https://tgerke.github.io/ltsummary/reference/theme_ltsummary.md).
  [`theme_gtsummary_printer()`](https://www.danieldsjoberg.com/gtsummary/reference/theme_gtsummary.html)
  is not mirrored.

- [`tbl_continuous()`](https://tgerke.github.io/ltsummary/reference/tbl_continuous.md)
  summarizes a continuous variable within the levels of one or more
  categorical variables, with the `variable`, `include`, `digits`, `by`,
  `statistic`, `label` and `value` arguments. The statistics describe
  the continuous variable, so the continuous statistic names of
  [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
  apply, and the footnote opens with its label (“Age: Median (Q1, Q3)”).

- [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md) on
  a continuous summary table computes a two-way ANOVA (the omnibus
  F-test of `lm(variable ~ include + by)`, in base R) when the table has
  a `by` variable, and the swapped
  [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
  defaults when it does not.
  [`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md)
  and
  [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  work as in gtsummary;
  [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md),
  [`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md),
  [`add_ci()`](https://tgerke.github.io/ltsummary/reference/add_ci.md)
  and
  [`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md)
  have no `tbl_continuous` method there and none here. The `aov`, `lme4`
  and `ancova_lme4` tests are not mirrored. See
  [decisions/0014](https://github.com/tgerke/ltsummary/blob/main/decisions/0014-tbl-continuous.md).

- Custom test functions receive a `continuous_variable` argument when
  called from a continuous summary table.

## ltsummary 0.4.0

The functions that combine tables, with the interface of gtsummary 2.5.1
and the computations in base R.

- [`tbl_stack()`](https://tgerke.github.io/ltsummary/reference/tbl_stack.md)
  appends two or more tables with the `group_header`, `quiet`,
  `attr_order`, `tbl_ids` and `tbl_id_lbls` arguments. A hidden
  `tbl_id1` column records which table each row came from and every
  stored styling instruction is scoped to it, so the inputs keep their
  formatting, footnotes and merged columns. Group headers render as
  full-width lt row groups.
- [`tbl_merge()`](https://tgerke.github.io/ltsummary/reference/tbl_merge.md)
  joins tables side by side with the `tab_spanner`, `merge_vars`,
  `tbl_ids` and `quiet` arguments. Each table’s columns are renamed with
  its position (`stat_1_1`, `estimate_2`, …), its styling follows the
  renamed columns, and the spanning headers accept the `{N}`-style
  header statistics.
- [`tbl_strata()`](https://tgerke.github.io/ltsummary/reference/tbl_strata.md)
  and
  [`tbl_strata2()`](https://tgerke.github.io/ltsummary/reference/tbl_strata.md)
  build one table per stratum and combine them, with the `strata`,
  `.tbl_fun`, `.sep`, `.combine_with`, `.combine_args` and `.header`
  arguments; the strata and their headers are recorded in `df_strata`.
  [`tbl_strata2()`](https://tgerke.github.io/ltsummary/reference/tbl_strata.md)
  passes the evaluated header to `.tbl_fun` as `.y`. The deprecated
  `.quiet` argument is not mirrored.
- [`tbl_strata_nested_stack()`](https://tgerke.github.io/ltsummary/reference/tbl_strata_nested_stack.md)
  stacks the per-stratum tables with the strata as nested, indented row
  headers, with the `row_header` and `quiet` arguments. The row headers
  live in rows with a positive hidden `tbl_indent_id1` column, so
  `modify_bold(columns = label, rows = tbl_indent_id1 > 0)` styles them.
- [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  works on stacked and merged tables (and on tables built with
  [`as_ltsummary()`](https://tgerke.github.io/ltsummary/reference/as_ltsummary.md)):
  the cell is addressed by `variable`, `level` and `column`, or a
  `pattern` is glued over the row.
- [`show_header_names()`](https://tgerke.github.io/ltsummary/reference/modify_header.md)
  lists every header statistic a table carries, whatever its name.
- Every new function is checked cell for cell against gtsummary 2.5.1 in
  the test suite when gtsummary and broom are installed; the regression
  examples also need broom.helpers and survival. See
  [decisions/0013](https://github.com/tgerke/ltsummary/blob/main/decisions/0013-stack-merge-strata.md).

Changes to the regression tables since 0.3.0:

- [`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md)
  is built on the stacking core: its `table_body` starts with a hidden
  `tbl_id1` column and each model’s styling stays scoped to its own
  rows.
- [`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md)
  and friends on a stacked table with group headers target the label
  column, not the hidden group column.

## ltsummary 0.3.0

Cross tables, survival tables, differences between groups and confidence
intervals, with the interface of gtsummary 2.5.1 and the computations in
base R.

- [`tbl_cross()`](https://tgerke.github.io/ltsummary/reference/tbl_cross.md)
  builds a cross table of two categorical variables with the `row`,
  `col`, `label`, `statistic`, `digits`, `percent`, `margin`, `missing`,
  `missing_text` and `margin_text` arguments.
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md) on
  a cross table compares the two variables, with `source_note = TRUE` to
  report the p-value below the table, and
  [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  selects cells with `row_level` and `col_level`.
- [`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md)
  summarizes
  [`survival::survfit()`](https://rdrr.io/pkg/survival/man/survfit.html)
  curves from a `survfit` object, a list of them, or a data frame with
  `y` and `include`: survival probabilities at `times` or survival
  quantiles at `probs`, with the `statistic`, `label`, `label_header`,
  `estimate_fun`, `missing` and `type` arguments. Competing-risks models
  show the probability of the first state.
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md) on
  a survival table computes the log-rank, G-rho family and Cox
  regression tests from the formula and data of the
  [`survfit()`](https://rdrr.io/pkg/survival/man/survfit.html) call,
  [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md) and
  [`add_nevent()`](https://tgerke.github.io/ltsummary/reference/add_nevent.md)
  add the counts, and
  [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  selects a column by `time` or `prob`. `{time}` and `{prob}` are
  available in `label_header` and
  [`modify_header()`](https://tgerke.github.io/ltsummary/reference/modify_header.md),
  and
  [`show_header_names()`](https://tgerke.github.io/ltsummary/reference/modify_header.md)
  lists them. See
  [decisions/0011](https://github.com/tgerke/ltsummary/blob/main/decisions/0011-survival-tables.md).
- [`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md)
  adds the difference between two groups with its confidence interval
  and p-value: the difference in means (`t.test`, `paired.t.test`, or
  `ancova` with `adj.vars`), the Hodges-Lehmann difference in location
  (`wilcox.test`), the difference in proportions (`prop.test`) and the
  standardized mean difference (`smd`, computed in base R as
  [`smd::smd()`](https://bsaul.github.io/smd/reference/smd.html) does),
  with the `test`, `group`, `adj.vars`, `test.args`, `conf.level`,
  `include`, `pvalue_fun` and `estimate_fun` arguments.
  `add_p(adj.vars =)` runs the same ANCOVA for continuous variables. The
  methods that need effectsize, emmeans or lme4 are not mirrored; see
  [decisions/0012](https://github.com/tgerke/ltsummary/blob/main/decisions/0012-comparison-methods.md).
- [`add_ci()`](https://tgerke.github.io/ltsummary/reference/add_ci.md)
  adds the confidence interval of each cell’s proportion or mean next to
  the statistic column, with the `method` (`wilson`,
  `wilson.no.correct`, `exact`, `wald`, `wald.no.correct`,
  `agresti.coull` and `jeffreys` for proportions, `t.test` and
  `wilcox.test` for means, all in base R), `include`, `statistic`,
  `conf.level`, `style_fun` and `pattern` arguments. It follows the
  table’s `percent` denominator and covers the column added by
  [`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md).
- [`add_stat()`](https://tgerke.github.io/ltsummary/reference/add_stat.md)
  adds columns of statistics computed by your own functions, on the
  label, level or missing rows.
- [`?tests`](https://tgerke.github.io/ltsummary/reference/tests.md)
  documents the methods of
  [`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md)
  and the tests of `tbl_survfit() |> add_p()` next to those of
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md),
  and custom test functions receive `adj.vars`.
- Every new function is checked cell for cell against gtsummary 2.5.1 in
  the test suite when gtsummary and broom are installed; the survival
  block also needs survival, the standardized mean differences need smd,
  and the ANCOVA needs broom.helpers.

Changes to the descriptive tables since 0.2.0:

- Two rules of gtsummary’s result handling are adopted in
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md): a
  test that fails leaves every statistic missing, so the hidden
  `estimate`, `statistic` and other columns exist either way, and a
  statistic column is added only when some test returns it.
- `add_p(adj.vars =)` is no longer an error; continuous variables
  default to `"ancova"` when `by` has two levels.

## ltsummary 0.2.0

Regression tables, with the interface of gtsummary 2.5.1 and the tidying
done in base R.

- [`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md)
  summarizes `lm`, `glm` and `coxph` models: estimates, confidence
  intervals and p-values, with label rows, reference rows and indented
  levels for categorical variables, interaction terms labelled by their
  parts, and the `label`, `exponentiate`, `include`, `show_single_row`,
  `conf.level`, `intercept`, `estimate_fun`, `pvalue_fun`, `tidy_fun`,
  `add_estimate_to_reference_rows` and `conf.int` arguments. Other model
  classes are tidied with
  [`broom::tidy()`](https://generics.r-lib.org/reference/tidy.html) or a
  `tidy_fun`. The intervals are the ones broom reports: t-based for
  `lm`, profile likelihood for `glm`, Wald for `coxph`.
- [`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md)
  fits one model per variable, with `y` or `x`, and stacks the results.
- [`add_global_p()`](https://tgerke.github.io/ltsummary/reference/add_global_p.md)
  adds one p-value per variable from the type III tests of
  [`car::Anova()`](https://rdrr.io/pkg/car/man/Anova.html), computed in
  base R by
  [`global_pvalue_fun()`](https://tgerke.github.io/ltsummary/reference/global_pvalue_fun.md);
  [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md) and
  [`add_nevent()`](https://tgerke.github.io/ltsummary/reference/add_nevent.md)
  add observation and event counts on label or level rows;
  [`add_glance_table()`](https://tgerke.github.io/ltsummary/reference/add_glance_table.md)
  and
  [`add_glance_source_note()`](https://tgerke.github.io/ltsummary/reference/add_glance_table.md)
  add model statistics, computed in base R by
  [`glance_fun_s3()`](https://tgerke.github.io/ltsummary/reference/glance_fun_s3.md)
  for the three model classes.
- [`add_q()`](https://tgerke.github.io/ltsummary/reference/add_q.md)
  adds q-values adjusted for multiple comparisons,
  [`sort_p()`](https://tgerke.github.io/ltsummary/reference/sort_p.md)
  and
  [`filter_p()`](https://tgerke.github.io/ltsummary/reference/sort_p.md)
  order and subset a table by p-value; all three work on summary tables
  too.
- [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  gains methods for regression tables, with the `estimate_fun` argument
  and the pattern
  `"{estimate} ({conf.level*100}% CI {conf.low}, {conf.high}; {p.value})"`.
- The selectors
  [`all_interaction()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md),
  [`all_intercepts()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md)
  and
  [`all_contrasts()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md);
  `{N_event}` in headers;
  [`show_header_names()`](https://tgerke.github.io/ltsummary/reference/modify_header.md)
  lists `N_event*` when a table has events.
- The output of every regression function is checked cell for cell
  against gtsummary 2.5.1 in the test suite when gtsummary,
  broom.helpers, car and parameters are installed. See
  [decisions/0010](https://github.com/tgerke/ltsummary/blob/main/decisions/0010-regression-tidying.md)
  for the design.
- gtsummary’s authors are credited in the README, `DESCRIPTION` and
  `LICENSE.md`: ltsummary re-implements the interface they designed, and
  its documentation follows theirs.

Changes to the descriptive tables since 0.1.0:

- Documentation rewritten to the depth of gtsummary’s. Reference pages
  have argument sections where they help
  ([`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md),
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md),
  [`modify_table_styling()`](https://tgerke.github.io/ltsummary/reference/modify_table_styling.md),
  `tests`) and numbered examples that render as tables; the reference
  index follows gtsummary’s grouping; six articles were added:
  - the
    [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
    and
    [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
    tutorials,
  - the modifier functions walkthrough,
  - the FAQ and gallery,
  - Quarto and R Markdown,
  - the definition of an ltsummary object.
- Column selections combine positive and negative elements the way
  tidyselect does, e.g. `include = c(age:grade, -marker)` and
  `statistic = c(everything(), -grade) ~ "{n}"`.
- `add_stat_label(label = variable ~ NA_character_)` blanks the
  statistic label, as in gtsummary.
- [`print()`](https://rdrr.io/r/base/print.html) writes the table into
  the document when called while knitting, so `print(tbl)` in a loop
  with `results = "asis"` works.
- [`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md)
  renders a single row of spanning headers, the most lt can show;
  `modify_spanning_header(level = 2)` stores the header and says so. See
  [decisions/0009](https://github.com/tgerke/ltsummary/blob/main/decisions/0009-single-spanner-row.md).
- The parity tests against gtsummary also need broom, which gtsummary’s
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md)
  uses; broom is listed in `Suggests` and the tests skip without it.
- A
  [`modify_footnote_body()`](https://tgerke.github.io/ltsummary/reference/modify_footnote_header.md)
  whose `rows` matched no rows made the table fail to render; it is now
  ignored.
- A logical vector inside [`c()`](https://rdrr.io/r/base/c.html) in a
  column selection is treated as one mask, so the error for a vector of
  the wrong length reports that vector’s length.

## ltsummary 0.1.0

First release. Descriptive summary tables with the interface of
gtsummary 2.5.1, computed in base R and rendered with lt.

- [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
  with the `by`, `label`, `statistic`, `digits`, `type`, `value`,
  `missing`, `missing_text`, `missing_stat`, `sort`, `percent` and
  `include` arguments. `missing` also accepts a formula list.
- [`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md),
  [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md),
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md)
  with twelve tests from the stats package and support for custom test
  functions, and
  [`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md).
- The modifier functions:
  - headers:
    [`modify_header()`](https://tgerke.github.io/ltsummary/reference/modify_header.md),
    [`modify_spanning_header()`](https://tgerke.github.io/ltsummary/reference/modify_header.md),
    [`remove_spanning_header()`](https://tgerke.github.io/ltsummary/reference/modify_header.md),
    [`show_header_names()`](https://tgerke.github.io/ltsummary/reference/modify_header.md);
  - footnotes:
    [`modify_footnote_header()`](https://tgerke.github.io/ltsummary/reference/modify_footnote_header.md),
    [`modify_footnote_body()`](https://tgerke.github.io/ltsummary/reference/modify_footnote_header.md),
    [`modify_footnote_spanning_header()`](https://tgerke.github.io/ltsummary/reference/modify_footnote_header.md)
    and their `remove_*()` counterparts;
  - notes:
    [`modify_abbreviation()`](https://tgerke.github.io/ltsummary/reference/modify_abbreviation.md)
    (vectorized, with `prefix`, `sep1` and `sep2`),
    [`remove_abbreviation()`](https://tgerke.github.io/ltsummary/reference/modify_abbreviation.md),
    [`modify_caption()`](https://tgerke.github.io/ltsummary/reference/modify_caption.md),
    [`modify_source_note()`](https://tgerke.github.io/ltsummary/reference/modify_source_note.md),
    [`remove_source_note()`](https://tgerke.github.io/ltsummary/reference/modify_source_note.md);
  - columns and cells:
    [`modify_column_hide()`](https://tgerke.github.io/ltsummary/reference/modify_column_hide.md),
    [`modify_column_unhide()`](https://tgerke.github.io/ltsummary/reference/modify_column_hide.md),
    [`modify_column_alignment()`](https://tgerke.github.io/ltsummary/reference/modify_column_alignment.md),
    [`modify_indent()`](https://tgerke.github.io/ltsummary/reference/modify_indent.md),
    [`modify_column_merge()`](https://tgerke.github.io/ltsummary/reference/modify_column_merge.md),
    [`remove_column_merge()`](https://tgerke.github.io/ltsummary/reference/modify_column_merge.md),
    [`modify_fmt_fun()`](https://tgerke.github.io/ltsummary/reference/modify_fmt_fun.md),
    [`modify_post_fmt_fun()`](https://tgerke.github.io/ltsummary/reference/modify_post_fmt_fun.md),
    [`modify_missing_symbol()`](https://tgerke.github.io/ltsummary/reference/modify_missing_symbol.md);
  - emphasis:
    [`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
    [`bold_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
    [`italicize_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
    [`italicize_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
    [`bold_p()`](https://tgerke.github.io/ltsummary/reference/bold_p.md),
    [`modify_bold()`](https://tgerke.github.io/ltsummary/reference/modify_bold_italic.md),
    [`modify_italic()`](https://tgerke.github.io/ltsummary/reference/modify_bold_italic.md),
    [`remove_bold()`](https://tgerke.github.io/ltsummary/reference/modify_bold_italic.md),
    [`remove_italic()`](https://tgerke.github.io/ltsummary/reference/modify_bold_italic.md);
  - rows:
    [`remove_row_type()`](https://tgerke.github.io/ltsummary/reference/remove_row_type.md).
- [`style_number()`](https://tgerke.github.io/ltsummary/reference/style_number.md),
  [`style_percent()`](https://tgerke.github.io/ltsummary/reference/style_percent.md),
  [`style_pvalue()`](https://tgerke.github.io/ltsummary/reference/style_pvalue.md),
  [`style_sigfig()`](https://tgerke.github.io/ltsummary/reference/style_sigfig.md),
  [`style_ratio()`](https://tgerke.github.io/ltsummary/reference/style_ratio.md)
  and the `label_style_*()` factories.
- [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  for quoting cells and patterns of statistics in report text.
- [`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md)
  plus print, format, knitr, litedown and pkgdown methods and
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html).
- [`as_ltsummary()`](https://tgerke.github.io/ltsummary/reference/as_ltsummary.md),
  [`modify_table_body()`](https://tgerke.github.io/ltsummary/reference/modify_table_body.md),
  [`modify_table_styling()`](https://tgerke.github.io/ltsummary/reference/modify_table_styling.md),
  [`assign_summary_type()`](https://tgerke.github.io/ltsummary/reference/assign_summary_type.md)
  and
  [`assign_summary_digits()`](https://tgerke.github.io/ltsummary/reference/assign_summary_digits.md)
  for building on the object model.
- The simulated `trial` data set, with the same columns and labels as
  gtsummary’s.
- Formatted output is checked against gtsummary 2.5.1 in the test suite
  when gtsummary and broom are installed.
