#' Variable group header
#'
#' Some variables are inherently grouped and should be reported together.
#' `add_variable_group_header()` adds a header above a group of variables and
#' indents the group.
#'
#' The function inserts a row with `row_type = "variable_group"` into
#' `x$table_body` and indents every row of the selected variables. It does not
#' combine with every other function; [bold_labels()], for example, bolds the
#' variable labels inside the group but not the inserted header.
#'
#' @param x (`ltsummary`)\cr An ltsummary object whose first shown column is
#'   the `label` column.
#' @param header (`string`)\cr The header to place above the variable group.
#' @param variables ([selector][select_helpers])\cr Variables to group. The
#'   selected variables should appear consecutively in the table; the header
#'   is inserted above the first of them.
#' @param indent (`integer`)\cr Number of spaces every row of the group is
#'   indented by. Default is `4L`.
#'
#' @return An ltsummary object.
#' @family modify and format
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' set.seed(11234)
#' data.frame(
#'   exclusion_age = sample(c(TRUE, FALSE), 20, replace = TRUE),
#'   exclusion_mets = sample(c(TRUE, FALSE), 20, replace = TRUE),
#'   exclusion_physician = sample(c(TRUE, FALSE), 20, replace = TRUE)
#' ) |>
#'   tbl_summary(
#'     label = list(exclusion_age = "Age",
#'                  exclusion_mets = "Metastatic Disease",
#'                  exclusion_physician = "Physician")
#'   ) |>
#'   add_variable_group_header(
#'     header = "Exclusion Reason",
#'     variables = starts_with("exclusion_")
#'   ) |>
#'   modify_caption("**Study Exclusion Criteria**")
#'
#' # Example 2 ----------------------------------
#' # two grouped sections in one table
#' trial |>
#'   tbl_summary(include = c(age, marker, stage, grade), missing = "no") |>
#'   add_variable_group_header("Measures", variables = c(age, marker)) |>
#'   add_variable_group_header("Tumor Facts", variables = c(stage, grade))
add_variable_group_header <- function(x, header, variables, indent = 4L) {
  check_ltsummary(x)
  check_string(header)
  if (missing(variables)) {
    abort("The `variables` argument cannot be missing.")
  }
  check_scalar_integerish(indent, min = 0)
  h <- x$table_styling$header
  if (!all(c("variable", "row_type", "label") %in% names(x$table_body)) ||
      !identical(h$column[!h$hide][1], "label")) {
    abort(
      "The table must include columns \"variable\", \"row_type\", and \"label\" ",
      "in `x$table_body`, and the \"label\" column must be the first column shown."
    )
  }
  variables <- eval_select(substitute(variables), stats::na.omit(unique(x$table_body$variable)),
                           env = parent.frame(), meta = table_meta(x), arg = "variables")
  if (!length(variables)) {
    return(x)
  }
  idx <- which(x$table_body$variable %in% variables)[1]
  x <- modify_table_body(x, function(body) {
    new_row <- body[NA_integer_, , drop = FALSE]
    new_row$row_type <- "variable_group"
    new_row$label <- header
    body <- rbind(
      body[seq_len(idx - 1L), , drop = FALSE],
      new_row,
      body[seq(idx, nrow(body)), , drop = FALSE]
    )
    rownames(body) <- NULL
    body
  })
  x <- .modify_table_styling(x, "label",
    rows = rows_predicate(bquote(variable %in% .(variables))),
    indent = as.integer(indent)
  )
  add_call(x, "add_variable_group_header", match.call())
}
