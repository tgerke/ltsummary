# Changelog

## ltsummary (development version)

- Documentation rewritten to the depth of gtsummary’s: every reference
  page has argument sections where they help
  ([`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md),
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md),
  [`modify_table_styling()`](https://tgerke.github.io/ltsummary/reference/modify_table_styling.md),
  `tests`) and numbered examples that render as tables, the reference
  index follows gtsummary’s grouping, and six articles were added: the
  [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
  and
  [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  tutorials, the modifier functions walkthrough, the FAQ and gallery,
  ltsummary with Quarto and R Markdown, and the definition of an
  ltsummary object.
- Column selections combine positive and negative elements the way
  tidyselect does, e.g. `include = c(age:grade, -marker)` and
  `statistic = c(everything(), -grade) ~ "{n}"`.
- `add_stat_label(label = variable ~ NA_character_)` blanks the
  statistic label, as in gtsummary.
- [`print()`](https://rdrr.io/r/base/print.html) writes the table into
  the document when called while knitting, so `print(tbl)` in a loop
  with `results = "asis"` works.
- [`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md)
  renders a single row of spanning headers, the most lt can show;
  `modify_spanning_header(level = 2)` stores the header and says so. See
  `decisions/0009-single-spanner-row.md`.

## ltsummary 0.1.0

First release. Descriptive summary tables with the interface of
gtsummary 2.5.1, computed in base R and rendered with lt.

- [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
  with the `by`, `label`, `statistic`, `digits`, `type`, `value`,
  `missing`, `missing_text`, `missing_stat`, `sort`, `percent` and
  `include` arguments. `missing` also accepts a formula list.
- [`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md),
  [`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md),
  [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md)
  with twelve tests from the stats package and support for custom test
  functions, and
  [`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md).
- [`modify_header()`](https://tgerke.github.io/ltsummary/reference/modify_header.md),
  [`modify_spanning_header()`](https://tgerke.github.io/ltsummary/reference/modify_header.md),
  [`remove_spanning_header()`](https://tgerke.github.io/ltsummary/reference/modify_header.md),
  [`show_header_names()`](https://tgerke.github.io/ltsummary/reference/modify_header.md);
  [`modify_footnote_header()`](https://tgerke.github.io/ltsummary/reference/modify_footnote.md),
  [`modify_footnote_body()`](https://tgerke.github.io/ltsummary/reference/modify_footnote.md),
  [`modify_footnote_spanning_header()`](https://tgerke.github.io/ltsummary/reference/modify_footnote.md)
  and their `remove_*()` counterparts;
  [`modify_abbreviation()`](https://tgerke.github.io/ltsummary/reference/modify_abbreviation.md)
  (vectorised, with `prefix`, `sep1` and `sep2`) and
  [`remove_abbreviation()`](https://tgerke.github.io/ltsummary/reference/modify_abbreviation.md);
  [`modify_caption()`](https://tgerke.github.io/ltsummary/reference/modify_caption.md),
  [`modify_source_note()`](https://tgerke.github.io/ltsummary/reference/modify_source_note.md)
  and
  [`remove_source_note()`](https://tgerke.github.io/ltsummary/reference/modify_source_note.md);
  [`modify_column_hide()`](https://tgerke.github.io/ltsummary/reference/modify_column_hide.md),
  [`modify_column_unhide()`](https://tgerke.github.io/ltsummary/reference/modify_column_hide.md),
  [`modify_column_alignment()`](https://tgerke.github.io/ltsummary/reference/modify_column_alignment.md),
  [`modify_indent()`](https://tgerke.github.io/ltsummary/reference/modify_indent.md),
  [`modify_column_merge()`](https://tgerke.github.io/ltsummary/reference/modify_column_merge.md),
  [`remove_column_merge()`](https://tgerke.github.io/ltsummary/reference/modify_column_merge.md),
  [`modify_fmt_fun()`](https://tgerke.github.io/ltsummary/reference/modify_fmt_fun.md),
  [`modify_post_fmt_fun()`](https://tgerke.github.io/ltsummary/reference/modify_post_fmt_fun.md)
  and
  [`modify_missing_symbol()`](https://tgerke.github.io/ltsummary/reference/modify_missing_symbol.md);
  [`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
  [`bold_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
  [`italicize_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
  [`italicize_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
  [`bold_p()`](https://tgerke.github.io/ltsummary/reference/bold_p.md),
  [`modify_bold()`](https://tgerke.github.io/ltsummary/reference/modify_bold_italic.md),
  [`modify_italic()`](https://tgerke.github.io/ltsummary/reference/modify_bold_italic.md),
  [`remove_bold()`](https://tgerke.github.io/ltsummary/reference/modify_bold_italic.md)
  and
  [`remove_italic()`](https://tgerke.github.io/ltsummary/reference/modify_bold_italic.md);
  [`remove_row_type()`](https://tgerke.github.io/ltsummary/reference/remove_row_type.md).
- [`style_number()`](https://tgerke.github.io/ltsummary/reference/style_number.md),
  [`style_percent()`](https://tgerke.github.io/ltsummary/reference/style_percent.md),
  [`style_pvalue()`](https://tgerke.github.io/ltsummary/reference/style_pvalue.md),
  [`style_sigfig()`](https://tgerke.github.io/ltsummary/reference/style_sigfig.md),
  [`style_ratio()`](https://tgerke.github.io/ltsummary/reference/style_ratio.md)
  and the `label_style_*()` factories.
- [`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
  for quoting cells and patterns of statistics in report text.
- [`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md)
  plus print, format, knitr, litedown and pkgdown methods and
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html).
- [`as_ltsummary()`](https://tgerke.github.io/ltsummary/reference/as_ltsummary.md),
  [`modify_table_body()`](https://tgerke.github.io/ltsummary/reference/modify_table_body.md),
  [`modify_table_styling()`](https://tgerke.github.io/ltsummary/reference/modify_table_styling.md),
  [`assign_summary_type()`](https://tgerke.github.io/ltsummary/reference/assign_summary_type.md)
  and
  [`assign_summary_digits()`](https://tgerke.github.io/ltsummary/reference/assign_summary_digits.md)
  for building on the object model.
- The simulated `trial` data set, with the same columns and labels as
  gtsummary’s.
- Formatted output is checked against gtsummary 2.5.1 in the test suite
  when gtsummary is installed.
