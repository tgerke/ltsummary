# 0019. Likert, wide and custom summaries

Date: 2026-08-27

## Context

gtsummary 2.5.1's remaining summary builders (`tbl_likert()`, `tbl_wide_summary()`, and `tbl_custom_summary()` with its `ratio_summary()` and `proportion_summary()` helpers) are built on its cards ARD stack. ltsummary reproduces their observed behaviour on the existing `tbl_summary()` computation core (`compute_summary_stats()` and friends), with a sibling `compute_custom_stats()` for the user-function cells.

## Decision

- Classes: `c("tbl_likert", "ltsummary")` and `c("tbl_wide_summary", "ltsummary")`, whose method surface is the generic machinery plus `add_n()` on the likert table (`lts_add_n.tbl_likert` aliases the `tbl_summary` method, which reads only `inputs$data` and `inputs$include`); and `c("tbl_custom_summary", "tbl_summary", "ltsummary")`, which inherits the whole `tbl_summary` surface and adds its own `add_overall()` (a rebuild with `overall_row = FALSE`, since the stored data already carries `.overall`) and `inline_text()` (the stats-alias trick of `tbl_continuous`).
- The `stat_fns` calling contract is what gtsummary 2.5.1 passes, observed with probe functions: `x`, `data`, `full_data`, `variable`, `by`, `strata`. Its documentation also promises `type` and `stat_display`; they are not passed there, and not here. `data` excludes the `by` column, the variable's own column (categorical), and rows where the variable is missing; `full_data` excludes the missing rows of categorical variables only; `by` gains the variable's own name for categorical cells and is `character(0)` for continuous cells without `by`; empty cells and unused factor levels are still called, with zero rows.
- Custom-summary digits always run through `assign_summary_digits()` with every variable treated as continuous: upstream's `missing(digits)` guard is defeated by its own selector processing, so the cascade runs there too. `guess_continuous_digits()` gained a non-numeric branch returning 0 digits, reproducing upstream's quantile-on-a-factor-errors-into-0 path; it is unreachable from the other builders.
- `continuous_summary()` is `deprecate_stop` in gtsummary 2.5.1 and is not mirrored (the 0008 rule).

## Deviations, fixed or widened rather than mirrored

- A `stat_fns` return that is not a one-row data frame becomes a captured per-cell error and an `"NA"` cell, reported like any failed statistic; upstream corrupts the table with list-columns.
- Only the displayed level of a dichotomous variable is computed; upstream calls the function for every level and discards the rest, so only side effects differ.
- `tbl_wide_summary()` records a clean `call_list` (upstream's assignment inside `append()` pollutes its own), and its header statistics carry ltsummary's full `modify_stat_*` set where upstream sets only `level`.
- `tbl_likert()`'s level-mismatch error suggests `factor(x, levels = )` instead of `forcats::fct_unify()`.
- `add_ci()` on a custom summary table errors, as it does upstream; it is documented as unsupported.

## Consequences

- `add_overall_merge()` looks up `tbl_custom_summary` statistics alongside `tbl_summary` and `tbl_continuous`.
- The parity suite pins all three builders cell for cell against gtsummary 2.5.1, including the ratio and proportion helpers, `overall_row`, missing rows, `continuous2`, and the inherited `add_p()`/`add_stat_label()` surface.
