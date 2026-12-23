#' Stack tables
#'
#' @description
#' Appends two or more ltsummary tables on top of each other. The columns of
#' the result are the union of the input columns, matched by name, and every
#' styling instruction of every input is kept: a hidden `tbl_id1` column
#' records which table each row came from, and the stored row selectors are
#' scoped to it. Stacking tables that are themselves stacked adds `tbl_id2`
#' outside `tbl_id1`, and so on. The interface is that of
#' `gtsummary::tbl_stack()`.
#'
#' With `group_header`, each table is labelled with a full-width group row.
#' The group column renders as lt separator rows, and [as.data.frame()][as.data.frame.ltsummary]
#' shows the label on the first row of each group. [bold_labels()] and
#' friends keep targeting the label column of the stacked table, not the
#' group rows.
#'
#' Header labels are taken from the first table that has them; use
#' `attr_order` to give a later table precedence. The attributes a table can
#' hold only one of, its caption and its horizontal rule, always come from
#' the first table in `tbls` that has them.
#'
#' @param tbls (`list`)\cr List of ltsummary tables.
#' @param group_header (`character`)\cr Header placed above each table's
#'   rows, one per table. Default is `NULL`, for no group rows.
#' @param quiet (`scalar logical`)\cr Whether to suppress the message listing
#'   the column headers when they differ between the tables. Default is
#'   `FALSE`.
#' @param attr_order (`integer`)\cr The order in which the tables' header
#'   labels take precedence. `attr_order = 2` uses the headers of the second
#'   table. Default is the order of `tbls`.
#' @param tbl_ids (`character`)\cr Optional names for the input tables, one
#'   per table, used to name the `tbls` element of the result.
#' @param tbl_id_lbls (`vector`)\cr Optional labels, one per table, stored in
#'   a hidden `tbl_id1_lbl` column of the result's `table_body`. Mostly for
#'   the development of other functions.
#'
#' @return A table of class `c("tbl_stack", "ltsummary")` whose `tbls`
#'   element holds the input tables.
#' @family stack and merge
#' @family table builders
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # an unadjusted and an adjusted model of the same term
#' t1 <- glm(response ~ trt, trial, family = binomial) |>
#'   tbl_regression(
#'     exponentiate = TRUE,
#'     label = list(trt = "Treatment (unadjusted)")
#'   )
#' t2 <- glm(response ~ trt + grade + stage + marker, trial, family = binomial) |>
#'   tbl_regression(
#'     include = trt,
#'     exponentiate = TRUE,
#'     label = list(trt = "Treatment (adjusted)")
#'   )
#' tbl_stack(list(t1, t2))
#'
#' # Example 2 ----------------------------------
#' # group headers label the two models
#' t3 <- glm(death ~ trt, trial, family = binomial) |>
#'   tbl_regression(exponentiate = TRUE)
#' tbl_stack(list(t1, t3), group_header = c("Tumor Response", "Death"))
tbl_stack <- function(tbls,
                      group_header = NULL,
                      quiet = FALSE,
                      attr_order = seq_along(tbls),
                      tbl_ids = NULL,
                      tbl_id_lbls = NULL) {
  if (!inherits(tbls, "list")) {
    abort("The `tbls` argument must be class <list>, not a ", class_label(tbls), " object.")
  }
  for (tbl in tbls) {
    if (!inherits(tbl, "ltsummary")) {
      abort("Each element of the list `tbls` must be class <ltsummary>.")
    }
  }
  if (!length(tbls)) {
    abort("The `tbls` argument cannot be an empty list.")
  }
  check_scalar_logical(quiet)
  if (!is.numeric(attr_order) || anyNA(attr_order) || any(attr_order != trunc(attr_order))) {
    abort("The `attr_order` argument must be an integer vector.")
  }
  if (any(attr_order < 1 | attr_order > length(tbls))) {
    abort("The `attr_order` argument must be in the interval `[1, ", length(tbls), "]`.")
  }
  if (!is.null(group_header)) {
    if (!is.character(group_header)) {
      abort("The `group_header` argument must be class <character> or empty, not a ",
            class_label(group_header), " object.")
    }
    if (length(group_header) != length(tbls)) {
      abort("The `group_header` argument must be length ", length(tbls), " or empty.")
    }
  }
  if (!is.null(tbl_ids)) {
    if (!is.character(tbl_ids)) {
      abort("The `tbl_ids` argument must be class <character> or empty, not a ",
            class_label(tbl_ids), " object.")
    }
    if (length(tbl_ids) != length(tbls)) {
      abort("Arguments `tbls` and `tbl_ids` must be the same length.")
    }
  }
  if (!is.null(tbl_id_lbls) && length(tbl_id_lbls) != length(tbls)) {
    abort("Arguments `tbls` and `tbl_id_lbls` must be the same length.")
  }
  stack_tables(
    tbls, group_header = group_header, quiet = quiet, attr_order = as.integer(attr_order),
    tbl_ids = tbl_ids, tbl_id_lbls = tbl_id_lbls, call = match.call()
  )
}

# The stacking core, shared with tbl_uvregression() and
# tbl_strata_nested_stack(). Styling entries of table i are scoped to its
# rows through the hidden id column, so they survive reordering and row
# removal (decisions/0002, decisions/0013).
stack_tables <- function(tbls,
                         group_header = NULL,
                         quiet = TRUE,
                         attr_order = seq_along(tbls),
                         tbl_ids = NULL,
                         tbl_id_lbls = NULL,
                         call = NULL,
                         class = "tbl_stack") {
  id_col <- tbl_id_column(tbls)

  bodies <- lapply(seq_along(tbls), function(i) {
    body <- tbls[[i]]$table_body
    body[[id_col]] <- i
    if (!is.null(tbl_id_lbls)) {
      body[[paste0(id_col, "_lbl")]] <- tbl_id_lbls[i]
    }
    if (!is.null(group_header)) {
      body$groupname_col <- group_header[i]
    }
    body
  })
  body <- bind_rows_lite(bodies)
  lead <- c(
    intersect("groupname_col", names(body)),
    grep("^tbl_id[0-9]+$", names(body), value = TRUE),
    grep("^tbl_id[0-9]+_lbl$", names(body), value = TRUE)
  )
  body <- body[c(lead, setdiff(names(body), lead))]

  ts <- new_table_styling(body)
  ord <- union(attr_order, seq_along(tbls))
  header <- bind_rows_lite(lapply(ord, function(i) tbls[[i]]$table_styling$header))
  ts$header <- header[!duplicated(header$column), , drop = FALSE]

  elements <- c(
    "spanning_header", "footnote_header", "footnote_body", "footnote_spanning_header",
    "abbreviation", "source_note", "fmt_fun", "post_fmt_fun", "text_format",
    "indent", "fmt_missing", "cols_merge"
  )
  for (element in elements) {
    parts <- lapply(rev(ord), function(i) {
      df <- tbls[[i]]$table_styling[[element]]
      if (!is.null(df) && nrow(df) && "rows" %in% names(df)) {
        df$rows <- I(lapply(df$rows, add_tbl_id_guard, id_col = id_col, i = i))
      }
      df
    })
    ts[[element]] <- bind_rows_lite(c(list(ts[[element]]), parts))
  }
  ts$cols_merge <- reduce_cols_merge(ts$cols_merge)

  first_non_null <- function(element) {
    Reduce(`%||%`, lapply(tbls, function(t) t$table_styling[[element]]))
  }
  # single-value elements are assigned through `[` so that a NULL keeps the
  # element in place rather than deleting it from table_styling
  ts["caption"] <- list(first_non_null("caption"))
  ts["horizontal_line_above"] <- list(first_non_null("horizontal_line_above"))
  af <- first_non_null("abbreviation_format")
  if (!is.null(af)) {
    ts$abbreviation_format <- af
  }

  res <- structure(
    list(
      table_body = body, table_styling = ts,
      call_list = if (!is.null(call)) list(tbl_stack = call), tbls = tbls
    ),
    class = unique(c(class, "ltsummary"))
  )
  res <- update_table_styling(res)
  if (!is.null(group_header)) {
    res <- .modify_table_styling(
      res, "groupname_col",
      label = theme_element("tbl_stack-str:group_header", paste0("**", translate_string("Group"), "**")),
      align = "left", hide = FALSE
    )
  }
  if (!is.null(tbl_ids)) {
    names(res$tbls) <- tbl_ids
  }
  if (!quiet) {
    stack_header_message(tbls)
  }
  res
}

# The hidden id column: tbl_id1, or one past the largest id already present
# so that stacking stacked tables nests (tbl_id2 scopes tbl_id1).
tbl_id_column <- function(tbls) {
  existing <- unlist(lapply(tbls, function(t) {
    grep("^tbl_id[0-9]+$", names(t$table_body), value = TRUE)
  }))
  if (!length(existing)) {
    return("tbl_id1")
  }
  paste0("tbl_id", max(as.integer(sub("^tbl_id", "", existing))) + 1L)
}

# Scope one stored row selector to the rows of table `i`. Formulas stay
# formulas in their original environment; positional, logical and function
# selectors become a function evaluated within table i's rows.
add_tbl_id_guard <- function(rows, id_col, i) {
  i <- as.integer(i)
  if (is.null(rows)) {
    return(rows_predicate(bquote(.(as.name(id_col)) == .(i))))
  }
  if (inherits(rows, "formula")) {
    return(new_rows_formula(
      bquote(.(as.name(id_col)) == .(i) & (.(rows[[2]]))),
      environment(rows) %||% baseenv()
    ))
  }
  force(rows)
  force(id_col)
  function(table_body) {
    in_tbl <- table_body[[id_col]] %in% i
    mask <- logical(nrow(table_body))
    mask[in_tbl] <- resolve_rows(rows, table_body[in_tbl, , drop = FALSE])
    mask
  }
}

# finalize_styling() keeps the last cols_merge entry per column, so the
# entries the stacked tables contributed for the same column and pattern are
# collapsed into one whose rows are the union.
reduce_cols_merge <- function(cm) {
  if (nrow(cm) < 2L) {
    return(cm)
  }
  key <- paste(cm$column, cm$pattern, sep = "\r")
  reduced <- lapply(split(cm$rows, factor(key, levels = unique(key))), reduce_rows_any)
  out <- cm[!duplicated(key), , drop = FALSE]
  out$rows <- I(unname(reduced))
  rownames(out) <- NULL
  out
}

reduce_rows_any <- function(rows_list) {
  if (length(rows_list) == 1L) {
    return(rows_list[[1]])
  }
  if (all(vapply(rows_list, function(r) inherits(r, "formula"), logical(1)))) {
    expr <- Reduce(function(a, b) bquote((.(a)) | (.(b))), lapply(rows_list, `[[`, 2L))
    env <- baseenv()
    for (r in rows_list) {
      if (!identical(environment(r), baseenv())) {
        env <- environment(r) %||% baseenv()
        break
      }
    }
    return(new_rows_formula(expr, env))
  }
  function(table_body) {
    Reduce(`|`, lapply(rows_list, resolve_rows, table_body = table_body))
  }
}

# When the visible header labels of the stacked tables differ, list them all
# so the user can pick one with modify_header().
stack_header_message <- function(tbls) {
  headers <- lapply(tbls, function(t) {
    h <- t$table_styling$header
    h[!h$hide, c("column", "label"), drop = FALSE]
  })
  all_headers <- do.call(rbind, headers)
  differs <- any(unlist(
    lapply(split(all_headers$label, all_headers$column), function(l) l != l[1])
  ))
  if (!differs) {
    return(invisible())
  }
  blocks <- vapply(seq_along(headers), function(i) {
    h <- headers[[i]]
    name_col <- format(c(paste("Table", i, "Column Name"), h$column))
    label_col <- c("Header", encodeString(h$label, quote = "\""))
    paste(paste0(name_col, "   ", label_col), collapse = "\n")
  }, character(1))
  inform(
    "Column headers among stacked tables differ.\n",
    "\u2139 Use `modify_header()` to update or `quiet = TRUE` to suppress this message.\n",
    paste(blocks, collapse = "\n")
  )
}
