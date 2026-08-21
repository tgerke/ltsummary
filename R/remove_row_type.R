#' Remove rows
#'
#' Removes header, reference, missing-value or level rows for the selected
#' variables.
#'
#' @inheritParams modify_table_body
#' @param variables ([selector][selectors])\cr Variables to remove rows from.
#' @param type (`string`)\cr Type of row to remove: `"header"` (the label row
#'   of categorical and `continuous2` variables), `"reference"` (reference
#'   rows of regression tables), `"missing"`, `"level"` or `"all"`.
#' @param level_value (`string`)\cr With `type = "level"`, only levels with
#'   this label are removed.
#'
#' @return An ltsummary object.
#' @family modify and format
#' @export
#' @examples
#' tbl_summary(trial, include = c(age, grade)) |>
#'   remove_row_type(age, type = "missing")
#'
#' tbl_summary(trial, include = response, type = response ~ "categorical") |>
#'   remove_row_type(response, type = "level", level_value = "0")
remove_row_type <- function(x, variables = everything(),
                            type = c("header", "reference", "missing", "level", "all"),
                            level_value = NULL) {
  check_ltsummary(x)
  type <- arg_match(type, c("header", "reference", "missing", "level", "all"))
  check_string(level_value, allow_null = TRUE)
  if (!is.null(level_value) && type != "level") {
    inform("The `level_value` argument is ignored when `type != \"level\"`.")
  }
  variables <- eval_select(substitute(variables), unique(x$table_body$variable), env = parent.frame(),
                           meta = table_meta(x), arg = "variables")
  body <- x$table_body
  needed <- switch(type,
    reference = "reference_row",
    header = if ("header_row" %in% names(body)) "header_row" else c("var_type", "row_type"),
    missing = "row_type",
    level = c("row_type", if (!is.null(level_value)) "label"),
    all = "variable"
  )
  missing_cols <- setdiff(needed, names(body))
  if (length(missing_cols)) {
    abort(
      "Column", if (length(missing_cols) > 1L) "s" else "", " ",
      paste0("\"", missing_cols, "\"", collapse = ", "),
      " not present in `x$table_body`, so rows of type \"", type, "\" cannot be removed."
    )
  }
  matches <- switch(type,
    reference = body$reference_row %in% TRUE,
    header = if ("header_row" %in% names(body)) {
      body$header_row %in% TRUE
    } else {
      body$var_type %in% c("categorical", "continuous2") & body$row_type == "label"
    },
    missing = body$row_type == "missing",
    level = body$row_type == "level" & (is.null(level_value) | body$label %in% level_value),
    all = !is.na(body$variable)
  )
  drop <- body$variable %in% variables & matches
  x <- modify_table_body(x, function(b) b[!drop, , drop = FALSE])
  add_call(x, "remove_row_type", match.call())
}
