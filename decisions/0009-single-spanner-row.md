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

## Addendum (2026-08-23): tbl_merge() writes level 1

gtsummary 2.5.1's `tbl_merge()` turns out to write its per-table spanners at level 1 through `modify_spanning_header()`, replacing any level-1 spanner the inputs carried, so the level-2 concern above never applies to it. ltsummary's `tbl_merge()` does the same (`decisions/0013`). Stacked spanner rows remain out of reach for tables that keep a level-2 header explicitly.

## Addendum (2026-12-23): numbers of footnotes on spanning headers

gtsummary numbers a footnote on a spanning header before those of the column headers and the body, and shows its number in the header. `as_lt()` listed it last, and the header had no number. Both now follow gtsummary.

- **Order.** lt numbers footnotes in the order of the `lt_footnote()` calls, so `as_lt()` emits the ones for spanning headers first, from left to right. The body comes last and goes row by row; it used to follow the order in which the footnotes were added. A footnote on a header that is not shown is left out.
- **Number in the header.** `lt.js` looks up a spanner's footnotes by its label. A label marked as HTML with `I()` is an array in the spec and never equals the string in the footnote's location, so lt 0.5 to 1.0 number only plain-text labels. Labels here are HTML unless `text_interpret = "none"`. `mark_spanners()` in `R/as_lt.R` therefore writes lt's own `<sup class="lt-fnref">` into the label, counting as lt counts. It runs after `include` is applied, so no header shows the number of a footnote that was dropped.
- **RTF.** `lt_export()` strips the tags from a label, and "N = 200" with footnote 1 would read "N = 2001". Brackets in `<span hidden>` around the number make it "N = 200 [1]". The note itself is missing from the file, like every other footnote (`0023`).
- **Columns.** `modify_footnote_spanning_header()` stored the footnote for each selected column, which put it on every spanning header above the selection. gtsummary uses the first selected column. Here it is the first one under a spanning header, so `all_stat_cols()` works when the overall column has none, where gtsummary stops with an error. The footnote is stored with that one column and goes away when the column is hidden later, as in gtsummary.

The numbers and the footnote lists were compared with gtsummary 2.7.0 and gt 1.3.0. Five tables with footnotes in the body are identical, and so are 16 of 20 with a footnote on a spanning header. In three of the others, gtsummary stops with an error: a footnote given through a column that is not the first under its spanning header, one given with `all_stat_cols()` when the overall column has no spanning header, and one on a column without any. ltsummary marks the header in the first two and leaves the footnote out in the third. The fourth has two rows of spanning headers, of which lt shows one.

`mark_spanners()` can go once the lowest supported lt finds HTML labels (reported as [yihui/lt#82](https://github.com/yihui/lt/issues/82)). It does no harm with an lt that does: the footnote names the label without the number, so that lt finds no match and does not number the header twice.
