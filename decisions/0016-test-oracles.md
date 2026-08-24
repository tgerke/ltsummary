# 0016. Quantities are tested against independent oracles

Date: 2026-08-24

## Context

0004 allowed pasted gtsummary output as known answers: the `style_*()` reference vectors were produced by running gtsummary 2.5.1, and the regression display tests hard-code the strings gtsummary produces for the same models. That anchors this package's statistical accuracy to another contributed package. CRAN checks confirm a package builds and its examples run, not that its statistics are right, and the R Validation Hub's white paper (2020) asks that tests for statistical functions trace to requirements or to known results. The dependency-closure argument this package makes to validated environments falls apart if its own accuracy evidence routes through gtsummary.

An audit on 2026-08-24 found the computation layer already meets the standard: `add_p()`'s whole registry, `add_ci()`, `add_difference()`, `add_q()`, `add_global_p()`, `add_glance_table()`, `tidy_model()`, the survfit time estimates and survival tests, and every `tbl_summary()`/`tbl_continuous()`/`tbl_cross()` cell statistic are compared to `stats::` calls or hand arithmetic executed in the test. The pasted values sit in the display layer: `test-tbl_regression.R`, `test-tbl_uvregression.R`, the regression block of `test-inline_text.R`, the `style_*()` reference vectors, the survfit quantile confidence limits, and count literals in `test-add_n.R` and `test-add_overall.R`.

## Decision

Quantities and formatting answer to different oracles.

1. Every quantitative expectation (estimate, confidence limit, p-value, N, count) is a live independent computation, a `stats::` or `survival::` call or hand arithmetic executed in the test, with the resulting value in an adjacent comment.
2. Formatting expectations are anchored to the documented rule, not to observed gtsummary output. The `style_*()` reference vectors stay as literals, hand-derived in decimal arithmetic with the rule cited at each boundary case. A test-time reimplementation of half-away-from-zero rounding is not an acceptable oracle: at binary-representation boundaries such as 0.15 it disagrees with decimal arithmetic, which is what `round5()`'s epsilon guard exists to absorb.
3. A frozen literal is asserted beside a live oracle in two cases only: values hand-derived in decimal arithmetic, and sites where the live oracle would repeat the package's own internal call. The survfit quantile path is the one such site; `survfit_at_probs()` calls `stats::quantile()` on the fit, so the hand-derived literals stay as the second anchor.
4. Package formatters may format oracle numbers when the target is the display pipeline. They may not appear in a test whose target is the formatter itself.
5. `snap_body()` snapshots are a regression net. No statistic is anchored by a snapshot alone.
6. `test-parity-gtsummary.R` is the compatibility layer, not accuracy evidence. When a pasted literal leaves a unit file, the configuration it exercised must exist in the parity matrix.

Two sentences of 0004 are superseded: the tier-1 provenance sentence ("The reference vectors were produced by running gtsummary 2.5.1 and are hard-coded") and the final consequence ("Where gtsummary's behaviour is the reference, the observed gtsummary value is pasted into the test with a comment").

## Consequences

- `test-tbl_regression.R`, `test-tbl_uvregression.R` and the regression `inline_text()` block are rewritten as refit oracles against the raw `table_body` columns, with the string layer assembled from the oracle numbers; `test-style.R` keeps its literals under re-derived provenance; `test-add_n.R` and `test-add_overall.R` recompute their counts; the survfit quantile block gains a live oracle beside its literals.
- The parity matrix gains a `style_*()` comparison and a Poisson regression case.
- The review criterion for any new test: every number must be checkable without gtsummary installed.
- Snapshots must not change during the migration. A changed snapshot is a real numerical discrepancy and stops the work until explained.
