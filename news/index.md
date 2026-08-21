# Changelog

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
  [`modify_source_note()`](https://tgerke.github.io/ltsummary/reference/modify_caption.md)
  and
  [`remove_source_note()`](https://tgerke.github.io/ltsummary/reference/modify_caption.md);
  [`modify_column_hide()`](https://tgerke.github.io/ltsummary/reference/modify_column.md),
  [`modify_column_unhide()`](https://tgerke.github.io/ltsummary/reference/modify_column.md),
  [`modify_column_alignment()`](https://tgerke.github.io/ltsummary/reference/modify_column.md),
  [`modify_indent()`](https://tgerke.github.io/ltsummary/reference/modify_column.md),
  [`modify_column_merge()`](https://tgerke.github.io/ltsummary/reference/modify_column.md),
  [`remove_column_merge()`](https://tgerke.github.io/ltsummary/reference/modify_column.md),
  [`modify_fmt_fun()`](https://tgerke.github.io/ltsummary/reference/modify_column.md),
  [`modify_post_fmt_fun()`](https://tgerke.github.io/ltsummary/reference/modify_column.md)
  and
  [`modify_missing_symbol()`](https://tgerke.github.io/ltsummary/reference/modify_column.md);
  [`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize.md),
  [`bold_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize.md),
  [`italicize_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize.md),
  [`italicize_levels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize.md),
  [`bold_p()`](https://tgerke.github.io/ltsummary/reference/bold_italicize.md),
  [`modify_bold()`](https://tgerke.github.io/ltsummary/reference/bold_italicize.md),
  [`modify_italic()`](https://tgerke.github.io/ltsummary/reference/bold_italicize.md),
  [`remove_bold()`](https://tgerke.github.io/ltsummary/reference/bold_italicize.md)
  and
  [`remove_italic()`](https://tgerke.github.io/ltsummary/reference/bold_italicize.md);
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
