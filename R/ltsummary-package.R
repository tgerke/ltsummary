#' @keywords internal
#' @description
#' ltsummary builds presentation-ready summary tables with the interface of
#' gtsummary, computed in base R and rendered with the lt package.
#'
#' Start with [tbl_summary()] and add to it with [add_p()], [add_overall()],
#' [add_n()] and [add_stat_label()], or summarize a model with
#' [tbl_regression()] and [tbl_uvregression()]. [tbl_cross()] builds cross
#' tables, [tbl_survfit()] survival tables, [tbl_hierarchical()] tables of
#' nested counts such as adverse events, and [tbl_rift()] results tables that
#' show counts, rates and model estimates together. Change the appearance with
#' [modify_header()], [modify_footnote_header()], [bold_labels()] and the
#' other `modify_*()` functions, quote results in text with [inline_text()],
#' and hand the table to lt with [as_lt()].
#'
#' The [tbl_summary() tutorial](https://tgerke.github.io/ltsummary/articles/tbl_summary.html)
#' and the
#' [tbl_regression() tutorial](https://tgerke.github.io/ltsummary/articles/tbl_regression.html)
#' walk through a complete table each, and the
#' [FAQ and gallery](https://tgerke.github.io/ltsummary/articles/gallery.html)
#' collects recipes. For users of gtsummary, the
#' [migration article](https://tgerke.github.io/ltsummary/articles/migrating-from-gtsummary.html)
#' lists what carries over unchanged.
"_PACKAGE"

#' @importFrom utils head tail
NULL

#' @importFrom lt lt
NULL
