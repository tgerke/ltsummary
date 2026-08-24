#' Stratified nested stacking
#'
#' @description
#' Stratifies `data`, builds one table per stratum with `.tbl_fun`, and
#' stacks the tables with the strata as indented row headers nested inside
#' one another. The interface is that of
#' `gtsummary::tbl_strata_nested_stack()`.
#'
#' The header of the result comes from the first table, so its `N` often
#' needs updating with [modify_header()]. The row headers live in rows whose
#' hidden `tbl_indent_id1` column is greater than zero; style them with,
#' e.g., `modify_bold(columns = label, rows = tbl_indent_id1 > 0)`. Rows
#' with a missing value in any strata column are dropped with a message.
#'
#' @param data (`data.frame`)\cr A data frame.
#' @param strata ([selector][select_helpers])\cr Columns of `data` to
#'   stratify by. Only observed combinations of their values appear. Strata
#'   columns cannot be named `"stat"`, `"stat_name"`, `"n"`, `"N"`, `"p"` or
#'   `"strata"`.
#' @param .tbl_fun (`function` or `formula`)\cr The table built within each
#'   stratum: a function of the stratum's data frame, or a one-sided formula
#'   where `.x` is the data frame.
#' @param ... Additional arguments passed to `.tbl_fun`.
#' @param row_header (`string`)\cr The row header placed above each
#'   stratum's rows. The values `{strata}` (the stratum level), `{n}` (rows
#'   at the level), `{N}` (rows in the level's parent stratum) and `{p}`
#'   (`n/N`) are available in braces. Default is `"{strata}"`.
#' @param quiet (`scalar logical`)\cr Whether to suppress the message listing
#'   the column headers when they differ between the tables. Default is
#'   `FALSE`.
#'
#' @return A table of class
#'   `c("tbl_strata_nested_stack", "tbl_stack", "ltsummary")`.
#' @family stack, merge and stratify
#' @family table builders
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' tbl_strata_nested_stack(
#'   trial,
#'   strata = trt,
#'   .tbl_fun = ~ .x |>
#'     tbl_summary(include = c(age, grade), missing = "no") |>
#'     modify_header(all_stat_cols() ~ "**Summary Statistics**")
#' )
#'
#' # Example 2 ----------------------------------
#' # counts in the row headers, shown in bold
#' tbl_strata_nested_stack(
#'   trial,
#'   strata = trt,
#'   .tbl_fun = ~ .x |>
#'     tbl_summary(include = c(age, grade), missing = "no") |>
#'     modify_header(all_stat_cols() ~ "**Summary Statistics**"),
#'   row_header = "{strata}, n={n}"
#' ) |>
#'   modify_bold(columns = label, rows = tbl_indent_id1 > 0)
tbl_strata_nested_stack <- function(data,
                                    strata,
                                    .tbl_fun,
                                    ...,
                                    row_header = "{strata}",
                                    quiet = FALSE) {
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
  check_string(row_header, arg = "row_header")
  check_scalar_logical(quiet)
  env <- parent.frame()
  strata <- eval_select(substitute(strata), names(data), env = env, data = data, arg = "strata")
  if (!length(strata) || any(strata %in% c("stat", "stat_name", "n", "N", "p", "strata"))) {
    abort(
      "At least one column must be selected in the `strata` argument, and columns cannot ",
      "be named \"stat\", \"stat_name\", \"n\", \"N\", \"p\", and \"strata\"."
    )
  }
  fn <- formula_to_function(.tbl_fun, arg = ".tbl_fun")
  call <- match.call()
  inputs <- list(data = data, strata = strata, .tbl_fun = .tbl_fun,
                 row_header = row_header, quiet = quiet)

  full_data <- data
  incomplete <- !stats::complete.cases(data[strata])
  if (any(incomplete)) {
    n_bad <- sum(incomplete)
    inform(
      n_bad, " missing observation", if (n_bad > 1L) "s", " in the ", quote_and(strata),
      " column", if (length(strata) > 1L) "s",
      if (n_bad > 1L) " have been removed." else " has been removed."
    )
    data <- restore_labels(data[!incomplete, , drop = FALSE], full_data)
  }

  gr <- strata_groups(data, strata)
  keys <- join_key(data, strata)
  tbls <- lapply(seq_along(gr$key), function(i) {
    d <- strata_subset(data, keys == gr$key[i], strata)
    tryCatch(fn(d, ...), error = function(e) {
      abort(
        "There was an error building the table for stratum \"", gr$strata[i], "\". ",
        conditionMessage(e)
      )
    })
  })

  # header counts come from the original data: each depth keeps the rows
  # complete in its first d strata columns
  headers <- nested_headers(full_data, gr$values, strata, row_header, env)
  ids <- vapply(seq_len(nrow(headers)), function(i) {
    paste(paste(strata, encodeString(unlist(headers[i, ]), quote = "\""), sep = "="),
          collapse = ",")
  }, character(1))

  first_col <- first_unhidden_column(tbls[[1]])
  check_nesting_tables(tbls, first_col)
  n_strata <- length(strata)
  for (i in seq_along(tbls)) {
    depths <- which(!duplicated_at_depth(gr$values, strata)[i, ])
    tbls[[i]] <- prepend_header_rows(tbls[[i]], first_col, depths,
                                     unlist(headers[i, ]), n_strata)
  }

  res <- stack_tables(tbls, quiet = quiet, tbl_ids = ids,
                      class = c("tbl_strata_nested_stack", "tbl_stack"))
  for (d in seq_len(n_strata)) {
    res <- .modify_table_styling(
      res, first_col, rows = rows_predicate(bquote(.data$tbl_indent_id1 == .(d))),
      indent = (d - 1L) * 4L
    )
  }
  res$call_list <- list(tbl_row_split = call)
  res$inputs <- list(tbl_row_split = inputs)
  res
}

# For each stratum (row) and depth (column): is this stratum the first of
# its depth-d group, i.e. does it show the depth-d row header?
duplicated_at_depth <- function(values, strata) {
  out <- matrix(FALSE, nrow = nrow(values), ncol = length(strata))
  for (d in seq_along(strata)) {
    out[, d] <- duplicated(join_key(values, strata[seq_len(d)]))
  }
  out
}

# The row-header text of every stratum at every depth. Counts are taken
# within the rows complete in the first d strata columns: `n` is the rows at
# the level, `N` the rows in the parent combination.
nested_headers <- function(data, values, strata, row_header, env) {
  out <- as.data.frame(matrix(NA_character_, nrow(values), length(strata)),
                       stringsAsFactors = FALSE)
  names(out) <- strata
  for (d in seq_along(strata)) {
    dd <- data[stats::complete.cases(data[strata[seq_len(d)]]), , drop = FALSE]
    counts <- table(join_key(dd, strata[seq_len(d)]))
    group_key <- join_key(values, strata[seq_len(d)])
    n <- as.numeric(counts[group_key])
    if (d == 1L) {
      N <- rep(nrow(dd), nrow(values))
    } else {
      parent_counts <- table(join_key(dd, strata[seq_len(d - 1L)]))
      N <- as.numeric(parent_counts[join_key(values, strata[seq_len(d - 1L)])])
    }
    out[[d]] <- vapply(seq_len(nrow(values)), function(i) {
      glue_lite(row_header, data = list(
        strata = as.character(values[[strata[d]]][i]), n = n[i], N = N[i], p = n[i] / N[i]
      ), env = env)
    }, character(1))
  }
  out
}

check_nesting_tables <- function(tbls, first_col) {
  for (i in seq_along(tbls)) {
    col_i <- first_unhidden_column(tbls[[i]])
    if (!identical(col_i, first_col)) {
      abort(
        "The first column shown in each table must be the same. The first table prints \"",
        first_col, "\" in the first position, and table ", i, " has \"", col_i, "\"."
      )
    }
    if (!is.character(tbls[[i]]$table_body[[col_i]])) {
      abort(
        "The first column printed must be <character>, which is not the case for table ",
        i, " and column \"", col_i, "\"."
      )
    }
    if ("tbl_indent_id1" %in% names(tbls[[i]]$table_body)) {
      abort(
        "The `tbl_strata_nested_stack()` function can only be run once on a table. ",
        "One of the tables already contains a column named \"tbl_indent_id1\" ",
        "indicating the function was previously executed."
      )
    }
  }
  invisible()
}

# Prepend the row-header rows (tbl_indent_id1 = depth) and push the table's
# own rows one indent level per stratum.
prepend_header_rows <- function(tbl, first_col, depths, texts, n_strata) {
  body <- tbl$table_body
  body$tbl_indent_id1 <- 0L
  if (length(depths)) {
    hdr <- body[rep(NA_integer_, length(depths)), , drop = FALSE]
    hdr$tbl_indent_id1 <- as.integer(depths)
    hdr[[first_col]] <- texts[depths]
    body <- rbind(hdr, body)
  }
  body <- body[c("tbl_indent_id1", first_col, setdiff(names(body), c("tbl_indent_id1", first_col)))]
  rownames(body) <- NULL
  tbl$table_body <- body
  tbl <- update_table_styling(tbl)
  # every body row moves in one level per stratum; the base rule sits before
  # the table's own (bumped) rules so that those still win where they apply
  ind <- tbl$table_styling$indent
  bump <- ind$column == first_col
  ind$n_spaces[bump] <- ind$n_spaces[bump] + n_strata * 4L
  base <- styling_rows(first_col, rows = rows_predicate(quote(.data$tbl_indent_id1 == 0L)),
                       n_spaces = n_strata * 4L)
  ind <- rbind(base, ind)
  rownames(ind) <- NULL
  tbl$table_styling$indent <- ind
  tbl
}
