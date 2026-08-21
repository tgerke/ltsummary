#' Modify column headers and spanning headers
#'
#' `modify_header()` sets the text shown above one or more columns and makes
#' the columns visible. `modify_spanning_header()` adds a header that spans
#' several columns, and `remove_spanning_header()` removes one.
#' `show_header_names()` prints the column names of the table together with
#' the values that can be inserted into headers.
#'
#' @section Dynamic values:
#' Header text can reference statistics of each column in curly braces:
#' `{N}` (total number of observations), `{n}` (number in the column's `by`
#' level), `{p}` (proportion in the level) and `{level}` (the level label).
#' Functions from this package can be used too, e.g.
#' `"**{level}**, N = {style_number(n)} ({style_percent(p)}%)"`. Run
#' `show_header_names()` to see which values a table provides.
#'
#' @inheritParams modify_table_body
#' @param ... ([formula-list][syntax])\cr Header text by column, e.g.
#'   `label = "**Variable**"` or `all_stat_cols() ~ "**{level}**"`.
#' @param text_interpret (`string`)\cr How the text is interpreted: `"md"`
#'   (markdown subset: `**bold**`, `_italic_`, line breaks), `"html"` or
#'   `"none"`.
#' @param level (`integer`)\cr Level of the spanning header; `1` is closest
#'   to the column headers.
#' @param columns ([selector][selectors])\cr Columns to remove the spanning
#'   header from.
#' @param show_hidden (`scalar logical`)\cr Whether to list hidden columns as
#'   well.
#'
#' @return An ltsummary object. `show_header_names()` returns `x` invisibly.
#' @family modify and format
#' @name modify_header
#' @examples
#' tbl <- tbl_summary(trial, by = trt, include = c(age, grade))
#'
#' tbl |>
#'   modify_header(label = "**Variable**", all_stat_cols() ~ "**{level}** (n = {n})") |>
#'   modify_spanning_header(all_stat_cols() ~ "**Chemotherapy Treatment**")
#'
#' show_header_names(tbl)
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

# Substitute {N}, {n}, {p}, {level} and package functions into header text.
evaluate_header_glue <- function(x, dots) {
  header <- x$table_styling$header
  for (column in names(dots)) {
    value <- dots[[column]]
    if (is.na(value)) next
    i <- match(column, header$column)
    data <- list(
      N = header$modify_stat_N[i], n = header$modify_stat_n[i],
      p = header$modify_stat_p[i], level = header$modify_stat_level[i]
    )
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
  df <- data.frame(
    `Column Name` = ifelse(header$hide, paste0(header$column, "\u2020"), header$column),
    Header = paste0("\"", gsub("\n", "\\n", header$label, fixed = TRUE), "\""),
    `level*` = fmt_stat(header$modify_stat_level, as.character),
    `N*` = fmt_stat(header$modify_stat_N, style_number),
    `n*` = fmt_stat(header$modify_stat_n, style_number),
    `p*` = fmt_stat(header$modify_stat_p, label_style_sigfig(digits = 3)),
    check.names = FALSE, stringsAsFactors = FALSE
  )
  print(df, row.names = FALSE, right = FALSE)
  cat("\n* These values may be placed into headers with `modify_header()`, e.g. \"**{level}**, N = {n}\".\n")
  if (show_hidden) {
    cat("\u2020 Hidden columns\n")
  }
  invisible(x)
}
