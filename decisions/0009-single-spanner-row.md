# 0009. One row of spanning headers

Date: 2026-08-21

## Context

`modify_spanning_header(level =)` mirrors gtsummary, where level 2 headers stack above level 1 (gt supports any number of spanner rows, and `tbl_merge()` relies on them). lt 0.3 records every `lt_spanner()` call in the spec, but its runtime (`lt.js`) emits a single `<tr class="lt-spanner-row">`: walking the columns left to right, it takes the first spanner that starts at the current column and skips the columns it covers. With a level 1 spanner over `stat_1:stat_2` and a level 2 spanner over `stat_0:stat_2`, the level 2 spanner is found first at `stat_0` and the level 1 spanner never renders. Which level wins depends on which spanner starts further left, not on `level`.

## Decision

`as_lt()` emits only the spanners of the lowest level present (level 1 in practice). Higher levels are kept in `table_styling$spanning_header` so that `finalize_styling()`, `as.data.frame()` and a future lt with stacked spanners see them. `modify_spanning_header()` emits a message when `level > 1` so the omission is not silent.

The emission order inside the level is unchanged: one `lt_spanner()` call per contiguous run of columns, in display order.

## Consequences

- Tables with one spanner row render identically to gtsummary; tables with stacked spanners lose the upper rows until lt can stack them. This is stated in `?modify_spanning_header` and in the migration article.
- `tbl_merge()` (v0.4) cannot use level 2 spanners for the per-table headers unless lt adds stacking first. Revisit this decision when upgrading lt; the test in `test-modify_header.R` that expects a single `lt_spanner` call for a two-level table is the tripwire.
