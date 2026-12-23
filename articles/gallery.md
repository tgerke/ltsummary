# FAQ and gallery

Answers to the questions that come up most, each with a table showing
the result. This article follows gtsummary’s article of the same name,
so many of the questions are gtsummary’s. Tables of regression models
have a [tutorial of their
own](https://tgerke.github.io/ltsummary/articles/tbl_regression.md), and
so do tables that put [risks, rates and ratios by
exposure](https://tgerke.github.io/ltsummary/articles/tbl_rift.md) next
to each other.

``` r

library(ltsummary)
```

------------------------------------------------------------------------

## Frequently asked questions

Headers, labels and formatting

1.  [How do I modify column headers in a table?](#table-header)

2.  [How do I add a spanning header to a table?](#table-header)

3.  [How do I change variable labels?](#modify-pvalue)

4.  [How do I italicize or bold labels in a table?](#table-header)

5.  [How do I italicize or bold levels in a table?](#continuous2)

6.  [How do I show a statistic label next to each
    variable?](#stat-label)

7.  [How do I present the table with a decimal comma?](#decimal-comma)

Adding and modifying statistics

8.  [How do I add the number of observations to a summary
    table?](#table-header)

9.  [How do I show additional summary statistics as a new
    row?](#continuous2)

10. [How do I report the mean and standard deviation instead of the
    median?](#mean-sd)

11. [How do I report a statistic that ltsummary does not
    compute?](#custom-statistic)

12. [How do I change the number of decimal places?](#digits)

13. [How do I show row percentages, or only percentages?](#percent)

14. [How do I include a column for missing values of a grouping
    variable?](#include-missing)

15. [How do I add a column with the confidence interval around the
    mean?](#mean-ci)

16. [How do I add a column for the difference between
    groups?](#add_difference)

17. [How do I report an effect size such as Cohen’s d?](#effect-size)

18. [How do I compare each group with a single reference
    group?](#add_difference_row)

19. [How do I change the p-value format?](#modify-pvalue)

20. [How do I summarize a numeric variable with few distinct values as
    continuous?](#type)

21. [How do I show a chosen level of a categorical variable on one
    row?](#dichotomous)

22. [How do I put each statistic in a column of its
    own?](#tbl_wide_summary)

Statistical tests

23. [How do I use a t-test, or Fisher’s exact test, instead of the
    defaults?](#choose-test)

24. [How do I do a paired t-test or McNemar’s test?](#paired-test)

25. [How do I run a test that is not built in?](#custom-test)

Other kinds of tables

26. [How do I cross-tabulate two variables with a p-value?](#tbl_cross)

27. [How do I report survival probabilities or the median survival
    time?](#tbl_survfit)

28. [How do I tabulate adverse events by system organ class and
    preferred term?](#tbl_hierarchical)

29. [How do I summarize survey answers on an agreement
    scale?](#tbl_likert)

Combining tables

30. [How do I stratify a summary table by a second
    variable?](#tbl_strata)

31. [How do I summarize a continuous variable by two categorical
    variables?](#tbl_continuous)

------------------------------------------------------------------------

## Summary tables

Add a spanning header over the group columns for clarity, and modify the
column headers to show the group size.
[`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md)
formats the labels in bold;
[`italicize_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md)
is the italic counterpart, and the two combine.

``` r

trial |>
  tbl_summary(
    by = trt,
    include = c(age, grade),
    missing = "no",
    statistic = all_continuous() ~ "{median} ({p25}, {p75})"
  ) |>
  modify_header(
    all_stat_cols() ~ "**{level}**  \nN = {n} ({style_percent(p)}%)"
  ) |>
  add_n() |>
  bold_labels() |>
  modify_spanning_header(all_stat_cols() ~ "**Chemotherapy Treatment**")
```

------------------------------------------------------------------------

Show continuous summary statistics on multiple lines. The levels are
italicized with
[`italicize_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md);
[`bold_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md)
makes them bold, and both can be used together.

``` r

trial |>
  tbl_summary(
    by = trt,
    include = c(age, marker),
    type = all_continuous() ~ "continuous2",
    statistic =
      all_continuous() ~ c("{N_nonmiss}",
                           "{mean} ({sd})",
                           "{median} ({p25}, {p75})",
                           "{min}, {max}"),
    missing = "no"
  ) |>
  italicize_levels()
```

------------------------------------------------------------------------

Change the function that formats the p-values and update the variable
labels. Here the table is split by tumor response, so the response
variable is recoded with descriptive levels first.

``` r

df_response <- trial
df_response$response <- factor(
  df_response$response,
  labels = c("No Tumor Response", "Tumor Responded")
)

df_response |>
  tbl_summary(
    by = response,
    include = c(age, grade),
    missing = "no",
    label = list(age ~ "Patient Age", grade ~ "Tumor Grade")
  ) |>
  add_p(pvalue_fun = label_style_pvalue(digits = 2))
```

------------------------------------------------------------------------

Include the patients with a missing tumor response as a column of their
own.
[`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
drops rows with a missing `by` value, so the missing values become a
level first; `exclude = NULL` is what makes
[`factor()`](https://rdrr.io/r/base/factor.html) keep them.

``` r

df_missing <- trial
df_missing$response <- factor(
  df_missing$response,
  levels = c(0, 1, NA),
  labels = c("No Response", "Responded", "Response Unknown"),
  exclude = NULL
)

df_missing |>
  tbl_summary(
    by = response,
    include = c(age, grade),
    label = list(age ~ "Patient Age", grade ~ "Tumor Grade")
  )
```

------------------------------------------------------------------------

Show the statistic next to each variable label instead of in a footnote,
or in a column of its own.

``` r

trial |>
  tbl_summary(by = trt, include = c(age, grade), missing = "no") |>
  add_stat_label(label = all_continuous() ~ "Median (IQR)")
```

``` r


trial |>
  tbl_summary(by = trt, include = c(age, grade), missing = "no") |>
  add_stat_label(location = "column")
```

A multi-line summary shows its labels already. A named vector changes
the lines it names and leaves the others alone.

``` r

trial |>
  tbl_summary(
    by = trt,
    include = age,
    type = age ~ "continuous2",
    statistic = age ~
      c("{mean} ({sd})", "{median} ({p25}, {p75})", "{min}, {max}"),
    missing = "no"
  ) |>
  add_stat_label(
    label = age ~ c("Median (Q1, Q3)" = "Median (IQR)", "Min, Max" = "Range")
  )
```

------------------------------------------------------------------------

Report the mean and standard deviation for the continuous variables, and
counts with percentages in the form n / N.

``` r

trial |>
  tbl_summary(
    by = trt,
    include = c(age, marker, grade),
    statistic = list(
      all_continuous() ~ "{mean} ({sd})",
      all_categorical() ~ "{n} / {N} ({p}%)"
    ),
    missing = "no"
  )
```

------------------------------------------------------------------------

Any function of one argument can be a statistic: name it in braces. The
function is called on the non-missing values of the variable. Here the
geometric mean of the marker level and the interquartile range of age
are reported, and
[`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md)
names them.

``` r

geo_mean <- function(x) exp(mean(log(x)))

trial |>
  tbl_summary(
    by = trt,
    include = c(age, marker),
    statistic = list(age ~ "{median} ({IQR})", marker ~ "{geo_mean}"),
    missing = "no"
  ) |>
  add_stat_label(label = list(age ~ "Median (IQR)", marker ~ "Geometric mean"))
```

------------------------------------------------------------------------

Set the number of decimal places per variable, per statistic, or with a
formatting function. A vector or a list is matched to the statistics in
order, and a list can mix numbers with functions. A named list changes
one statistic and leaves the others at their defaults.

``` r

trial |>
  tbl_summary(
    by = trt,
    include = c(age, marker, grade),
    statistic = all_continuous() ~ "{mean} ({sd})",
    digits = list(
      age ~ c(1, 2),
      marker ~ list(label_style_sigfig(digits = 3), 1),
      grade ~ list(p = 1)
    ),
    missing = "no"
  )
```

------------------------------------------------------------------------

Report row percentages, and show only the percentage for a dichotomous
variable.

``` r

trial |>
  tbl_summary(
    by = trt,
    include = c(grade, response),
    percent = "row",
    statistic = list(grade ~ "{n} ({p}%)", response ~ "{p}%"),
    digits = response ~ 1,
    missing = "no"
  ) |>
  modify_header(all_stat_cols() ~ "**{level}**") |>
  modify_footnote_header("Row percentages", columns = all_stat_cols())
```

------------------------------------------------------------------------

A numeric variable with fewer than ten distinct values is summarized as
categorical by default. Set its type to summarize it as continuous; the
reverse works as well.

``` r

df_grade <- trial
df_grade$grade_num <- as.integer(df_grade$grade)

df_grade |>
  tbl_summary(
    include = c(grade_num, age),
    type = grade_num ~ "continuous",
    label = grade_num ~ "Grade (numeric)"
  )
```

------------------------------------------------------------------------

Show one level of a categorical variable on a single row with the
`value` argument, which turns the variable into a dichotomous one.

``` r

trial |>
  tbl_summary(
    by = trt,
    include = c(grade, stage),
    value = list(grade ~ "III", stage ~ "T4"),
    label = list(grade ~ "Grade III", stage ~ "Stage T4")
  )
```

------------------------------------------------------------------------

Put each statistic in a column of its own with
[`tbl_wide_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_wide_summary.md).
The variables have to be all continuous or all categorical, because they
share the columns.

``` r

trial |>
  tbl_wide_summary(
    include = c(age, marker),
    statistic = c("{N_nonmiss}", "{mean}", "{sd}", "{min}, {max}")
  )
```

------------------------------------------------------------------------

Use a decimal comma throughout. When the decimal mark is a comma, the
thousands separator defaults to a thin space, as in gtsummary.

``` r

options(ltsummary.decimal.mark = ",")

trial |>
  tbl_summary(
    by = trt,
    include = c(age, marker),
    statistic = all_continuous() ~ "{mean} ({sd})",
    missing = "no"
  ) |>
  add_p()
```

``` r


options(ltsummary.decimal.mark = NULL)
```

------------------------------------------------------------------------

## Statistical tests

Choose the tests by variable or by summary type. Arguments are passed to
a test with `test.args`;
[`all_tests()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md)
selects every variable compared with a given test. The [tests
reference](https://tgerke.github.io/ltsummary/reference/tests.md) lists
the built-in tests with the code each one runs.

``` r

trial |>
  tbl_summary(by = trt, include = c(age, marker, grade), missing = "no") |>
  add_p(
    test = list(all_continuous() ~ "t.test", all_categorical() ~ "fisher.test"),
    test.args = all_tests("t.test") ~ list(var.equal = TRUE)
  )
```

------------------------------------------------------------------------

Paired t-test and McNemar’s test. The data are expected in long format,
one row per participant and treatment, with complete pairs only.

``` r

# imagine that each patient received Drug A and Drug B: `id` links the two rows
trial_paired <- trial[c("trt", "marker", "response")]
trial_paired$id <- ave(seq_len(nrow(trial)), trial$trt, FUN = seq_along)

# delete incomplete pairs first
trial_paired <- trial_paired[complete.cases(trial_paired), ]
pair_size <- ave(trial_paired$id, trial_paired$id, FUN = length)
trial_paired <- trial_paired[pair_size == 2, ]

trial_paired |>
  tbl_summary(
    by = trt,
    include = c(marker, response),
    label = list(marker ~ "Marker Level (ng/mL)", response ~ "Tumor Response"),
    statistic = marker ~ "{mean} ({sd})",
    missing = "no"
  ) |>
  add_p(
    test = list(marker ~ "paired.t.test", response ~ "mcnemar.test"),
    group = id
  )
```

------------------------------------------------------------------------

Run a test that is not built in by writing a function that returns a
list or one-row data frame with a `p.value` element. A `method` element
is shown in the footnote. The [tests
reference](https://tgerke.github.io/ltsummary/reference/tests.html#custom-functions)
describes the arguments the function receives.

``` r

ansari <- function(data, variable, by, ...) {
  res <- ansari.test(data[[variable]] ~ as.factor(data[[by]]))
  list(p.value = res$p.value, method = "Ansari-Bradley test")
}

trial |>
  tbl_summary(by = trt, include = c(age, marker), missing = "no") |>
  add_p(test = all_continuous() ~ ansari)
```

------------------------------------------------------------------------

Add a 95% confidence interval around the mean as an extra column.
[`add_ci()`](https://tgerke.github.io/ltsummary/reference/add_ci.md)
puts an interval next to every statistic column; for categorical
variables it is the interval of each proportion.

``` r

trial |>
  tbl_summary(
    include = c(age, marker),
    statistic = all_continuous() ~ "{mean} ({sd})",
    missing = "no"
  ) |>
  modify_header(stat_0 = "**Mean (SD)**") |>
  remove_footnote_header(stat_0) |>
  add_ci()
```

------------------------------------------------------------------------

Report the difference between two treatment groups, as randomized trials
often do. Here the difference in tumor response and in marker level,
each with its confidence interval and p-value.

``` r

trial |>
  tbl_summary(
    by = trt,
    include = c(response, marker),
    statistic = list(
      all_continuous() ~ "{mean} ({sd})",
      all_categorical() ~ "{p}%"
    ),
    missing = "no"
  ) |>
  add_difference() |>
  add_n() |>
  modify_header(all_stat_cols() ~ "**{level}**")
```

------------------------------------------------------------------------

Report an effect size by naming it as the method of
[`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md).
Cohen’s d is the difference in means divided by the pooled standard
deviation, so the two variables below can be compared although their
units differ. `"hedges_g"` and `"smd"` work the same way, and so do
`"paired_cohens_d"` and `"paired_hedges_g"`, which also need `group` to
link the pairs. None of these methods has a p-value.

``` r

trial |>
  tbl_summary(
    by = trt,
    include = c(age, marker),
    statistic = all_continuous() ~ "{mean} ({sd})",
    missing = "no"
  ) |>
  add_difference(test = everything() ~ "cohens_d") |>
  modify_header(estimate = "**Cohen's d**")
```

------------------------------------------------------------------------

Compare each group with a single reference group with
[`add_difference_row()`](https://tgerke.github.io/ltsummary/reference/add_difference_row.md).
It adds rows below each variable and fills them in the column of the
group being compared. The default is one row with the difference;
`statistic` asks for the confidence interval and the p-value as well.
The difference is the reference group minus the other group.

``` r

trial |>
  tbl_summary(
    by = grade,
    include = c(age, response),
    statistic = all_continuous() ~ "{mean} ({sd})",
    missing = "no"
  ) |>
  add_difference_row(
    reference = "I",
    statistic = everything() ~
      c("{estimate}", "{conf.low}, {conf.high}", "{p.value}")
  )
```

------------------------------------------------------------------------

## Other kinds of tables

Cross-tabulate two variables with
[`tbl_cross()`](https://tgerke.github.io/ltsummary/reference/tbl_cross.md).
Margins are added by default;
[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md)
compares the two variables, and `source_note = TRUE` moves the p-value
below the table.

``` r

trial |>
  tbl_cross(row = stage, col = trt, percent = "cell") |>
  add_p(source_note = TRUE) |>
  bold_labels()
```

------------------------------------------------------------------------

Summarize survival curves with
[`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md):
the survival probability at chosen times, or the survival time at chosen
quantiles. Pass a data frame and it fits one
[`survfit()`](https://rdrr.io/pkg/survival/man/survfit.html) model per
variable;
[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md) adds
the log-rank test and
[`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md) and
[`add_nevent()`](https://tgerke.github.io/ltsummary/reference/add_nevent.md)
the counts.

``` r

library(survival)

trial |>
  tbl_survfit(
    y = Surv(ttdeath, death),
    include = c(trt, grade),
    times = c(12, 24),
    label_header = "**{time} Month**"
  ) |>
  add_p() |>
  add_n() |>
  add_nevent()
```

``` r


trial |>
  tbl_survfit(
    y = Surv(ttdeath, death),
    include = trt,
    probs = 0.5,
    label_header = "**Median Survival**"
  )
```

------------------------------------------------------------------------

Tabulate adverse events by system organ class and preferred term with
[`tbl_hierarchical()`](https://tgerke.github.io/ltsummary/reference/tbl_hierarchical.md).
The data have one row per event. `id` identifies the patient, so
somebody with two headaches is counted once, and `denominator` is a data
frame with one row per patient, which gives the percentages. The package
has no adverse event data, so the first lines simulate 150 events for
the patients in `trial`.

``` r

df_patients <- data.frame(id = seq_len(nrow(trial)), trt = trial$trt)
df_terms <- data.frame(
  soc = rep(
    c("Gastrointestinal disorders", "Nervous system disorders"),
    times = c(3, 2)
  ),
  term = c("Nausea", "Vomiting", "Constipation", "Headache", "Dizziness")
)
set.seed(2026)
df_ae <- cbind(
  df_patients[sample(nrow(df_patients), 150, replace = TRUE), ],
  df_terms[sample(5, 150, replace = TRUE, prob = c(5, 2, 1, 4, 2)), ]
)

df_ae |>
  tbl_hierarchical(
    variables = c(soc, term),
    by = trt,
    id = id,
    denominator = df_patients,
    overall_row = TRUE,
    label = list(
      soc = "System organ class",
      term = "Preferred term",
      ..ard_hierarchical_overall.. = "Any adverse event"
    )
  ) |>
  sort_hierarchical() |>
  modify_bold(columns = label, rows = variable != "term")
```

[`sort_hierarchical()`](https://tgerke.github.io/ltsummary/reference/sort_hierarchical.md)
puts the most frequent events first, and
[`filter_hierarchical()`](https://tgerke.github.io/ltsummary/reference/filter_hierarchical.md)
drops the rare ones.
[`tbl_hierarchical_count()`](https://tgerke.github.io/ltsummary/reference/tbl_hierarchical.md)
counts events instead of patients.

------------------------------------------------------------------------

Summarize survey answers with
[`tbl_likert()`](https://tgerke.github.io/ltsummary/reference/tbl_likert.md),
which has one row per question and one column per answer. The questions
have to be factors with the same levels. The answers here are simulated
too.

``` r

answers <- c("Strongly Disagree", "Disagree", "Agree", "Strongly Agree")
set.seed(11235)
df_survey <- data.frame(
  informed = factor(sample(answers, 50, replace = TRUE), levels = answers),
  again = factor(sample(answers, 50, replace = TRUE), levels = answers)
)

df_survey |>
  tbl_likert(
    label = list(
      informed = "I felt well informed about the trial",
      again = "I would take part in a trial again"
    )
  ) |>
  add_n()
```

------------------------------------------------------------------------

## Combining tables

Stratify a summary table by a second variable with
[`tbl_strata()`](https://tgerke.github.io/ltsummary/reference/tbl_strata.md):
one table per stratum, merged side by side under a spanning header, or
stacked with `.combine_with = "tbl_stack"`.
[`tbl_strata_nested_stack()`](https://tgerke.github.io/ltsummary/reference/tbl_strata_nested_stack.md)
shows the strata as indented row headers instead.

``` r

trial |>
  tbl_strata(
    strata = grade,
    .tbl_fun = ~ .x |> tbl_summary(by = trt, include = age, missing = "no"),
    .header = "**Grade {strata}**, N = {n}"
  )
```

``` r


trial |>
  tbl_strata_nested_stack(
    strata = trt,
    .tbl_fun = ~ .x |> tbl_summary(include = c(age, grade), missing = "no") |>
      modify_header(all_stat_cols() ~ "**Summary Statistics**"),
    row_header = "{strata}, n={n}"
  ) |>
  modify_bold(columns = label, rows = tbl_indent_id1 > 0)
```

------------------------------------------------------------------------

Summarize a continuous variable by two categorical variables with
[`tbl_continuous()`](https://tgerke.github.io/ltsummary/reference/tbl_continuous.md):
one forms the rows, the other the columns, and each cell holds a
statistic of the continuous variable.
[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md)
compares it across the row variable with a two-way ANOVA.

``` r

trial |>
  tbl_continuous(variable = age, by = trt, include = grade) |>
  add_p()
```
