#' Add column with N
#'
#' For each variable in a `tbl_summary` or `tbl_likert` table, `add_n()` adds
#' a column with the total number of non-missing (or missing) observations.
#'
#' @param x (`tbl_summary`, `tbl_likert`)\cr A table created with
#'   [tbl_summary()] or [tbl_likert()].
#' @param statistic (`string`)\cr The statistic to report. Default is the
#'   number of non-missing observations for each variable,
#'   `statistic = "{N_nonmiss}"`. The available statistics are:
#'   * `"{N_obs}"` total number of observations,
#'   * `"{N_nonmiss}"` number of non-missing observations,
#'   * `"{N_miss}"` number of missing observations,
#'   * `"{p_nonmiss}"` percent non-missing data,
#'   * `"{p_miss}"` percent missing data.
#'
#'   Several statistics may be combined, e.g.
#'   `statistic = "{N_nonmiss} / {N_obs} ({p_nonmiss}%)"`. The short forms
#'   `{N}`, `{n}`, `{n_miss}` and `{p}` are accepted for `N_obs`, `N_nonmiss`,
#'   `N_miss` and `p_nonmiss`.
#' @param col_label (`string`)\cr The column header. Default is `"**N**"`.
#' @param footnote (`scalar logical`)\cr Whether to add a footnote naming the
#'   statistics shown. Default is `FALSE`.
#' @param last (`scalar logical`)\cr Whether to place the N column last in the
#'   table. Default is `FALSE`, which places it after the label column.
#' @param ... Not used.
#'
#' @return A table of class `c("tbl_summary", "ltsummary")` with an `n`
#'   column.
#' @family add statistics
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' trial |>
#'   tbl_summary(by = trt, include = c(age, grade, response)) |>
#'   add_n()
#'
#' # Example 2 ----------------------------------
#' # show the number missing as well, with a footnote, as the last column
#' trial |>
#'   tbl_summary(include = c(age, marker, response), missing = "no") |>
#'   add_n(
#'     statistic = "{N_nonmiss} / {N_obs} ({p_miss}% missing)",
#'     col_label = "**N (missing)**",
#'     footnote = TRUE,
#'     last = TRUE
#'   )
add_n <- function(x, statistic = "{N_nonmiss}", col_label = "**N**", footnote = FALSE,
                  last = FALSE, ...) {
  check_ltsummary(x)
  UseMethod("lts_add_n")
}

#' @exportS3Method
#' @noRd
lts_add_n.tbl_summary <- function(x, statistic = "{N_nonmiss}", col_label = "**N**", footnote = FALSE,
                                  last = FALSE, ...) {
  updated_call_list <- c(x$call_list, list(add_n = match.call()))
  check_string(statistic)
  check_string(col_label)
  check_scalar_logical(footnote)
  check_scalar_logical(last)
  if (missing(col_label)) {
    col_label <- paste0("**", translate_string("N"), "**")
  }
  aliases <- c(N = "N_obs", n_miss = "N_miss", n = "N_nonmiss", p = "p_nonmiss")
  requested <- extract_braces(statistic)[[1]]
  if (!length(requested)) {
    abort(
      "No statistics found in the `statistic` argument (\"", statistic, "\"). ",
      "Wrap the statistic name in curly braces, e.g. \"{N_nonmiss}\"."
    )
  }
  unknown <- setdiff(requested, c(missing_stat_names, names(aliases)))
  if (length(unknown)) {
    abort(
      "The following statistics are not valid for the `statistic` argument: ",
      paste0("\"", unknown, "\"", collapse = ", "), ". Select from ",
      paste0("\"", missing_stat_names, "\"", collapse = ", "), "."
    )
  }

  fmt <- c(
    rep_named(c("N_obs", "N_miss", "N_nonmiss"), list(label_style_number())),
    rep_named(c("p_miss", "p_nonmiss"), list(label_style_percent()))
  )
  data <- x$inputs$data
  rows <- list()
  values <- list()
  for (v in x$inputs$include) {
    n_obs <- nrow(data)
    n_miss <- sum(is.na(data[[v]]))
    stats <- list(N_obs = n_obs, N_miss = n_miss, N_nonmiss = n_obs - n_miss,
                  p_miss = n_miss / n_obs, p_nonmiss = (n_obs - n_miss) / n_obs)
    fmts <- lapply(names(stats), function(nm) fmt[[nm]](stats[[nm]]))
    names(fmts) <- names(stats)
    for (nm in names(stats)) {
      rows[[length(rows) + 1L]] <- list(
        variable = v, variable_level = NA_character_, group_level = NA_character_, column = "n",
        context = "missing", stat_name = nm, stat = stats[[nm]], stat_fmt = fmts[[nm]],
        warning = NA_character_, error = NA_character_
      )
    }
    for (alias in names(aliases)) fmts[[alias]] <- fmts[[aliases[[alias]]]]
    values[[v]] <- sub_braces(statistic, fmts)
  }
  x$stats$add_n <- bind_stat_rows(rows)

  x <- modify_table_body(x, function(body) {
    body$n <- ifelse(body$row_type == "label", unlist(values[body$variable]), NA_character_)
    if (last) body else relocate_column(body, "n", after = "label")
  })
  x <- fill_header_stats(x)
  x <- modify_header(x, n = col_label)
  if (footnote) {
    labels <- default_stat_labels()
    for (alias in names(aliases)) labels[[alias]] <- labels[[aliases[[alias]]]]
    x <- .modify_table_styling(x, "n", footnote = sub_braces(statistic, labels))
  }
  x$call_list <- updated_call_list
  x
}
