# Model statistics for add_glance_table()

Returns the function that computes the statistics of a model for
[`add_glance_table()`](https://tgerke.github.io/ltsummary/reference/add_glance_table.md)
and
[`add_glance_source_note()`](https://tgerke.github.io/ltsummary/reference/add_glance_table.md):
a base-R function with the columns of
[`broom::glance()`](https://generics.r-lib.org/reference/glance.html)
for `lm`, `glm` and `coxph` models, and
[`broom::glance()`](https://generics.r-lib.org/reference/glance.html)
itself for other classes (broom must then be installed). To report other
statistics, pass a function to the `glance_fun` argument of those
functions instead.

## Usage

``` r
glance_fun_s3(x, ...)
```

## Arguments

- x:

  (regression model)  
  A fitted model.

- ...:

  Not used.

## Value

A function that takes a model and returns a one-row data frame.

## See also

Other regression tables:
[`add_glance_table()`](https://tgerke.github.io/ltsummary/reference/add_glance_table.md),
[`add_global_p()`](https://tgerke.github.io/ltsummary/reference/add_global_p.md),
[`add_n_regression`](https://tgerke.github.io/ltsummary/reference/add_n_regression.md),
[`add_nevent()`](https://tgerke.github.io/ltsummary/reference/add_nevent.md),
[`add_significance_stars()`](https://tgerke.github.io/ltsummary/reference/add_significance_stars.md),
[`add_vif()`](https://tgerke.github.io/ltsummary/reference/add_vif.md),
[`combine_terms()`](https://tgerke.github.io/ltsummary/reference/combine_terms.md),
[`global_pvalue_fun()`](https://tgerke.github.io/ltsummary/reference/global_pvalue_fun.md),
[`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md),
[`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md)

## Examples

``` r
glance_fun_s3(lm(age ~ marker, trial))(lm(age ~ marker, trial))
#>      r.squared adj.r.squared    sigma  statistic  p.value df    logLik     AIC
#> 1 0.0002208025  -0.005427668 11.60587 0.03909068 0.843496  1 -691.8048 1389.61
#>        BIC deviance df.residual nobs
#> 1 1399.172 23841.22         177  179
```
