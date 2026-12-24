# 0004. Testing policy

Date: 2026-08-21

## Context

The package re-implements statistics and formatting that gtsummary has already validated. The risk is silent numerical or textual divergence, and the second risk is tests that break whenever `lt` changes its JSON spec.

## Decision

Three tiers, in order of authority:

1. Known-answer tests on tiny, hand-computable data frames, plus reference vectors for every `style_*()` function. The reference vectors were produced by running gtsummary 2.5.1 and are hard-coded, so these tests never need gtsummary installed.
2. Snapshots of `table_body` (`snap_body()`, which rounds numeric columns to four significant figures so platforms agree), one per builder and modifier, next to that function's known-answer tests. A body snapshot must never change because of an lt upgrade.
3. A small number of lt-spec snapshots (`snap_lt()`, the JSON emitted by `format(as_lt(x), assets = FALSE)`), one per styling feature, in `test-as_lt.R`. These may change when lt changes and are reviewed and re-accepted deliberately.

Parity tests in `test-parity-gtsummary.R` compare `as.data.frame()` output and numeric p-values against gtsummary on `gtsummary::trial` across a configuration matrix. They skip unless gtsummary >= 2.5.1 and broom are installed (gtsummary's `add_p()` computes through cardx, which needs broom). Header markdown, footnote wording and styling internals are not compared.

The oracle version is pinned in `Suggests` (`gtsummary (>= 2.5.1)`). When gtsummary releases, re-run the parity suite before bumping the pin.

## Consequences

- A failing parity test means either a bug here or a deliberate gtsummary change; the NEWS file of the new gtsummary release decides which.
- Coverage target: 90% overall, 100% for `style.R`, `stats-summary.R` and `utils-formula-list.R`, checked with `covr::package_coverage()` before a release; there is no coverage job in CI.
- Expected values are literals or the result of the matching `stats::` call, never the output of the function under test. Where gtsummary's behaviour is the reference, the observed gtsummary value is pasted into the test with a comment.

## Addendum (2026-08-24): superseded in part by 0016

Pasted gtsummary values are no longer an accepted oracle. Quantities are computed live from `stats::`/`survival::` or hand arithmetic in the test; the `style_*()` reference vectors are hand-derived from the documented rules. See `0016-test-oracles.md`.

## Addendum (2026-12-24): parity suites are skipped on CRAN

`test-parity-gtsummary.R`, `test-parity-rifttable.R` and the comparison of `trial` with `gtsummary::trial` in `test-data.R` start with `skip_on_cran()`. They compare output with whatever release of the other package is installed, so a gtsummary release that rewords a footnote would fail ltsummary's checks on CRAN, and CRAN gives a deadline for the fix. `devtools::test()`, `devtools::check()` and GitHub Actions set `NOT_CRAN` and still run them, and a failure there is handled as described above.

The oracle tests of `0016` stay on CRAN. They compare numbers within a tolerance, and a difference there would be a finding.
