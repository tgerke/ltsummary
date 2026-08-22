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
