# 0024. API target: gtsummary 2.7.0

Date: 2026-12-23

## Context

gtsummary 2.7.0 (CRAN 2026-11-28) followed the 2.6.1 release that `0021`
targets. Per `0008`, its NEWS was read and its exported functions and
arguments were compared with those of 2.6.1.

The parity suite passed against 2.7.0 without a code change, and no table
default moved. The exports gain `tbl_svycontinuous()`, `update_header_stats()`
and the `overall_row` argument of `tbl_ard_hierarchical()`, all in the survey
and ARD families. In the functions ltsummary mirrors, five things changed:

- `add_stat_label(label =)` takes a named vector for a continuous2 variable
  and updates the lines it names, by the label shown or by the statistic
  string.
- `add_stat_label(location = "column")` labels the missing row `"n (%)"` for
  `missing_stat = "{N_miss} ({p_miss}%)"`. It was `"n (p%)"`.
- A `digits` list can combine unnamed and named values: the unnamed ones go to
  the statistics in order, then each named one replaces the value of its
  statistic. The names were ignored before.
- `tbl_split_by_rows()` on a list of tables passes on `row_numbers` and
  `variable_level`. Only `variables` was passed before.
- The theme element `add_q-arg:pvalue_fun` is deprecated in favour of
  `pkgwide-fn:pvalue_fun`.

Three of its fixes describe what ltsummary already did: a misspelled
`add_stat_label(location =)` is an error, `tbl_split_by_columns()` names the
column in `groups` that the table lacks, and `tbl_wide_summary()` records its
call. The translation table is unchanged.

## Decision

- The public API, defaults and output strings follow gtsummary 2.7.0. The
  parity pin in `Suggests` and the skips in the parity tests move to 2.7.0.
- The five changes are adopted in 0.10.0. `add_q-arg:pvalue_fun` leaves the
  theme registry and is rejected by name, as `0015` does with the other
  deprecated elements.
- One deviation: a name in `add_stat_label(label =)` that matches no shown
  label and no statistic string is always an error. gtsummary 2.7.0 raises the
  error for a vector shorter than the number of lines, but for a full-length
  one it ignores the names, applies the labels by position and warns that the
  usage is deprecated. With `statistic = age ~ c("{median}", "{mean}")`,
  `label = age ~ c(mean = "Mean", median = "Median")` then puts "Mean" on the
  row of medians. `0008` does not mirror deprecated usage, and here it would
  mislabel a statistic.
- Not mirrored: `tbl_svycontinuous()` and the survey theme elements (survey
  family), `update_header_stats()` (its input is a cards ARD), the changes to
  the `tbl_ard_*()` functions, and unnamed elements in the print engines'
  `addl_cmds` lists.

## Consequences

- A theme that sets `add_q-arg:pvalue_fun` fails in `set_ltsummary_theme()`.
  `pkgwide-fn:pvalue_fun` formats the q-values and every other p-value.
- The parity suite covers each changed behaviour in the block of its function.
- Comments that say where a behaviour was observed stay, as in `0021`.
- The next gtsummary release goes through the same survey before the pin
  moves again.

## Addendum (2026-12-23): an argument the surveys missed

`assign_summary_type()` has had a `dichotomous_values` argument since
gtsummary 2.6.0. gtsummary's NEWS does not mention it, and NEWS and the
NAMESPACE were what `0021` surveyed. The comparison above was between 2.6.1 and
2.7.0, which both have it. ltsummary mirrors it now.

The next survey should compare the arguments of gtsummary's functions with
those of ltsummary's own. On 2.7.0 that comparison finds nothing else missing,
apart from deprecated arguments and those of the survey and ARD methods.
