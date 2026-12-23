#' Add a custom statistic column
#'
#' Adds one or more columns of statistics computed by functions you supply,
#' one call per variable, to a table created with [tbl_summary()]. Each
#' function returns a single value, or a vector or data frame with one
#' element or row per row the statistic belongs on (see `location`). A
#' single value goes into a column named `add_stat_1`, `add_stat_2`, and so
#' on; the columns of a data frame keep their names, and a numeric column
#' named `p.value` or `q.value` is formatted as a p-value.
#'
#' @param x (`tbl_summary`)\cr A table created with [tbl_summary()].
#' @param fns ([formula-list][syntax])\cr The function to run for each
#'   variable, e.g. `list(all_continuous() ~ my_stat)`. Each function is
#'   called as `fn(data = , variable = , by = , tbl = )`: the data frame of
#'   the table, the variable name, the `by` variable name (or `NULL`) and the
#'   table itself. A function that accepts `...` receives all of them;
#'   otherwise only the arguments it declares are passed.
#' @param location ([formula-list][syntax])\cr The rows the statistic is
#'   placed on, per variable: `"label"` (the default), `"level"` or
#'   `"missing"`. With `"level"`, the function returns one value per level.
#'
#' @return A table of class `c("tbl_summary", "ltsummary")` with the new
#'   columns shown; numeric columns are formatted with
#'   `label_style_sigfig(digits = 3)`.
#' @family add statistics
#' @seealso [modify_header()] to name the new column, [modify_fmt_fun()] to
#'   change its formatting.
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # a p-value from a Kruskal-Wallis test, one row per variable
#' my_kruskal <- function(data, variable, by, ...) {
#'   kruskal.test(data[[variable]] ~ as.factor(data[[by]]))$p.value
#' }
#' trial |>
#'   tbl_summary(by = trt, include = c(age, marker), missing = "no") |>
#'   add_stat(fns = everything() ~ my_kruskal) |>
#'   modify_header(add_stat_1 = "**p-value**")
#'
#' # Example 2 ----------------------------------
#' # a data frame of statistics, placed on the level rows
#' level_counts <- function(data, variable, by, ...) {
#'   counts <- table(data[[variable]])
#'   data.frame(
#'     n_level = as.vector(counts),
#'     p_level = as.vector(prop.table(counts))
#'   )
#' }
#' trial |>
#'   tbl_summary(by = trt, include = grade, missing = "no") |>
#'   add_stat(fns = grade ~ level_counts, location = grade ~ "level") |>
#'   modify_header(n_level = "**N**", p_level = "**Percent**") |>
#'   modify_fmt_fun(
#'     n_level = label_style_number(),
#'     p_level = label_style_percent(suffix = "%")
#'   )
add_stat <- function(x, fns, location = everything() ~ "label") {
  check_ltsummary(x)
  if (!inherits(x, "tbl_summary")) {
    abort("The `x` argument must be a table created with `tbl_summary()`, not ", class_label(x), ".")
  }
  if (missing(fns)) {
    abort("The `fns` argument cannot be missing.")
  }
  updated_call_list <- c(x$call_list, list(add_stat = match.call()))
  env <- parent.frame()
  variables <- x$inputs$include
  meta <- table_meta(x)
  fns <- resolve_formula_list(fns, variables, env = env, arg = "fns", meta = meta, data = x$inputs$data)
  check_formula_list_values(fns, "fns", is.function, "a function")
  location <- resolve_formula_list(location, variables, env = env, arg = "location", meta = meta, data = x$inputs$data)
  check_formula_list_values(
    location, "location",
    function(v) is.character(v) && length(v) == 1L && v %in% c("label", "level", "missing"),
    "one of \"label\", \"level\" or \"missing\""
  )
  location <- fill_formula_defaults(location, names(fns), "label")

  existing <- grep("^add_stat_\\d*[1-9]\\d*$", names(x$table_body), value = TRUE)
  new_name <- paste0("add_stat_", length(existing) + 1L)
  results <- lapply(names(fns), function(variable) {
    res <- eval_stat_fn(fns[[variable]], x, variable)
    df <- if (is.data.frame(res)) res else stats::setNames(data.frame(res), new_name)
    n_rows <- sum(x$table_body$variable == variable & x$table_body$row_type == location[[variable]])
    if (nrow(df) != n_rows) {
      abort(
        "Dimension of \"", variable, "\" and the added statistic do not match. Expecting a statistic ",
        "or data frame of length/number of rows ", n_rows, "."
      )
    }
    df$variable <- variable
    df$row_type <- location[[variable]]
    df
  })
  add_stat_columns(x, results, updated_call_list)
}

# Evaluate one statistic function, reporting (not raising) its conditions.
eval_stat_fn <- function(fn, x, variable) {
  args <- list(data = x$inputs$data, variable = variable, by = x$inputs$by, tbl = x)
  formals_fn <- names(formals(fn))
  if (!"..." %in% formals_fn) {
    args <- args[names(args) %in% formals_fn]
  }
  res <- capture_stat(do.call(fn, args))
  if (!is.na(res$warning)) {
    inform("There was a warning for variable \"", variable, "\": ", res$warning)
  }
  if (!is.na(res$error)) {
    inform("There was an error for variable \"", variable, "\": ", res$error)
    return(NA_real_)
  }
  res$value
}

# Merge per-variable data frames (with `variable` and `row_type` columns,
# one row per table row of that type) into table_body, and show the new
# columns. Shared by add_stat() and add_ci().
add_stat_columns <- function(x, results, updated_call_list) {
  new_columns <- unique(unlist(lapply(results, function(df) setdiff(names(df), c("variable", "row_type")))))
  clash <- intersect(new_columns, names(x$table_body))
  if (length(clash)) {
    abort(
      "Cannot add new column", if (length(clash) > 1L) "s" else "", " that already exist",
      if (length(clash) > 1L) "" else "s", " in the table: ", paste0("\"", clash, "\"", collapse = ", "), "."
    )
  }
  x <- modify_table_body(x, function(body) {
    for (col in new_columns) body[[col]] <- NA
    for (df in results) {
      rows <- which(body$variable == df$variable[1] & body$row_type == df$row_type[1])
      for (col in setdiff(names(df), c("variable", "row_type"))) {
        value <- df[[col]]
        if (is.factor(value)) value <- as.character(value)
        body[[col]][rows] <- value
      }
    }
    body
  })
  x <- .modify_table_styling(x, new_columns, hide = FALSE)
  numeric_columns <- new_columns[vapply(x$table_body[new_columns], is.numeric, logical(1))]
  if (length(numeric_columns)) {
    x <- .modify_table_styling(x, numeric_columns, fmt_fun = label_style_sigfig(digits = 3))
  }
  p_columns <- intersect(c("p.value", "q.value"), numeric_columns)
  if (length(p_columns)) {
    x <- .modify_table_styling(
      x, p_columns, fmt_fun = theme_element("pkgwide-fn:pvalue_fun", label_style_pvalue())
    )
  }
  x <- fill_header_stats(x)
  x$call_list <- updated_call_list
  x
}
