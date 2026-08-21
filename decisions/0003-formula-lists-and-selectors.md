# 0003. Formula-list arguments and the supported selector subset

Date: 2026-08-21

## Context

gtsummary's per-variable arguments (`label`, `statistic`, `digits`, `type`, `value`, `sort`, `test`) accept a formula or a list of formulas whose left-hand side selects variables and whose right-hand side is the value. Variable selection accepts the full tidyselect language. Without tidyselect we have to choose what to support.

## Decision

Formula lists are parsed by `resolve_formula_list()`: a single formula, a list of formulas, or a named list. Left-hand sides are evaluated by the base-R `eval_select()`; later entries win when a variable is selected twice.

`eval_select()` supports: bare column names, character vectors, `c()`, negation with `-`, integer positions, variables in the calling environment that hold names, the exported selectors `all_continuous()`, `all_continuous2()`, `all_categorical()`, `all_dichotomous()`, `all_stat_cols()`, `all_tests()`, and these tidyselect-style helpers: `everything()`, `all_of()`, `any_of()`, `starts_with()`, `ends_with()`, `contains()`, `matches()`, `where()`, `last_col()`. The helpers are not exported; they are bound inside the selection environment, so they work regardless of whether tidyselect is attached.

Not supported: `num_range()`, boolean `&`/`|` between selections, `!` negation, and data-masking expressions.

## Consequences

- Most gtsummary code runs unchanged. Code that uses an unsupported helper gets an error naming the helper.
- `by` and `include` in `tbl_summary()` accept the same forms.
