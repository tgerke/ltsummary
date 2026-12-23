#' Stratified tables
#'
#' @description
#' Builds one table per stratum of `data` and combines them into a single
#' table with [tbl_merge()] (side by side, the default) or [tbl_stack()]
#' (on top of each other). The tables are built independently within each
#' stratum, so combining works best when they are alike; see [tbl_merge()].
#' The interface is that of `gtsummary::tbl_strata()`.
#'
#' `tbl_strata()` passes each stratum's data frame to `.tbl_fun` as `.x`;
#' `tbl_strata2()` also passes the stratum's evaluated `.header` as `.y`.
#' The data frame handed to `.tbl_fun` no longer contains the strata
#' columns. Rows where a strata column is `NA` form their own stratum,
#' labelled `"NA"`.
#'
#' The deprecated `.quiet` argument of gtsummary is not mirrored; pass
#' `.combine_args = list(quiet = TRUE)` to silence the combine step.
#'
#' @param data (`data.frame`)\cr A data frame.
#' @param strata ([selector][select_helpers])\cr Columns of `data` to
#'   stratify by. Only observed combinations of their values appear.
#' @param .tbl_fun (`function` or `formula`)\cr The table built within each
#'   stratum: a function of the stratum's data frame, or a one-sided formula
#'   where `.x` is the data frame, e.g. `~ .x |> tbl_summary() |> add_p()`.
#'   In `tbl_strata2()` the stratum's header is available as `.y`.
#' @param ... Additional arguments passed to `.tbl_fun`.
#' @param .sep (`string`)\cr Separator between the values of several strata
#'   variables in the headers. Default is `", "`.
#' @param .combine_with (`string`)\cr `"tbl_merge"` or `"tbl_stack"`, the
#'   function that combines the stratified tables. Default is
#'   `"tbl_merge"`.
#' @param .combine_args (named `list`)\cr Additional arguments passed to the
#'   combine function, e.g. `list(group_header = NULL)` to stack without
#'   group rows.
#' @param .header (`string`)\cr Header placed over (merge) or above (stack)
#'   each stratum's table. The values `{strata}` (the stratum), `{n}` (rows
#'   in the stratum), `{N}` (rows in `data`) and `{p}` (`n/N`) are available
#'   in braces. Default is `"**{strata}**"` when merging and `"{strata}"`
#'   when stacking.
#'
#' @return A table of class `c("tbl_strata", <combine class>, "ltsummary")`
#'   whose `df_strata` element records the strata and their headers.
#' @family stack and merge
#' @family table builders
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # a summary table within each tumor grade
#' trial |>
#'   tbl_strata(
#'     strata = grade,
#'     .tbl_fun = ~ .x |>
#'       tbl_summary(by = trt, include = c(age, stage), missing = "no"),
#'     .header = "**Grade {strata}**, N = {n}"
#'   )
#'
#' # Example 2 ----------------------------------
#' # stacked instead of merged, with the header as the group row; the column
#' # header is the first table's, so it should not carry that stratum's N
#' trial |>
#'   tbl_strata(
#'     strata = grade,
#'     .tbl_fun = ~ .x |>
#'       tbl_summary(include = c(age, response), missing = "no") |>
#'       modify_header(all_stat_cols() ~ "**Summary statistic**"),
#'     .combine_with = "tbl_stack",
#'     .header = "Grade {strata}, N = {n}"
#'   )
#'
#' # Example 3 ----------------------------------
#' # tbl_strata2() passes the header to the function as .y
#' trial |>
#'   tbl_strata2(
#'     strata = grade,
#'     .tbl_fun = ~ .x |>
#'       tbl_summary(
#'         include = response, missing = "no", label = list(response = .y)
#'       ) |>
#'       modify_header(stat_0 = "**Rate**"),
#'     .combine_with = "tbl_stack",
#'     .combine_args = list(group_header = NULL)
#'   )
tbl_strata <- function(data,
                       strata,
                       .tbl_fun,
                       ...,
                       .sep = ", ",
                       .combine_with = c("tbl_merge", "tbl_stack"),
                       .combine_args = NULL,
                       .header = ifelse(.combine_with == "tbl_merge", "**{strata}**", "{strata}")) {
  if (missing(data)) {
    abort("The `data` argument cannot be missing.")
  }
  check_data_frame(data)
  if (missing(strata)) {
    abort("The `strata` argument cannot be missing.")
  }
  if (missing(.tbl_fun)) {
    abort("The `.tbl_fun` argument cannot be missing.")
  }
  .combine_with <- arg_match(.combine_with, c("tbl_merge", "tbl_stack"), arg = ".combine_with")
  check_string(.header, arg = ".header")
  check_string(.sep, arg = ".sep")
  check_combine_args(.combine_args)
  tbl_strata_impl(
    data, substitute(strata), .tbl_fun, ..., .sep = .sep, .combine_with = .combine_with,
    .combine_args = .combine_args, .header = .header, env = parent.frame(), parent = "tbl_strata"
  )
}

#' @rdname tbl_strata
#' @export
tbl_strata2 <- function(data,
                        strata,
                        .tbl_fun,
                        ...,
                        .sep = ", ",
                        .combine_with = c("tbl_merge", "tbl_stack"),
                        .combine_args = NULL,
                        .header = ifelse(.combine_with == "tbl_merge", "**{strata}**", "{strata}")) {
  if (missing(data)) {
    abort("The `data` argument cannot be missing.")
  }
  check_data_frame(data)
  if (missing(strata)) {
    abort("The `strata` argument cannot be missing.")
  }
  if (missing(.tbl_fun)) {
    abort("The `.tbl_fun` argument cannot be missing.")
  }
  .combine_with <- arg_match(.combine_with, c("tbl_merge", "tbl_stack"), arg = ".combine_with")
  check_string(.header, arg = ".header")
  check_string(.sep, arg = ".sep")
  check_combine_args(.combine_args)
  tbl_strata_impl(
    data, substitute(strata), .tbl_fun, ..., .sep = .sep, .combine_with = .combine_with,
    .combine_args = .combine_args, .header = .header, env = parent.frame(), parent = "tbl_strata2"
  )
}

check_combine_args <- function(x) {
  if (!is.null(x) && (!is.list(x) || (length(x) && is.null(names(x))))) {
    abort("The `.combine_args` argument must be a named list.")
  }
  invisible(x)
}

tbl_strata_impl <- function(data, strata_expr, .tbl_fun, ..., .sep, .combine_with,
                            .combine_args, .header, env, parent) {
  strata <- eval_select(strata_expr, names(data), env = env, data = data, arg = "strata")
  if (!length(strata)) {
    abort("At least one column must be selected in the `strata` argument.")
  }
  fn <- formula_to_function(.tbl_fun, arg = ".tbl_fun")
  gr <- strata_groups(data, strata, .sep)
  headers <- vapply(seq_along(gr$key), function(i) {
    glue_lite(.header, data = list(strata = gr$strata[i], n = gr$n[i], N = gr$N, p = gr$n[i] / gr$N), env = env)
  }, character(1))

  keys <- join_key(data, strata)
  tbls <- lapply(seq_along(gr$key), function(i) {
    d <- strata_subset(data, keys == gr$key[i], strata)
    if (parent == "tbl_strata") fn(d, ...) else fn(d, headers[i], ...)
  })
  ids <- strata_tbl_ids(gr$values)

  args <- switch(.combine_with,
    tbl_merge = list(tab_spanner = headers),
    tbl_stack = list(group_header = headers)
  )
  args <- utils::modifyList(args, .combine_args %||% list())
  res <- switch(.combine_with,
    tbl_merge = do.call(tbl_merge, c(list(tbls = tbls, tbl_ids = ids), args)),
    tbl_stack = do.call(tbl_stack, c(list(tbls = tbls, tbl_ids = ids, tbl_id_lbls = gr$strata), args))
  )
  # the combine call is recorded without embedding the tables themselves
  res$call_list <- stats::setNames(
    list(as.call(c(as.name(.combine_with), list(tbls = quote(tbls), tbl_ids = ids), args))),
    .combine_with
  )

  data_order <- intersect(names(data), strata)
  df_strata <- gr$values[data_order]
  names(df_strata) <- paste0("strata_", match(data_order, strata))
  df_strata$header <- headers
  rownames(df_strata) <- NULL
  res$df_strata <- df_strata
  class(res) <- c("tbl_strata", .combine_with, "ltsummary")
  res
}

# One stratum's data, without the strata columns. Row subsetting drops
# vector attributes, so the label attributes are put back.
strata_subset <- function(data, rows, strata) {
  d <- data[rows, setdiff(names(data), strata), drop = FALSE]
  rownames(d) <- NULL
  restore_labels(d, data)
}

restore_labels <- function(d, from) {
  for (col in names(d)) {
    lbl <- attr(from[[col]], "label")
    if (!is.null(lbl)) {
      attr(d[[col]], "label") <- lbl
    }
  }
  d
}

# The observed strata combinations: values (one row per stratum, original
# types), the matching join keys, the pasted stratum strings and the counts.
# Ordered as dplyr::arrange() would: factors by level, character in the C
# locale, NA last.
strata_groups <- function(data, strata, .sep = ", ") {
  keys <- join_key(data, strata)
  first <- !duplicated(keys)
  values <- data[first, strata, drop = FALSE]
  ord <- do.call(order, c(unname(as.list(values)), list(method = "radix")))
  values <- values[ord, , drop = FALSE]
  rownames(values) <- NULL
  key <- keys[first][ord]
  counts <- table(keys)
  list(
    values = values,
    key = key,
    strata = do.call(paste, c(lapply(values, as.character), list(sep = .sep))),
    n = as.numeric(counts[key]),
    N = nrow(data)
  )
}

# "grade=I" and "trt=\"Drug A\"" joined with ",": character values are
# quoted, factor levels and numbers are not, as cli::cli_format() renders
# them in gtsummary.
strata_tbl_ids <- function(values) {
  parts <- lapply(names(values), function(col) {
    paste(col, format_strata_value(values[[col]]), sep = "=")
  })
  do.call(paste, c(parts, list(sep = ",")))
}

format_strata_value <- function(x) {
  if (is.character(x)) {
    return(encodeString(x, quote = "\""))
  }
  as.character(x)
}
