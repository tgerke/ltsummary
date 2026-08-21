#' Add statistic labels
#'
#' Describes the statistics shown for each variable, either appended to the
#' variable label (`"Age, Median (Q1, Q3)"`) or in a separate column. The
#' footnote describing the statistics is removed, since the table now carries
#' that information.
#'
#' @param x (`tbl_summary`)\cr A table created with [tbl_summary()].
#' @param location (`string`)\cr `"row"` (the default) appends the label to
#'   the variable label; `"column"` adds a `stat_label` column.
#' @param label ([formula-list][syntax])\cr Custom labels, e.g.
#'   `list(age ~ "Median (IQR)")`. For `"continuous2"` variables supply one
#'   label per statistic line.
#' @param ... Not used.
#'
#' @return An ltsummary object.
#' @family add statistics
#' @export
#' @examples
#' tbl_summary(trial, by = trt, include = c(age, grade)) |>
#'   add_stat_label()
#'
#' tbl_summary(trial, include = c(age, grade)) |>
#'   add_stat_label(location = "column", label = list(age ~ "Median (IQR)"))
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
    } else if (!is.character(label[[v]]) || length(label[[v]]) != 1L || is.na(label[[v]])) {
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
