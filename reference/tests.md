# Tests available in add_p()

The `test` argument of
[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md)
accepts the name of a built-in test, the name of a function, or a
function. Built-in tests, all from the `stats` package:

## Details

|  |  |  |
|----|----|----|
| Name | Description | Variable types |
| `"t.test"` | Welch two-sample t-test | continuous, two `by` levels |
| `"paired.t.test"` | Paired t-test (needs `group`) | continuous, two `by` levels |
| `"oneway.test"` | One-way ANOVA not assuming equal variances | continuous |
| `"kruskal.test"` | Kruskal-Wallis rank sum test | continuous |
| `"wilcox.test"` | Wilcoxon rank sum test | continuous, two `by` levels |
| `"paired.wilcox.test"` | Wilcoxon signed rank test (needs `group`) | continuous, two `by` levels |
| `"mood.test"` | Mood two-sample test of scale | continuous, two `by` levels |
| `"chisq.test"` | Pearson's chi-squared test with continuity correction | categorical |
| `"chisq.test.no.correct"` | Pearson's chi-squared test without correction | categorical |
| `"fisher.test"` | Fisher's exact test | categorical |
| `"prop.test"` | Two-sample test for equality of proportions | dichotomous, two `by` levels |
| `"mcnemar.test"` | McNemar's test (needs `group`) | categorical, two `by` levels |

## Custom tests

A custom test is a function with arguments `data`, `variable`, `by` and
`...` that returns a data frame or list with an element `p.value` and,
optionally, `method` (used in the footnote), `estimate`, `std.error`,
`parameter`, `statistic`, `conf.low` and `conf.high`. For example:

    my_ttest <- function(data, variable, by, ...) {
      res <- t.test(data[[variable]] ~ as.factor(data[[by]]))
      list(p.value = res$p.value, method = "Student's t-test")
    }
    tbl_summary(trial, by = trt, include = age) |> add_p(test = age ~ my_ttest)

## See also

Other add statistics:
[`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md),
[`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md),
[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md),
[`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md)
