# 0013. Combined tables scope row predicates with tbl_id columns

Date: 2026-08-23

## Context

gtsummary 2.5.1 combines tables in three ways: `tbl_stack()` appends bodies and rewrites every stored row quosure to `tbl_id1 == i & (expr)`, `tbl_merge()` full-joins bodies on `merge_vars` and renames each table's columns and row expressions with a `_i` suffix, and the `tbl_strata()` family builds per-stratum tables and hands them to one of the first two. Rendering-wise, gt shows `group_header` as row groups, and `tbl_merge()`'s per-table spanners are written at level 1 through `modify_spanning_header()`, overriding any level-1 spanner the inputs carried. ltsummary stores row selectors as formulas or positional/function selectors (decisions/0002), renders with lt, whose 0.3 runtime draws one spanner row (decisions/0009) but has manual row groups (`lt_group()`), and had a first-table-wins `stack_tables()` inside `tbl_uvregression()`.

## Decision

One stacking core (`stack_tables()` in `R/tbl_stack.R`) serves `tbl_stack()`, `tbl_uvregression()` and `tbl_strata_nested_stack()`. Every styling entry of table `i` is scoped to its rows through the hidden `tbl_id<k>` column: formulas become `tbl_id1 == i & (rhs)` in their original environment, and positional, logical and function selectors become a function that evaluates the original selector within table `i`'s rows, so decision 0002's predicates-not-indices property survives. `cols_merge` entries are collapsed to one row per column and pattern with OR-ed row predicates, because `finalize_styling()` keeps only the last entry per column. `tbl_merge()` reproduces `dplyr::full_join()` order with a match-based join (`full_join_lite()`), renames symbols in row formulas through `substitute()` (which reaches `.data$col` but, as in gtsummary, not `.data[["col"]]`), and writes its spanners at level 1 on the copies stored in `$tbls`, so 0009's level-2 limitation never applies to it. `groupname_col` renders as `lt_group()` separator rows, and `as.data.frame()` prints the label on the first row of each group.

Deliberate deviations from gtsummary: `first_unhidden_column()` skips `groupname_col`, so `bold_labels()` on a grouped stack bolds the label column (upstream it lands on the hidden group column and nothing visible changes); `tbl_strata_nested_stack()` forwards `...` to `.tbl_fun` and keeps `.tbl_fun` in `inputs` (documented upstream, not implemented there); error messages are plain `stop()` text where gtsummary's are dplyr/vctrs/purrr internals (empty `tbls`, missing `strata`), and the "merge_vars columns to do uniquely identify" typo is corrected; `tbl_merge()`'s `call_list` does not carry the `modify_column_hide` entry that leaks upstream; the deprecated `.quiet` argument is not mirrored (decisions/0008); `tbl_strata()` accepts data frames only, not survey designs. `tbl_strata()`'s stratum ids replicate `cli::cli_format()` with `encodeString(quote = "\"")` for character values, and stratum order replicates `dplyr::arrange()` with `order(method = "radix")`.

## Consequences

- The parity suite compares all five functions cell for cell with gtsummary, including `names(tbls)`, `df_strata`, the nested row headers and the visible spanning headers. Spanners are compared on visible columns only, because the hidden regression columns differ by design (decisions/0010).
- `tbl_uvregression()` is built on the core: its `table_body` gains a leading hidden `tbl_id1` column and each model's styling stays scoped to its rows. The body snapshots were re-accepted for that column.
- Positional row selectors are interpreted within the table they were recorded on when stacking, and pass through `tbl_merge()` unrenamed (gtsummary rewrites neither).
- lt renders one row group per unique label, so two stacked tables with the same `group_header` share one group, as `as_tibble()` groups them in gtsummary.
- In `tbl_strata_nested_stack()`, sub-tables without a base indent rule get one (`tbl_indent_id1 == 0`) placed before their own rules, so label rows indent under the row headers exactly as upstream.
