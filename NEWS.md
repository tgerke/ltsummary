# ltsummary 0.1.0

First release. Descriptive summary tables with the interface of gtsummary 2.5.1, computed in base R and rendered with lt.

* `tbl_summary()` with the `by`, `label`, `statistic`, `digits`, `type`, `value`, `missing`, `missing_text`, `missing_stat`, `sort`, `percent` and `include` arguments. `missing` also accepts a formula list.
* `add_overall()`, `add_n()`, `add_p()` with twelve tests from the stats package and support for custom test functions, and `add_stat_label()`.
* `modify_header()`, `modify_spanning_header()`, `remove_spanning_header()`, `show_header_names()`; `modify_footnote_header()`, `modify_footnote_body()`, `modify_footnote_spanning_header()` and their `remove_*()` counterparts; `modify_abbreviation()` (vectorised, with `prefix`, `sep1` and `sep2`) and `remove_abbreviation()`; `modify_caption()`, `modify_source_note()` and `remove_source_note()`; `modify_column_hide()`, `modify_column_unhide()`, `modify_column_alignment()`, `modify_indent()`, `modify_column_merge()`, `remove_column_merge()`, `modify_fmt_fun()`, `modify_post_fmt_fun()` and `modify_missing_symbol()`; `bold_labels()`, `bold_levels()`, `italicize_labels()`, `italicize_levels()`, `bold_p()`, `modify_bold()`, `modify_italic()`, `remove_bold()` and `remove_italic()`; `remove_row_type()`.
* `style_number()`, `style_percent()`, `style_pvalue()`, `style_sigfig()`, `style_ratio()` and the `label_style_*()` factories.
* `inline_text()` for quoting cells and patterns of statistics in report text.
* `as_lt()` plus print, format, knitr, litedown and pkgdown methods and `as.data.frame()`.
* `as_ltsummary()`, `modify_table_body()`, `modify_table_styling()`, `assign_summary_type()` and `assign_summary_digits()` for building on the object model.
* The simulated `trial` data set, with the same columns and labels as gtsummary's.
* Formatted output is checked against gtsummary 2.5.1 in the test suite when gtsummary is installed.
