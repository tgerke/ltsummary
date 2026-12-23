# 0008. API target: gtsummary 2.5.1

Date: 2026-08-21

## Context

gtsummary moves quickly (2.4.0 to 2.5.1 within a few months, with a rewritten `style_number()` along the way). A mirror has to name the version it mirrors.

## Decision

The public API, defaults and output strings follow gtsummary 2.5.1, the CRAN release at the time of writing. Functions and arguments that 2.5.1 marks deprecated are not mirrored: `modify_footnote()` (use `modify_footnote_header()`, `modify_footnote_body()`, `modify_footnote_spanning_header()`, `modify_abbreviation()`), `modify_column_indent()` (use `modify_indent()`), `tbl_split()` (use `tbl_split_by_rows()`/`tbl_split_by_columns()`), and the `quiet`, `update` and `style_percent(symbol)` arguments.

Three features from gtsummary's unreleased development version are adopted early because they cost almost nothing and will otherwise be a breaking change later: per-variable formula-list syntax for `tbl_summary(missing =)`, `text_interpret = "none"`, and a vectorised `modify_abbreviation()` with `prefix`, `sep1` and `sep2`.

`modify_footnote_symbol()` is deliberately not supported: lt numbers footnotes itself.

## Consequences

- When a new gtsummary release changes a default, the change is adopted here in a minor release and noted in NEWS with the gtsummary version it follows.
- The parity oracle pin in `Suggests` moves with this decision (see 0004).

## Addendum (2026-08-21): attribution

The reference pages and articles follow gtsummary's wording and structure on purpose, so that gtsummary's documentation describes ltsummary's behaviour too. gtsummary is MIT-licensed (copyright gtsummary authors); its notice is reproduced in `LICENSE.md`, the gtsummary authors are listed as copyright holders in `DESCRIPTION`, and the README states that ltsummary is an independent re-implementation with no affiliation. Articles that follow a gtsummary article say so in their first line.

## Addendum (2026-09-04): target moved to 2.6.1

gtsummary 2.6.0 and 2.6.1 were surveyed and adopted in ltsummary 0.8.0; see
`0021` for what changed and what stays unmirrored. The rules above are
unchanged.

## Addendum (2026-12-23): target moved to 2.7.0

gtsummary 2.7.0 was surveyed and adopted in ltsummary 0.10.0; see `0024` for
what changed and what stays unmirrored. The rules above are unchanged.
