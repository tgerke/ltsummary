#' Split table by rows or columns
#'
#' @description
#' `tbl_split_by_rows()` and `tbl_split_by_columns()` split one table into a
#' list of tables, by rows of `x$table_body` or by groups of its columns. The
#' result prints one table after another, and both functions also accept the
#' list another split produced, so row and column splits combine into a
#' single flat list.
#'
#' Run [show_header_names()] to list the column names to split by.
#'
#' @param x (`ltsummary` or `list`)\cr An ltsummary object, or the list of
#'   tables another split returned. Every table of a list is split the same
#'   way, so `row_numbers` count within each table, and `footnotes` and
#'   `caption` have no effect.
#' @param variables ([selector][select_helpers])\cr The table is separated
#'   after each of the selected variables. `x$table_body` must contain a
#'   `variable` column to use this argument.
#' @param row_numbers (`integer`)\cr Row numbers after which the table is
#'   split. The last row never starts a new table, as its split happens after
#'   it. Use one of `variables`, `row_numbers` and `variable_level`.
#' @param variable_level ([selector][select_helpers])\cr A single column of
#'   `x$table_body`; the table is split at each of its unique values, and
#'   each returned table carries its value as the `variable_level` attribute,
#'   which a later split keeps.
#' @param footnotes,caption (`string`)\cr `"all"` (the default), `"first"` or
#'   `"last"`: which tables keep the abbreviations and source notes
#'   (`footnotes`) and the caption. Numbered reference footnotes are always
#'   present wherever they appear.
#' @param keys ([selector][select_helpers])\cr Columns repeated in every
#'   table. Defaults to the first column that is shown, usually the label
#'   column.
#' @param groups (list of `character` vectors)\cr Column names of
#'   `x$table_body`; each group becomes one table. Shown columns listed in
#'   neither `keys` nor `groups` are added as one more group, with a message.
#' @param ... Passed to each table's print method, e.g.
#'   `print_engine = "data.frame"`.
#'
#' @return A list of ltsummary tables with class `"ltsummary_split"` (also
#'   `"tbl_split"`). Chained splits return a single flat list.
#' @family stack and merge
#' @export
#' @examples
#' tbl <- trial |>
#'   tbl_summary(by = trt, include = c(age, grade), missing = "no")
#'
#' # Example 1 ----------------------------------
#' # one table per variable
#' tbl_split_by_rows(tbl, variables = age)
#'
#' # Example 2 ----------------------------------
#' # split the statistic columns apart, repeating the label column
#' tbl_split_by_columns(tbl, groups = list("stat_1", "stat_2"))
#'
#' # Example 3 ----------------------------------
#' # break a long table after a given row
#' tbl_split_by_rows(tbl, row_numbers = 3)
#'
#' # Example 4 ----------------------------------
#' # split by columns, then split each of those tables at the values of a
#' # column of `table_body`: one flat list of four tables
#' tbl |>
#'   tbl_split_by_columns(groups = list("stat_1", "stat_2")) |>
#'   tbl_split_by_rows(variable_level = variable)
tbl_split_by_rows <- function(x, variables = NULL, row_numbers = NULL, variable_level = NULL,
                              footnotes = c("all", "first", "last"),
                              caption = c("all", "first", "last")) {
  variables_expr <- substitute(variables)
  variable_level_expr <- substitute(variable_level)
  env <- parent.frame()
  if (inherits(x, "list")) {
    # gtsummary does not pass `footnotes` and `caption` on to the pieces either
    pieces <- lapply(x, function(tbl) {
      split_by_rows_impl(tbl, variables_expr, row_numbers, variable_level_expr, "all", "all", env)
    })
    return(new_ltsummary_split(unlist(pieces, recursive = FALSE)))
  }
  footnotes <- arg_match(footnotes, c("all", "first", "last"))
  caption <- arg_match(caption, c("all", "first", "last"))
  split_by_rows_impl(x, variables_expr, row_numbers, variable_level_expr, footnotes, caption, env)
}

#' @rdname tbl_split_by_rows
#' @export
tbl_split_by_columns <- function(x, keys, groups, footnotes = c("all", "first", "last"),
                                 caption = c("all", "first", "last")) {
  keys_expr <- if (missing(keys)) NULL else substitute(keys)
  if (missing(groups)) {
    abort("The `groups` argument cannot be missing.")
  }
  env <- parent.frame()
  if (inherits(x, "list")) {
    keys <- resolve_split_keys(x[[1]], keys_expr, env)
    pieces <- lapply(x, function(tbl) {
      split_by_columns_impl(tbl, keys, groups, "all", "all")
    })
    return(new_ltsummary_split(unlist(pieces, recursive = FALSE)))
  }
  footnotes <- arg_match(footnotes, c("all", "first", "last"))
  caption <- arg_match(caption, c("all", "first", "last"))
  split_by_columns_impl(x, resolve_split_keys(x, keys_expr, env), groups, footnotes, caption)
}

split_by_rows_impl <- function(x, variables_expr, row_numbers, variable_level_expr,
                               footnotes, caption, env) {
  check_ltsummary(x)
  body <- x$table_body
  variables <- NULL
  if (!is.null(variables_expr)) {
    if (!"variable" %in% names(body)) {
      abort(
        "The `variables` argument cannot be specified when `x$table_body` ",
        "does not have a column named \"variable\"."
      )
    }
    variables <- eval_select(variables_expr, stats::na.omit(unique(body$variable)), env = env,
                             meta = table_meta(x), arg = "variables")
  }
  variable_level <- NULL
  if (!is.null(variable_level_expr)) {
    variable_level <- eval_select(variable_level_expr, names(body), env = env,
                                  meta = table_meta(x), arg = "variable_level")
    if (length(variable_level) > 1L) {
      abort("The `variable_level` argument may only select a single column when specified.")
    }
  }
  if ((length(variables) > 0L) + (length(row_numbers) > 0L) + (length(variable_level) > 0L) != 1L) {
    abort(
      "One and only one of the following arguments may be specified: ",
      "`variables`, `row_numbers`, and `variable_level`."
    )
  }
  if (length(row_numbers)) {
    if (!is.numeric(row_numbers) || anyNA(row_numbers) || any(row_numbers != trunc(row_numbers))) {
      abort("The `row_numbers` argument must be integers.")
    }
    if (any(row_numbers < 1L) || any(row_numbers > nrow(body))) {
      abort(
        "The `row_numbers` argument is out of bounds. Must be between 1 and ",
        nrow(body), "."
      )
    }
  }
  group <- if (length(variables)) {
    # the table splits after each selected variable; the last variable closes
    # the final table either way
    variables <- union(variables, body$variable[nrow(body)])
    ifelse(body$variable %in% variables, body$variable, NA_character_)
  } else if (length(row_numbers)) {
    row_numbers <- sort(unique(c(row_numbers, nrow(body))))
    g <- rep(NA_character_, nrow(body))
    g[row_numbers] <- as.character(row_numbers)
    g
  } else {
    as.character(body[[variable_level]])
  }
  # fill upward: each row belongs with the next marked row at or below it
  for (i in rev(seq_len(length(group) - 1L))) {
    if (is.na(group[i])) group[i] <- group[i + 1L]
  }
  pieces <- split(seq_len(nrow(body)), factor(group, levels = unique(group), exclude = NULL))
  tbl_list <- lapply(pieces, function(idx) {
    tbl <- x
    piece <- body[idx, , drop = FALSE]
    rownames(piece) <- NULL
    tbl$table_body <- piece
    if (length(variable_level)) {
      attr(tbl, "variable_level") <- piece[[variable_level]][[1]]
    }
    tbl
  })
  names(tbl_list) <- NULL
  if (length(tbl_list) > 1L) {
    tbl_list <- split_footnotes_caption(tbl_list, footnotes, caption)
  }
  new_ltsummary_split(tbl_list)
}

resolve_split_keys <- function(x, keys_expr, env) {
  check_ltsummary(x, arg = "x")
  if (is.null(keys_expr)) {
    return(x$table_styling$header$column[!x$table_styling$header$hide][1])
  }
  eval_select(keys_expr, names(x$table_body), env = env, meta = table_meta(x), arg = "keys")
}

split_by_columns_impl <- function(x, keys, groups, footnotes, caption) {
  check_class(groups, "list", arg = "groups")
  if (!all(vapply(groups, is.character, logical(1)))) {
    abort("Each element of the `groups` argument's list must be a character vector.")
  }
  header <- x$table_styling$header
  unknown <- setdiff(unlist(groups), header$column)
  if (length(unknown)) {
    abort_missing_columns(unknown, header$column, "groups")
  }
  unlisted <- setdiff(header$column[!header$hide], c(keys, unlist(groups)))
  if (length(unlisted)) {
    inform(
      "The following columns were not listed in either `keys` or `groups` argument: ",
      paste0("\"", unlisted, "\"", collapse = ", "),
      ". These columns have been added to the end of `groups`. ",
      "Run `show_header_names()` for a list of all column names."
    )
    groups <- c(groups, list(unlisted))
  }
  tbl_list <- lapply(groups, function(group) {
    piece <- x
    piece$table_styling$header$hide[!header$column %in% union(keys, group)] <- TRUE
    piece
  })
  if (length(tbl_list) > 1L) {
    tbl_list <- split_footnotes_caption(tbl_list, footnotes, caption)
  }
  new_ltsummary_split(tbl_list)
}

new_ltsummary_split <- function(tbl_list) {
  structure(tbl_list, class = c("ltsummary_split", "tbl_split", "list"))
}

split_footnotes_caption <- function(tbl_list, footnotes, caption) {
  n <- length(tbl_list)
  strip_footnotes <- switch(footnotes, first = seq(2L, n), last = seq(1L, n - 1L))
  for (i in strip_footnotes) {
    tbl_list[[i]] <- remove_abbreviation(remove_source_note(tbl_list[[i]]))
  }
  strip_caption <- switch(caption, first = seq(2L, n), last = seq(1L, n - 1L))
  for (i in strip_caption) {
    # keep the element and drop the value: `$caption <- NULL` would delete it
    tbl_list[[i]]$table_styling["caption"] <- list(NULL)
  }
  tbl_list
}

#' @rdname tbl_split_by_rows
#' @export
print.ltsummary_split <- function(x, ...) {
  n <- length(x)
  message("\n\u2500\u2500 Printing ", n, " Table", if (n != 1L) "s", " \u2500\u2500")
  for (i in seq_along(x)) {
    header <- paste0("\u2500\u2500 Table ", i, " of ", n)
    level <- attr(x[[i]], "variable_level")
    if (!is.null(level)) {
      header <- paste0(header, ": ", level)
    }
    message("\n", header, " ")
    print(x[[i]], ...)
  }
  invisible(x)
}

#' @rdname tbl_split_by_rows
#' @exportS3Method knitr::knit_print
knit_print.ltsummary_split <- function(x, ...) {
  html <- vapply(x, function(tbl) as.character(knitr::knit_print(as_lt(tbl), ...)), character(1))
  knitr::asis_output(paste(html, collapse = "\n"))
}

#' @rdname tbl_split_by_rows
#' @exportS3Method xfun::record_print
record_print.ltsummary_split <- function(x, ...) {
  do.call(c, lapply(x, function(tbl) xfun::record_print(as_lt(tbl), ...)))
}

#' @rdname tbl_split_by_rows
#' @inheritParams print.ltsummary
#' @exportS3Method pkgdown::pkgdown_print
pkgdown_print.ltsummary_split <- function(x, visible = TRUE) {
  if (!visible) {
    return(invisible())
  }
  html <- vapply(unclass(x), function(tbl) as.character(pkgdown_print.ltsummary(tbl)), character(1))
  structure(paste(html, collapse = "\n"), html = TRUE, class = c("html", "character"))
}
