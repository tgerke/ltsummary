# 0002. Object model mirrors gtsummary; row selectors are formulas

Date: 2026-08-21

## Context

gtsummary separates what a table contains (`table_body`) from how it is styled (`table_styling`, a list of small data frames) and only translates the styling into renderer calls at print time. That separation is what makes `as_gt()`, `as_flex_table()` and friends possible, and it is what makes a later upstream `as_lt()` contribution to gtsummary straightforward. gtsummary stores row selections as quosures, which are not available without rlang.

## Decision

An `ltsummary` object is `list(table_body, table_styling, stats, inputs, call_list)` with class `c("tbl_summary", "ltsummary")`. `table_styling` uses the same element names and columns as gtsummary 2.5.1 so that knowledge transfers. `stats` is a long-format data frame that stands in for gtsummary's `cards` ARD.

Row selectors are stored as one-sided formulas. User-supplied `rows` are captured with `substitute()` and wrapped as `~ expr` with the caller's environment; internal callers build them with `bquote()` and `baseenv()` so constants are inlined. `resolve_rows()` evaluates the formula against `table_body` with `.data` bound to it, so `rows = .data$row_type == "label"` works as in gtsummary. Predicates are resolved to row numbers only in `finalize_styling()`, last entry wins.

## Consequences

- Styling entries are append-only; nothing rewrites an earlier entry.
- `remove_row_type()` and a future `tbl_stack()` do not invalidate stored selectors because they are predicates, not indices.
- Objects that capture a user's environment serialize with that environment, exactly as gtsummary objects do.
