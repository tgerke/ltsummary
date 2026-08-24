#' Add statistic labels
#'
#' Adds or modifies labels describing the summary statistics presented for
#' each variable in a [tbl_summary()] table, for example `"Age, Median (Q1, Q3)"`.
#' Because the table then carries this information, the footnote describing
#' the statistics is removed.
#'
#' @param x (`tbl_summary`)\cr A table created with [tbl_summary()].
#' @param location (`string`)\cr Where the statistic label goes: `"row"` (the
#'   default) appends it to the variable label row, and `"column"` adds a
#'   column with the statistic labels.
#' @param label ([formula-list][syntax])\cr Updates to the statistic labels,
#'   e.g. `label = all_categorical() ~ "No. (%)"`. When not specified, the
#'   default labels are used. For `"continuous2"` variables, pass one label per
#'   statistic line.
#' @param ... Not used.
#'
#' @section Tips:
#' `add_stat_label(location = "row")` works by adding a column named
#' `"stat_label"` to `x$table_body` and merging it into the `"label"` column
#' when the table is printed, so the `label` column itself is unchanged. Code
#' that matches on `x$table_body$label` keeps working.
#'
#' The new column needs a default label for categorical variables, which is
#' `"n (%)"`. It can be replaced with any text, or blanked with
#' `NA_character_`; blanking is useful with `location = "row"` to keep the
#' output for categorical variables identical to the table without
#' `add_stat_label()`.
#'
#' @return A table of class `c("tbl_summary", "ltsummary")`.
#' @family add statistics
#' @export
#' @examples
#' tbl <- trial |>
#'   tbl_summary(by = trt, include = c(age, grade, response))
#'
#' # Example 1 ----------------------------------
#' # add the statistic to the variable label row
#' tbl |>
#'   add_stat_label(
#'     # update default statistic label for continuous variables
#'     label = all_continuous() ~ "med. (iqr)"
#'   )
#'
#' # Example 2 ----------------------------------
#' # add a new column with the statistic labels
#' tbl |>
#'   add_stat_label(location = "column")
#'
#' # Example 3 ----------------------------------
#' # one label per line of a continuous2 variable
#' trial |>
#'   tbl_summary(
#'     by = trt,
#'     include = c(age, grade),
#'     type = all_continuous() ~ "continuous2",
#'     statistic = all_continuous() ~ c("{median} ({p25}, {p75})", "{min} - {max}")
#'   ) |>
#'   add_stat_label(label = age ~ c("IQR", "Range"))
add_stat_label <- function(x, location = c("row", "column"), label = NULL, ...) {
  check_ltsummary(x)
  UseMethod("lts_add_stat_label")
}

#' @exportS3Method
#' @noRd
lts_add_stat_label.tbl_summary <- function(x, location = c("row", "column"), label = NULL, ...) {
  if ("add_stat_label" %in% names(x$call_list)) {
    inform("`add_stat_label()` has previously been applied. Returning table unaltered.")
    return(x)
  }
  updated_call_list <- c(x$call_list, list(add_stat_label = match.call()))
  if (missing(location)) location <- theme_element("add_stat_label-arg:location", location)
  location <- arg_match(location, c("row", "column"))
  include <- x$inputs$include
  type <- x$inputs$type
  statistic <- x$inputs$statistic

  label <- resolve_formula_list(label, include, env = parent.frame(), arg = "label", meta = table_meta(x))
  for (v in names(label)) {
    if (type[[v]] == "continuous2") {
      if (!is.character(label[[v]]) || length(label[[v]]) != length(statistic[[v]])) {
        abort(
          "The element of the `label` argument for variable \"", v, "\" must be a character ",
          "vector of length ", length(statistic[[v]]), ", one label per statistic line."
        )
      }
    } else if (!is.character(label[[v]]) || length(label[[v]]) != 1L) {
      # NA_character_ blanks the label, as in gtsummary
      abort("The element of the `label` argument for variable \"", v, "\" must be a string.")
    }
  }
  updated <- names(label)
  label <- fill_formula_defaults(label, include, function(v) {
    vapply(statistic[[v]], function(tmpl) {
      sub_braces(gsub("\\{(p|p_miss|p_nonmiss)\\}%", "{\\1}", tmpl), template_stat_labels(tmpl))
    }, character(1), USE.NAMES = FALSE)
  })

  body <- x$table_body
  body$stat_label <- NA_character_
  for (v in setdiff(include, names(type)[unlist(type) == "continuous2"])) {
    row_type <- if (location == "column" && type[[v]] == "categorical") "level" else "label"
    body$stat_label[body$variable == v & body$row_type == row_type] <- label[[v]]
    if (location == "column") {
      missing_label <- sub_braces(x$inputs$missing_stat, list(
        N_obs = "N", N_miss = "n", N_nonmiss = "N - n", p_miss = "p", p_nonmiss = "1 - p"
      ))
      body$stat_label[body$variable == v & body$row_type == "missing"] <- missing_label
    }
  }
  for (v in intersect(updated, names(type)[unlist(type) == "continuous2"])) {
    body$label[body$variable == v & body$row_type == "level"] <- label[[v]]
  }
  body <- relocate_column(body, "stat_label", after = "label")

  x <- modify_table_body(x, function(b) body)
  x <- .modify_table_styling(
    x, "stat_label", hide = location == "row",
    label = paste0("**", translate_string("Statistic"), "**")
  )
  stat_cols <- grep("^stat_\\d+$", names(body), value = TRUE)
  x <- .modify_table_styling(x, stat_cols, footnote = NA_character_)
  if (location == "row") {
    x <- .modify_table_styling(
      x, "label", rows = rows_predicate(quote(!is.na(stat_label))),
      cols_merge_pattern = "{label}, {stat_label}"
    )
  }
  x <- fill_header_stats(x)
  x$call_list <- updated_call_list
  x
}
