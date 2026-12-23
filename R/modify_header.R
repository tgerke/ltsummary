#' Modify column headers and spanning headers
#'
#' @description
#' These functions change the headers of a table.
#' - `modify_header()` updates column headers and makes the columns visible
#' - `modify_spanning_header()` adds or updates a header spanning several
#'   columns
#' - `remove_spanning_header()` removes a spanning header
#' - `show_header_names()` prints the column names of the table and the
#'   values that can be inserted into their headers
#'
#' The functions refer to columns by the names of `x$table_body`. Run
#' `show_header_names()` to print them.
#'
#' @param x (`ltsummary`)\cr An ltsummary object.
#' @param ... ([formula-list][syntax])\cr The new headers.
#'   `modify_*(colname = "new header")` updates a single column, and a formula
#'   selects columns, e.g. `modify_*(all_stat_cols() ~ "**{level}**")`. A
#'   named list is also accepted: `modify_header(x, list(label = "Variable"))`.
#' @param text_interpret (`string`)\cr How the text is interpreted: `"md"`
#'   (the default; the markdown subset `**bold**`, `_italic_` and line
#'   breaks), `"html"` (raw HTML) or `"none"` (shown verbatim).
#' @param level (`integer`)\cr The level of the spanning header; `1` (the
#'   default) is closest to the column headers. The current lt release
#'   renders a single row of spanning headers, so only level 1 is shown;
#'   higher levels are stored for future use.
#' @param columns ([selector][select_helpers])\cr Columns from which to remove
#'   spanning headers.
#' @param show_hidden (`scalar logical`)\cr Whether to print the hidden
#'   columns as well. Default is `FALSE`.
#'
#' @section Dynamic values:
#' Header and spanning-header text can include the number of observations as
#' `{N}`. The statistic columns of a summary table also provide `{level}`,
#' `{n}` and `{p}`: the column's label, the number of observations behind it
#' and their proportion. With a `by` variable those describe each level of
#' it, and without one they describe the overall column. A regression table
#' adds `{N_event}`, and a survival table `{time}` or `{prob}`.
#'
#' Which values a column carries depends on how the table was built, and
#' `show_header_names()` prints those available for each one.
#'
#' The syntax follows glue, so expressions can be used as well, e.g.
#' `all_stat_cols() ~ "**{level}**, N = {n} ({style_percent(p)}%)"`. The
#' functions of this package, such as `style_number()` and `style_percent()`,
#' are available inside the braces.
#'
#' @return An ltsummary object. `show_header_names()` returns `x` invisibly
#'   after printing.
#' @family modify and format
#' @name modify_header
#' @examples
#' # create summary table
#' tbl <- trial |>
#'   tbl_summary(by = trt, missing = "no", include = c(age, grade, trt)) |>
#'   add_p()
#'
#' # print the column names that can be modified
#' show_header_names(tbl)
#'
#' # Example 1 ----------------------------------
#' # updating column headers
#' tbl |>
#'   modify_header(label = "**Variable**", p.value = "**P**")
#'
#' # Example 2 ----------------------------------
#' # updating headers with the group counts, and adding a spanning header
#' tbl |>
#'   modify_header(
#'     all_stat_cols() ~ "**{level}**, N = {n} ({style_percent(p)}%)"
#'   ) |>
#'   modify_spanning_header(all_stat_cols() ~ "**Treatment Received**")
#'
#' # Example 3 ----------------------------------
#' # a spanning header over the arms only, and the total N in the caption
#' tbl |>
#'   add_overall() |>
#'   modify_spanning_header(c(stat_1, stat_2) ~ "**Randomized arm**") |>
#'   modify_caption("**Table 1. Patient characteristics (N = {N})**")
NULL

#' @rdname modify_header
#' @export
modify_header <- function(x, ..., text_interpret = c("md", "html", "none")) {
  check_ltsummary(x)
  text_interpret <- arg_match(text_interpret, c("md", "html", "none"))
  x <- update_table_styling(x)
  dots <- resolve_header_dots(x, list(...), parent.frame(), allow_na = FALSE)
  dots <- evaluate_header_glue(x, dots)
  x <- .modify_table_styling(
    x, columns = names(dots), label = unlist(dots), hide = FALSE, text_interpret = text_interpret
  )
  add_call(x, "modify_header", match.call())
}

#' @rdname modify_header
#' @export
modify_spanning_header <- function(x, ..., text_interpret = c("md", "html", "none"), level = 1L) {
  check_ltsummary(x)
  text_interpret <- arg_match(text_interpret, c("md", "html", "none"))
  check_scalar_integerish(level, min = 1)
  if (level > 1) {
    inform(
      "lt renders a single row of spanning headers, so only level 1 is shown; ",
      "the level ", level, " header is kept in `x$table_styling$spanning_header`."
    )
  }
  x <- update_table_styling(x)
  dots <- resolve_header_dots(x, list(...), parent.frame(), allow_na = TRUE)
  dots <- evaluate_header_glue(x, dots)
  x <- .modify_table_styling(
    x, columns = names(dots), spanning_header = unlist(dots), text_interpret = text_interpret,
    level = level
  )
  add_call(x, "modify_spanning_header", match.call())
}

#' @rdname modify_header
#' @export
remove_spanning_header <- function(x, columns = everything(), level = 1L) {
  check_ltsummary(x)
  check_scalar_integerish(level, min = 1)
  x <- update_table_styling(x)
  columns <- eval_select(substitute(columns), x$table_styling$header$column, env = parent.frame(),
                         meta = table_meta(x), arg = "columns")
  x <- .modify_table_styling(x, columns = columns, spanning_header = NA_character_, level = level)
  add_call(x, "remove_spanning_header", match.call())
}

# The `...` of modify_header() and friends: a formula list keyed by column.
resolve_header_dots <- function(x, dots, env, allow_na = FALSE) {
  # a single unnamed list is unwrapped, so `modify_header(x, list(a = "A"))` works
  if (length(dots) == 1L && is.null(names(dots)) && is.list(dots[[1]]) && !inherits(dots[[1]], "formula")) {
    dots <- dots[[1]]
  }
  dots <- resolve_formula_list(dots, x$table_styling$header$column, env = env, arg = "...",
                               meta = table_meta(x))
  check_formula_list_values(
    dots, "...",
    function(v) length(v) == 1L && (is.character(v) || (allow_na && is.na(v))) && (allow_na || !is.na(v)),
    "a string"
  )
  lapply(dots, as.character)
}

# Substitute {N}, {n}, {p}, {level}, {N_event} (and {time} or {prob} in a
# survival table) and package functions into header text: every
# `modify_stat_*` column of the header is available under its suffix.
evaluate_header_glue <- function(x, dots) {
  header <- x$table_styling$header
  stat_cols <- grep("^modify_stat_", names(header), value = TRUE)
  for (column in names(dots)) {
    value <- dots[[column]]
    if (is.na(value)) next
    i <- match(column, header$column)
    data <- lapply(stat_cols, function(col) header[[col]][i])
    names(data) <- sub("^modify_stat_", "", stat_cols)
    dots[[column]] <- tryCatch(
      glue_lite(value, data = data, env = asNamespace("ltsummary")),
      error = function(e) {
        abort(
          "There was an error processing the header text for column \"", column, "\": ",
          conditionMessage(e), ". Run `show_header_names()` to see the values available ",
          "for each column."
        )
      }
    )
  }
  dots
}

#' @rdname modify_header
#' @export
show_header_names <- function(x, show_hidden = FALSE) {
  check_ltsummary(x)
  check_scalar_logical(show_hidden)
  header <- update_table_styling(x)$table_styling$header
  if (!show_hidden) {
    header <- header[!header$hide, , drop = FALSE]
  }
  fmt_stat <- function(v, fun) ifelse(is.na(v), "", fun(v))
  # print() writes a line break as \n, the way it is typed in modify_header()
  df <- data.frame(
    `Column Name` = ifelse(header$hide, paste0(header$column, "\u2020"), header$column),
    Header = paste0("\"", header$label, "\""),
    check.names = FALSE, stringsAsFactors = FALSE
  )
  stats <- character()
  for (col in grep("^modify_stat_", names(header), value = TRUE)) {
    suffix <- sub("^modify_stat_", "", col)
    fun <- switch(suffix,
      N = , n = , N_event = style_number,
      p = label_style_sigfig(digits = 3),
      as.character
    )
    df[[paste0(suffix, "*")]] <- fmt_stat(header[[col]], fun)
    stats <- c(stats, paste0(suffix, "*"))
  }
  # columns with no values at all are left out, e.g. N_event* for a summary table
  df <- df[, !(names(df) %in% stats & vapply(df, function(v) all(v == ""), logical(1))), drop = FALSE]
  print(df, row.names = FALSE, right = FALSE)
  cat("\n* These values may be placed into headers with `modify_header()`, e.g. \"**{level}**, N = {n}\".\n")
  if (show_hidden) {
    cat("\u2020 Hidden columns\n")
  }
  invisible(x)
}
