#' Merge tables
#'
#' @description
#' Merges two or more ltsummary tables side by side, matching rows on the
#' `merge_vars` columns. Merging works best with like tables: the same
#' variables summarized the same way, as in regression models of the same
#' terms. The interface is that of `gtsummary::tbl_merge()`.
#'
#' Every column that is not a merge column is renamed with the table's
#' position (`stat_1_1`, `estimate_2`, ...), and each table's styling
#' follows its renamed columns. Rows of the first table come first, in
#' order; rows found only in a later table are appended, which can put them
#' out of order. Reorder them with [modify_table_body()] if needed.
#'
#' @param tbls (`list`)\cr List of ltsummary tables.
#' @param tab_spanner (`character`)\cr Spanning headers placed over each
#'   table's columns, one per table. The strings are interpreted as markdown
#'   and the header statistics are available in braces, e.g. `"**N = {N}**"`.
#'   Default is `NULL`, which places `"**Table 1**"`, `"**Table 2**"`, ...;
#'   `FALSE` places no spanning headers.
#' @param merge_vars (`character`)\cr Columns of `table_body` the rows are
#'   matched on. Columns named here that are not present in every table are
#'   dropped. Default is `NULL`, which matches on `variable`, `row_type`,
#'   `var_label` and `label` (those present in the first table).
#' @param tbl_ids (`character`)\cr Optional names for the input tables, one
#'   per table, used to name the `tbls` element of the result.
#' @param quiet (`scalar logical`)\cr Whether to suppress the message warning
#'   of possible row-ordering problems when the tables are not alike. Default
#'   is `FALSE`.
#'
#' @return A table of class `c("tbl_merge", "ltsummary")` whose `tbls`
#'   element holds the input tables.
#' @family stack, merge and stratify
#' @family table builders
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # two models of the same terms, side by side
#' t1 <- glm(response ~ trt + grade + age, trial, family = binomial) |>
#'   tbl_regression(exponentiate = TRUE)
#' t2 <- glm(death ~ trt + grade + age, trial, family = binomial) |>
#'   tbl_regression(exponentiate = TRUE)
#' tbl_merge(list(t1, t2), tab_spanner = c("**Tumor Response**", "**Death**"))
#'
#' # Example 2 ----------------------------------
#' # summary statistics beside univariable models
#' t3 <- trial[c("age", "marker", "grade")] |>
#'   tbl_summary(missing = "no") |>
#'   add_n() |>
#'   modify_header(stat_0 = "**Summary Statistics**")
#' t4 <- tbl_uvregression(trial[c("age", "marker", "grade")], method = lm,
#'                        y = age, hide_n = TRUE)
#' tbl_merge(list(t3, t4)) |>
#'   remove_spanning_header(columns = everything())
tbl_merge <- function(tbls,
                      tab_spanner = NULL,
                      merge_vars = NULL,
                      tbl_ids = NULL,
                      quiet = FALSE) {
  if (!inherits(tbls, "list")) {
    abort("Expecting argument `tbls` to be class <list>, e.g. `tbl_merge(tbls = list(tbl1, tbl2))`.")
  }
  for (tbl in tbls) {
    if (!inherits(tbl, "ltsummary")) {
      abort("All objects in `tbls` list must be class <ltsummary>.")
    }
  }
  if (!length(tbls)) {
    abort("The `tbls` argument cannot be an empty list.")
  }
  check_character(merge_vars, allow_null = TRUE)
  if (!is.null(tbl_ids)) {
    if (!is.character(tbl_ids)) {
      abort("The `tbl_ids` argument must be class <character> or empty, not a ",
            class_label(tbl_ids), " object.")
    }
    if (length(tbl_ids) != length(tbls)) {
      abort("Arguments `tbls` and `tbl_ids` must be the same length.")
    }
  }
  check_scalar_logical(quiet)
  if (!is.null(tab_spanner) && !isFALSE(tab_spanner) && !is.character(tab_spanner)) {
    abort("The `tab_spanner` argument must be `NULL`, FALSE, or class <character>.")
  }
  merge_tables(tbls, tab_spanner = tab_spanner, merge_vars = merge_vars, tbl_ids = tbl_ids,
               quiet = quiet, call = match.call())
}

# The merging core, shared with tbl_strata().
merge_tables <- function(tbls,
                         tab_spanner = NULL,
                         merge_vars = NULL,
                         tbl_ids = NULL,
                         quiet = FALSE,
                         call = NULL) {
  if (is.null(merge_vars)) {
    body1 <- tbls[[1]]$table_body
    merge_vars <- c(
      intersect(c("variable", "row_type", "var_label", "label"), names(body1)),
      grep("^group[0-9]+$|^group[0-9]+_level$", names(body1), value = TRUE)
    )
  }
  merge_vars <- Reduce(intersect, lapply(tbls, function(t) names(t$table_body)), merge_vars)
  if (!length(merge_vars)) {
    abort(
      "The tables in the `tbls` argument do not share any columns specified in ",
      "`merge_vars` argument and merge cannot be performed."
    )
  }
  if (!quiet) {
    check_merge_likeness(tbls, merge_vars)
  }

  if (!isFALSE(tab_spanner)) {
    if (is.null(tab_spanner)) {
      tab_spanner <- paste0("**", translate_string("Table"), " ", seq_along(tbls), "**")
    }
    if (length(tab_spanner) != length(tbls)) {
      abort("The lengths of arguments `tbls` and `tab_spanner` must be the same.")
    }
    # the copies stored in `tbls` carry the spanner, as in gtsummary; level 1
    # overrides any earlier level 1 spanner at render time (decisions/0009)
    tbls <- lapply(seq_along(tbls), function(i) {
      apply_tab_spanner(tbls[[i]], merge_vars, tab_spanner[i])
    })
  }

  bodies <- lapply(seq_along(tbls), function(i) {
    body <- tbls[[i]]$table_body
    keep <- names(body) %in% merge_vars
    names(body)[!keep] <- paste0(names(body)[!keep], "_", i)
    body
  })
  body <- Reduce(function(x, y) full_join_lite(x, y, by = merge_vars), bodies)
  body <- body[c(merge_vars, setdiff(names(body), merge_vars))]

  ts <- new_table_styling(body)
  header <- ts$header
  header$hide <- TRUE
  for (i in seq_along(tbls)) {
    rows <- tbls[[i]]$table_styling$header
    if (i != 1L) {
      rows <- rows[!rows$column %in% merge_vars, , drop = FALSE]
    }
    rows$column <- ifelse(rows$column %in% merge_vars, rows$column, paste0(rows$column, "_", i))
    header <- replace_header_rows(header, rows)
  }
  ts$header <- header

  elements <- c(
    "spanning_header", "footnote_header", "footnote_body", "footnote_spanning_header",
    "abbreviation", "source_note", "fmt_fun", "post_fmt_fun", "text_format",
    "indent", "fmt_missing", "cols_merge"
  )
  for (element in elements) {
    parts <- lapply(rev(seq_along(tbls)), function(i) {
      df <- tbls[[i]]$table_styling[[element]]
      if (is.null(df) || !nrow(df)) {
        return(df)
      }
      if ("column" %in% names(df)) {
        df$column <- ifelse(df$column %in% merge_vars | is.na(df$column),
                            df$column, paste0(df$column, "_", i))
      }
      if ("rows" %in% names(df)) {
        df$rows <- I(lapply(df$rows, rename_rows_selector, i = i, tbl = tbls[[i]],
                            merge_vars = merge_vars))
      }
      if ("pattern" %in% names(df)) {
        df$pattern <- vapply(df$pattern, rename_pattern, character(1), i = i,
                             columns = tbls[[i]]$table_styling$header$column,
                             merge_vars = merge_vars)
      }
      df
    })
    ts[[element]] <- bind_rows_lite(c(list(ts[[element]]), parts))
  }

  ts["caption"] <- list(Reduce(`%||%`, lapply(tbls, function(t) t$table_styling$caption)))
  af <- Reduce(`%||%`, lapply(tbls, function(t) t$table_styling$abbreviation_format))
  if (!is.null(af)) {
    ts$abbreviation_format <- af
  }
  for (i in seq_along(tbls)) {
    hla <- tbls[[i]]$table_styling$horizontal_line_above
    if (!is.null(hla)) {
      ts$horizontal_line_above <- rename_rows_selector(hla, i, tbls[[i]], merge_vars)
      break
    }
  }

  res <- structure(
    list(
      table_body = body, table_styling = ts, tbls = tbls,
      call_list = if (!is.null(call)) list(tbl_merge = call)
    ),
    class = c("tbl_merge", "ltsummary")
  )
  res <- update_table_styling(res)
  if (!is.null(tbl_ids)) {
    names(res$tbls) <- tbl_ids
  }
  res
}

# One spanning header over every non-merge column of the table, with the
# header statistics substituted per column.
apply_tab_spanner <- function(tbl, merge_vars, text) {
  tbl <- update_table_styling(tbl)
  cols <- setdiff(tbl$table_styling$header$column, merge_vars)
  if (!length(cols)) {
    return(tbl)
  }
  dots <- evaluate_header_glue(tbl, stats::setNames(rep(list(text), length(cols)), cols))
  .modify_table_styling(tbl, cols, spanning_header = unlist(dots[cols]), level = 1L)
}

check_merge_likeness <- function(tbls, merge_vars) {
  info <- "\u2139 See `tbl_merge()` help file for details. Use `quiet=TRUE` to silence message."
  n1 <- nrow(tbls[[1]]$table_body)
  for (i in seq_along(tbls)[-1]) {
    if (nrow(tbls[[i]]$table_body) != n1) {
      inform(
        "The number rows in the tables to be merged do not match, ",
        "which may result in rows appearing out of order.\n", info
      )
      return(invisible())
    }
  }
  for (i in seq_along(tbls)) {
    if (anyDuplicated(join_key(tbls[[i]]$table_body, merge_vars))) {
      inform(
        "The `merge_vars` columns do not uniquely identify rows in all `tbls`, ",
        "which may result in rows appearing out of order.\n", info
      )
      return(invisible())
    }
  }
  invisible()
}

# One string per row from the key columns, with NA distinct from "NA" and
# matching NA, as dplyr's joins do.
join_key <- function(df, by) {
  cols <- lapply(df[by], function(v) {
    v <- as.character(v)
    v[is.na(v)] <- "\rNA"
    v
  })
  if (length(by) == 1L) {
    return(cols[[1]])
  }
  do.call(paste, c(cols, sep = "\r"))
}

# A full join that reproduces dplyr's row order: the rows of `x` in order
# (duplicate keys expand to every match), then the unmatched rows of `y` in
# their own order.
full_join_lite <- function(x, y, by) {
  kx <- join_key(x, by)
  ky <- join_key(y, by)
  matches <- lapply(kx, function(k) which(ky == k))
  xi <- rep(seq_len(nrow(x)), pmax(lengths(matches), 1L))
  yi <- unlist(lapply(matches, function(m) if (length(m)) m else NA_integer_), use.names = FALSE)
  rest <- setdiff(seq_len(nrow(y)), unlist(matches, use.names = FALSE))
  out <- x[c(xi, rep(NA_integer_, length(rest))), , drop = FALSE]
  out[length(xi) + seq_along(rest), by] <- y[rest, by, drop = FALSE]
  out <- cbind(out, y[c(yi, rest), setdiff(names(y), by), drop = FALSE])
  rownames(out) <- NULL
  out
}

replace_header_rows <- function(header, rows) {
  for (col in setdiff(names(rows), names(header))) {
    header[[col]] <- NA
  }
  idx <- match(rows$column, header$column)
  ok <- !is.na(idx)
  header[idx[ok], names(rows)] <- rows[ok, , drop = FALSE]
  header
}

# Rename the table_body columns referenced in a stored `rows` formula to
# their suffixed names. Symbols are renamed wherever they appear, including
# `.data$col`; string forms such as `.data[["col"]]` are left alone, as in
# gtsummary. Positional, logical and function selectors pass through.
rename_rows_selector <- function(rows, i, tbl, merge_vars) {
  if (!inherits(rows, "formula")) {
    return(rows)
  }
  expr <- rows[[2]]
  vars <- intersect(setdiff(all.vars(expr), merge_vars), tbl$table_styling$header$column)
  if (!length(vars)) {
    return(rows)
  }
  subs <- stats::setNames(lapply(paste0(vars, "_", i), as.name), vars)
  new_rows_formula(do.call("substitute", list(expr, subs)), environment(rows) %||% baseenv())
}

rename_pattern <- function(pattern, i, columns, merge_vars) {
  vars <- intersect(setdiff(extract_braces(pattern)[[1]], merge_vars), columns)
  for (v in vars) {
    pattern <- gsub(paste0("{", v, "}"), paste0("{", v, "_", i, "}"), pattern, fixed = TRUE)
  }
  pattern
}
