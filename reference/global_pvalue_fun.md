# Global p-values in base R

The default `anova_fun` of
[`add_global_p()`](https://tgerke.github.io/ltsummary/reference/add_global_p.md).
For every term of the model formula it tests that all the term's
coefficients are zero, with the statistic
[`car::Anova()`](https://rdrr.io/pkg/car/man/Anova.html) uses for the
model class: an F test for `lm`, a likelihood-ratio test for `glm` and
`coxph`. Other model classes use a Wald chi-square test from
[`vcov()`](https://rdrr.io/r/stats/vcov.html).

## Usage

``` r
global_pvalue_fun(x, type = "III", ...)
```

## Arguments

- x:

  (regression model)  
  A fitted model.

- type:

  (`string`)  
  `"III"` (the default) tests each term with every other term kept in
  the model; `"II"` tests each term that can be dropped while respecting
  marginality, with
  [`stats::drop1()`](https://rdrr.io/r/stats/add1.html).

- ...:

  Not used.

## Value

A data frame with the columns `term`, `df`, `statistic` and `p.value`,
one row per term.

## See also

Other regression tables:
[`add_glance_table()`](https://tgerke.github.io/ltsummary/reference/add_glance_table.md),
[`add_global_p()`](https://tgerke.github.io/ltsummary/reference/add_global_p.md),
[`add_n_regression`](https://tgerke.github.io/ltsummary/reference/add_n_regression.md),
[`add_nevent()`](https://tgerke.github.io/ltsummary/reference/add_nevent.md),
[`add_significance_stars()`](https://tgerke.github.io/ltsummary/reference/add_significance_stars.md),
[`add_vif()`](https://tgerke.github.io/ltsummary/reference/add_vif.md),
[`combine_terms()`](https://tgerke.github.io/ltsummary/reference/combine_terms.md),
[`glance_fun_s3()`](https://tgerke.github.io/ltsummary/reference/glance_fun_s3.md),
[`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md),
[`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md)

## Examples

``` r
global_pvalue_fun(glm(response ~ age + grade, trial, family = binomial))
#>    term df  statistic   p.value
#> 1   age  1 0.02458829 0.8753973
#> 2 grade  2 3.72205767 0.1555126
```
