# ltsummary (development version)

* Documentation rewritten to the depth of gtsummary's. Reference pages have argument sections where they help (`tbl_summary()`, `add_p()`, `modify_table_styling()`, `tests`) and numbered examples that render as tables; the reference index follows gtsummary's grouping; six articles were added:
  - the `tbl_summary()` and `inline_text()` tutorials,
  - the modifier functions walkthrough,
  - the FAQ and gallery,
  - Quarto and R Markdown,
  - the definition of an ltsummary object.
* Column selections combine positive and negative elements the way tidyselect does, e.g. `include = c(age:grade, -marker)` and `statistic = c(everything(), -grade) ~ "{n}"`.
* `add_stat_label(label = variable ~ NA_character_)` blanks the statistic label, as in gtsummary.
* `print()` writes the table into the document when called while knitting, so `print(tbl)` in a loop with `results = "asis"` works.
* `as_lt()` renders a single row of spanning headers, the most lt can show; `modify_spanning_header(level = 2)` stores the header and says so. See [decisions/0009](https://github.com/tgerke/ltsummary/blob/main/decisions/0009-single-spanner-row.md).
* The parity tests against gtsummary also need broom, which gtsummary's `add_p()` uses; broom is listed in `Suggests` and the tests skip without it.
* A `modify_footnote_body()` whose `rows` matched no rows made the table fail to render; it is now ignored.
* A logical vector inside `c()` in a column selection is treated as one mask, so the error for a vector of the wrong length reports that vector's length.

# ltsummary 0.1.0

First release. Descriptive summary tables with the interface of gtsummary 2.5.1, computed in base R and rendered with lt.

* `tbl_summary()` with the `by`, `label`, `statistic`, `digits`, `type`, `value`, `missing`, `missing_text`, `missing_stat`, `sort`, `percent` and `include` arguments. `missing` also accepts a formula list.
* `add_overall()`, `add_n()`, `add_p()` with twelve tests from the stats package and support for custom test functions, and `add_stat_label()`.
* The modifier functions:
  - headers: `modify_header()`, `modify_spanning_header()`, `remove_spanning_header()`, `show_header_names()`;
  - footnotes: `modify_footnote_header()`, `modify_footnote_body()`, `modify_footnote_spanning_header()` and their `remove_*()` counterparts;
  - notes: `modify_abbreviation()` (vectorized, with `prefix`, `sep1` and `sep2`), `remove_abbreviation()`, `modify_caption()`, `modify_source_note()`, `remove_source_note()`;
  - columns and cells: `modify_column_hide()`, `modify_column_unhide()`, `modify_column_alignment()`, `modify_indent()`, `modify_column_merge()`, `remove_column_merge()`, `modify_fmt_fun()`, `modify_post_fmt_fun()`, `modify_missing_symbol()`;
  - emphasis: `bold_labels()`, `bold_levels()`, `italicize_labels()`, `italicize_levels()`, `bold_p()`, `modify_bold()`, `modify_italic()`, `remove_bold()`, `remove_italic()`;
  - rows: `remove_row_type()`.
* `style_number()`, `style_percent()`, `style_pvalue()`, `style_sigfig()`, `style_ratio()` and the `label_style_*()` factories.
* `inline_text()` for quoting cells and patterns of statistics in report text.
* `as_lt()` plus print, format, knitr, litedown and pkgdown methods and `as.data.frame()`.
* `as_ltsummary()`, `modify_table_body()`, `modify_table_styling()`, `assign_summary_type()` and `assign_summary_digits()` for building on the object model.
* The simulated `trial` data set, with the same columns and labels as gtsummary's.
* Formatted output is checked against gtsummary 2.5.1 in the test suite when gtsummary and broom are installed.
