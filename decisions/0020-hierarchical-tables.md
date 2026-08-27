# 0020. Hierarchical tables

Date: 2026-08-27

## Context

gtsummary 2.5.1 computes `tbl_hierarchical()` and `tbl_hierarchical_count()` on its cards ARD stack (`ard_stack_hierarchical()`, `brdg_hierarchical()`, `pier_summary_hierarchical()`), which is out of ltsummary's scope. The observed output has enough structure to reproduce by direct counting.

## Decision

`tbl_hierarchical_impl()` counts directly: a rate cell is the number of distinct `id` values among the rows matching the cell's hierarchy path and `by` level (a subject with two events of one term counts once, a missing `id` is a countable value), a count cell is the number of rows, and denominators come only from the `denominator` argument. A data frame denominator counts its rows per `by` level (duplicates count twice, and the `id` linkage is never used), and an integer applies everywhere. Everything else follows the observed rules:

- Rows are built depth first over observed combinations, siblings in C-locale byte order of the level text (`order(method = "radix")`); factor level order is ignored, unused levels never appear, and a combination observed in one column renders zero cells in the others.
- A summary row at depth `d` carries the group pairs `group1..group{min(d, k-1)}` including its own, leaf rows their parents'; the levels of a variable outside `include` become `row_type = "label"` rows with the level text in `var_label` and `label`. The overall row is keyed `"..ard_hierarchical_overall.."`, and the stored `statistic`/`label` inputs always carry that key so `add_overall()` can rebuild faithfully.
- When the last variable of a rate table is an ordered factor and the hierarchy has at least two levels, each subject tabulates once per section at its highest level, all-zero rows are dropped, and the rows keep the factor order when `include` reduces to the last variable alone but resort alphanumerically otherwise (both regimes observed and reproduced).
- The label-column header stacks the variable labels, indented four **no-break** spaces per depth (upstream uses U+00A0 so markdown keeps the indent); the statistic-column headers pick among the four observed templates by which header statistics the denominator provides (`tbl_hierarchical-str:header-noby`, `-noby-noN`, `-withby`, `-withby-noN`, readable from themes with those names).
- The statistics live in a long data frame keyed by the full group path (`group1`, `group1_level`, ..., `variable`, `variable_level`, `column`), the ARD stand-in that `sort_hierarchical()`, `filter_hierarchical()` and `add_overall()` consume.
- `sort_hierarchical()` permutes `table_body` rows only (predicated styling survives); `filter_hierarchical()` subsets `table_body` and the statistics; `add_overall()` rebuilds through `tbl_hierarchical_impl(by = NULL)` and merges with the existing `add_overall_merge()`.

## Deviations, fixed rather than mirrored

- `tbl_hierarchical_count()` with an ordered factor works, counting it like an unordered one; upstream crashes in vctrs.
- A count-table `statistic` referencing `{N}` or `{p}` raises the statistic error naming `"n"` as the only choice; upstream fails deep inside glue.
- cards' side messages (`Denominator set by ...`) are not emitted, and the NA-removal message drops the cli bullet.
- The repeated-variables error exists but is unreachable through selectors, which deduplicate, as upstream's is.
