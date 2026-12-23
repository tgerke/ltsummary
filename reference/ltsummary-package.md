# ltsummary: Presentation-Ready Summary Tables Rendered with 'lt'

ltsummary builds presentation-ready summary tables with the interface of
gtsummary, computed in base R and rendered with the lt package.

Start with
[`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
and add to it with
[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md),
[`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md),
[`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md) and
[`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md),
or summarize a model with
[`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md)
and
[`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md).
[`tbl_cross()`](https://tgerke.github.io/ltsummary/reference/tbl_cross.md)
builds cross tables,
[`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md)
survival tables,
[`tbl_hierarchical()`](https://tgerke.github.io/ltsummary/reference/tbl_hierarchical.md)
tables of nested counts such as adverse events, and
[`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md)
results tables that show counts, rates and model estimates together.
Change the appearance with
[`modify_header()`](https://tgerke.github.io/ltsummary/reference/modify_header.md),
[`modify_footnote_header()`](https://tgerke.github.io/ltsummary/reference/modify_footnote_header.md),
[`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md)
and the other `modify_*()` functions, quote results in text with
[`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md),
and hand the table to lt with
[`as_lt()`](https://tgerke.github.io/ltsummary/reference/as_lt.md).

The [tbl_summary()
tutorial](https://tgerke.github.io/ltsummary/articles/tbl_summary.html)
and the [tbl_regression()
tutorial](https://tgerke.github.io/ltsummary/articles/tbl_regression.html)
walk through a complete table each, and the [FAQ and
gallery](https://tgerke.github.io/ltsummary/articles/gallery.html)
collects recipes. For users of gtsummary, the [migration
article](https://tgerke.github.io/ltsummary/articles/migrating-from-gtsummary.html)
lists what carries over unchanged.

## See also

Useful links:

- <https://github.com/tgerke/ltsummary>

- <https://tgerke.github.io/ltsummary/>

- Report bugs at <https://github.com/tgerke/ltsummary/issues>

## Author

**Maintainer**: Travis Gerke <travisgerke@gmail.com> \[copyright
holder\]

Authors:

- Travis Gerke <travisgerke@gmail.com> \[copyright holder\]

Other contributors:

- gtsummary authors (interface and documentation that ltsummary follows)
  \[copyright holder\]
