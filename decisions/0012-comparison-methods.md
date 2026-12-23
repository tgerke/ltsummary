# 0012. Comparison methods are computed in base R, or not mirrored

Date: 2026-08-22

## Context

gtsummary's `add_difference()` computes through cardx, which wraps the smd package for standardized mean differences, effectsize for Cohen's d and Hedges' g, emmeans for marginal means, lme4 for random-intercept models and broom.helpers for the ANCOVA. Its `add_ci()` wraps cardx's proportion intervals and the one-sample `t.test()` and `wilcox.test()`. None of those packages can be imported here (0001).

## Decision

`add_difference()` and `add_p(adj.vars =)` share the `add_p()` pipeline: the test registry in `R/tests.R` records which function each method is built in for, `default_test()` chooses per calling function, and `add_test_results()` shows and formats the estimate columns for `add_difference()`.

Two methods are re-implemented:

- `ancova` is `lm(variable ~ by + adj.vars)` with the levels of `by` reversed so the estimate is level 1 minus level 2, and `confint()`'s t interval, the values broom reports. It is the default for continuous variables whenever `adj.vars` is given, in both functions.
- `smd` reproduces `smd::smd(std.error = TRUE)`: population variances for numeric variables, the multinomial covariance of the level proportions for factors and characters, the Moore-Penrose inverse of the average covariance computed by SVD with MASS's tolerance, and Hedges and Olkin's standard error. It matches the smd package to 1e-12 on every `trial` variable. The limits are `estimate ± qnorm() * std.error` at `conf.level`; gtsummary's are always 95% because cardx is never told the level, which its tests exercise but its headers contradict.

`add_ci()` computes its intervals in base R as cardx does: `prop.test()` for the Wilson intervals, `binom.test()` for Clopper-Pearson, closed forms for Wald, Agresti-Coull and Jeffreys, and the one-sample `t.test()` and `wilcox.test()` for means. The proportion's denominator follows `tbl_summary(percent =)` exactly as cardx's column, row and cell calculations do, including the all-TRUE row proportions of a table without `by`. The columns are merged into the table by `add_stat_columns()`, the core of `add_stat()`, which is public as in gtsummary.

Not mirrored, by design: `cohens_d`, `hedges_g`, `paired_cohens_d`, `paired_hedges_g` (effectsize, not installed locally so there would be no oracle), `emmeans`, `lme4` and `ancova_lme4`. A method that is not built in for the calling function is looked up as a user function, as gtsummary does, so `add_difference(test = ~ "kruskal.test")` fails per variable rather than at the call.

Two rules of gtsummary's result handling are adopted: a failed test leaves every statistic missing, so the hidden columns exist either way, and a column is added only when some method returned the statistic, so a table of standardized mean differences has no `p.value` column.

## Consequences

- `add_difference()` matches gtsummary cell for cell on `trial` for every built-in method; the parity block skips the smd cases without smd and the ANCOVA cases without broom.helpers.
- `add_p(adj.vars =)` is no longer an error; categorical variables still have no default test with `adj.vars`, as upstream.
- A future effect-size method needs effectsize installed as the parity oracle and a base-R noncentral t interval.

## Addendum (2026-08-24): add_difference_row()

`add_difference_row()` reuses this registry with `calling_fun = "add_difference"`, one pairwise `run_test()` per non-reference level on the two levels' subset with the reference level first, which yields the reference-minus-compared sign for every method (ancova reverses the levels itself, so its coefficient comes out the same way). Facts established by running gtsummary 2.5.1 and mirrored here:

- Each element of `statistic` becomes one `row_type = "difference_row"` row with `variable = paste0(v, "-row_difference")`, inserted after the variable's last row; a repeated call therefore inserts its rows above the previous batch. `header` adds an unindented label row with no `test_name`.
- Row labels per method: t.test and paired.t.test "Mean Difference" / "t Statistic" / "Degrees of Freedom"; wilcox.test "Median of the Difference" and, as cardx labels it, "X-squared Statistic"; prop.test "Rate Difference" / "X-squared Statistic" / "Degrees of Freedom"; ancova "Coefficient" / "Standard Error" with a bare "statistic"; smd "Standardized Mean Difference" / "Standard Error". `conf.low`/`conf.high`/`p.value` are uniform, the exact template `"{conf.low}, {conf.high}"` becomes "95% CI" at the requested level, and a custom test gets the bare statistic names.
- `estimate_fun` formats every statistic except the p-value, so a prop.test chi-squared statistic renders as a percentage upstream too.
- `test_name` is updated only on the included variables' rows; earlier difference rows keep theirs. A failed test still adds its row with the literal text "NA". No footnote is added. `add_overall()` after the call fails on the body-match guard, as upstream.

Two upstream bugs are fixed, not mirrored: a `statistic` template naming a statistic the method does not return raises a clean error naming both (upstream leaks an internal glue error), and a numeric `reference` on a numeric `by` is accepted through `as.character()` (upstream crashes in a coercion even though `"0"` works). The percent warning uses the corrected wording of the `add_difference()` warning above.

## Addendum (2026-09-04): the effect sizes

`cohens_d`, `hedges_g`, `paired_cohens_d` and `paired_hedges_g` are mirrored in 0.10.0, with effectsize (1.0.3) installed as the parity oracle in Suggests, so the "not mirrored" line above no longer covers them. What gtsummary 2.6.1 computes, read from its wrappers, from cardx and from effectsize's source:

- Unpaired: the first level of `by` minus the second, over the pooled standard deviation (`pooled_sd = TRUE`), or over the root mean of the two variances with Welch's degrees of freedom (`pooled_sd = FALSE`, alias `var.equal`, which wins when both are given). Paired: the mean of the pair differences over their standard deviation, on the complete pairs of the wide reshape `paired_wide()` already does for the paired tests. `mu` shifts the difference. `alternative` makes the interval one-sided: the two-sided interval at 2 * conf.level - 1 with the open bound infinite. Hedges' g multiplies the estimate and the limits by J = G(df/2) / (sqrt(df/2) G((df - 1)/2)).
- The interval is the noncentral t interval: the two noncentrality parameters whose alpha/2 and 1 - alpha/2 quantiles at the degrees of freedom equal the t statistic, times the root of the variance factor. effectsize finds the pair with a joint Nelder-Mead `optim()` on the sum of absolute quantile errors, which stops short on that non-smooth objective: on `trial` its roots miss the tail probabilities by up to 8e-8 (`pt()` gives 0.02500008 at its upper paired root). `ncp_t_limits()` finds each root of `pt()` with `uniroot()` to 1e-10 instead; those roots hit the probabilities to 1e-14. The limits agree to 2e-8 unpaired and 2e-7 paired on `trial`, the parity block compares them at 1e-6, and the formatted cells match.
- The result carries `estimate`, `conf.low`, `conf.high` and `method` only, the method strings being cardx's ("Cohen's D", "Hedge's G", "Paired Cohen's D", "Paired Hedge's G"), so the table gets no p-value column, as with `smd`, and `add_difference_row()` labels the estimate "Effect Size Estimate". gtsummary formats a dichotomous variable's effect size as a percentage through the default `estimate_fun`; so does ltsummary, and the parity block pins it.
- Two deviations. A `test.args` name effectsize would drop silently is an error naming it and the accepted names, and a non-numeric variable is an error naming the method where effectsize says "Cannot compute effect size for a non-numeric vector."
