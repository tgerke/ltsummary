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
