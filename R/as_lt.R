#' Convert an ltsummary table to an lt table
#'
#' @description
#' Converts an ltsummary object to an `"lt_tbl"` object, that is, a table
#' created with `lt::lt()`. The function runs in the background when a table
#' is printed or knit. Call it yourself to add the formatting available in
#' the [lt package](https://github.com/yihui/lt): the result accepts any
#' `lt::lt_*()` function, for example `lt::lt_width()` to set the table width
#' or `lt::lt_export()` to save the table as HTML, PDF or PNG.
#'
#' The conversion translates the table body and every styling instruction
#' (header labels, spanning headers, footnotes, source notes, abbreviations,
#' bold and italic text, indentation, missing-value symbols, merged columns)
#' into a sequence of lt calls. `as_lt(return_calls = TRUE)` returns that
#' sequence, and `include` drops calls from it.
#'
#' @param x (`ltsummary`)\cr An ltsummary object.
#' @param include ([selector][select_helpers])\cr The lt calls to include,
#'   selected by name, e.g. `include = -starts_with("lt_align")` to keep lt's
#'   default alignment. The `"lt"` call is always included. Run
#'   `names(as_lt(x, return_calls = TRUE))` to see the names; a function that
#'   is called more than once has a numbered name for each call, such as
#'   `lt_align` and `lt_align_2`. Default is `everything()`.
#' @param return_calls (`scalar logical`)\cr When `TRUE`, the list of
#'   unevaluated lt calls is returned instead of the table. Default is
#'   `FALSE`.
#' @param css (`character`)\cr Optional paths or URLs of stylesheets, passed
#'   to `lt::lt_css()`.
#' @param ... Not used.
#'
#' @return An `lt_tbl` object, or a named list of calls when
#'   `return_calls = TRUE`.
#' @family output
#' @seealso The
#'   [Quarto and R Markdown article](https://tgerke.github.io/ltsummary/articles/quarto.html)
#'   for output formats and saving tables.
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' tbl <- trial |>
#'   tbl_summary(by = trt, include = c(age, grade, response))
#' as_lt(tbl)
#'
#' # Example 2 ----------------------------------
#' # keep customizing with lt functions
#' as_lt(tbl) |>
#'   lt::lt_width("60%") |>
#'   lt::lt_note("Data are simulated")
#'
#' # Example 3 ----------------------------------
#' # the lt calls behind the table, and the table without its alignment calls
#' names(as_lt(tbl, return_calls = TRUE))
#' as_lt(tbl, include = -starts_with("lt_align"))
as_lt <- function(x, include = everything(), return_calls = FALSE, css = NULL, ...) {
  check_ltsummary(x)
  check_scalar_logical(return_calls)
  check_character(css, allow_null = TRUE)
  x <- do.call(theme_element("pkgwide-fun:pre_conversion", identity), list(x))
  styling <- finalize_styling(x)
  # a visible group column becomes lt separator rows, not a body column
  groups <- NULL
  if ("groupname_col" %in% styling$header$column) {
    groups <- as.character(x$table_body$groupname_col)
    styling$header <- styling$header[styling$header$column != "groupname_col", , drop = FALSE]
    for (element in c("spanning_header", "footnote_header", "footnote_body",
                      "footnote_spanning_header", "text_format", "indent")) {
      el <- styling[[element]]
      styling[[element]] <- el[el$column != "groupname_col", , drop = FALSE]
    }
  }
  body <- flatten_table_body(x, styling, markdown_format = FALSE, indent = TRUE)
  body <- body[, styling$header$column, drop = FALSE]
  calls <- table_styling_to_lt_calls(body, styling, css, groups)
  include <- eval_select(substitute(include), names(calls), env = parent.frame(), arg = "include")
  include <- union("lt", include)
  calls <- mark_spanners(calls[names(calls) %in% include])
  if (return_calls) {
    return(calls)
  }
  eval_lt_calls(calls)
}

# Evaluate the calls in sequence; each call after the first refers to the
# accumulating table as `tbl`.
eval_lt_calls <- function(calls) {
  env <- new.env(parent = asNamespace("ltsummary"))
  for (cl in calls) {
    env$tbl <- eval(cl, envir = env)
  }
  env$tbl
}

lt_call <- function(fn, ...) {
  as.call(c(list(call("::", quote(lt), as.name(fn)), quote(tbl)), list(...)))
}

table_styling_to_lt_calls <- function(body, styling, css = NULL, groups = NULL) {
  calls <- list()
  header <- styling$header
  columns <- header$column
  first_col <- columns[1]
  text <- function(value, interpret) {
    if (interpret == "none") as.character(value) else interpret_text(value, interpret)
  }

  calls[["lt"]] <- as.call(list(
    call("::", quote(lt), quote(lt)), body, auto_format = FALSE, auto_label = FALSE
  ))

  labels <- Map(text, header$label, header$interpret_label)
  names(labels) <- columns
  calls[["lt_label"]] <- as.call(c(
    list(call("::", quote(lt), quote(lt_label)), quote(tbl)), labels
  ))

  calls[["lt_align"]] <- lapply(unique(header$align), function(al) {
    lt_call("lt_align", columns = columns[header$align == al], align = al)
  })

  # one manual row group per label, in first appearance order; labels are
  # rendered verbatim (lt escapes them), as gt does for its row groups
  if (!is.null(groups)) {
    labels <- unique(groups[!is.na(groups)])
    args <- lapply(labels, function(g) which(groups == g))
    names(args) <- labels
    calls[["lt_group"]] <- as.call(c(
      list(call("::", quote(lt), quote(lt_group)), quote(tbl)), args
    ))
  }

  # lt renders one row of spanners (still true in lt 1.0), so only the lowest
  # level is emitted; higher levels stay in table_styling for when lt stacks them
  sh <- styling$spanning_header
  if (nrow(sh)) {
    sh <- sh[sh$level == min(sh$level), , drop = FALSE]
    calls[["lt_spanner"]] <- spanner_runs(sh, columns, text)
  }

  if (!is.null(styling$caption)) {
    calls[["lt_header"]] <- lt_call(
      "lt_header", title = text(styling$caption, attr(styling$caption, "text_interpret") %||% "md")
    )
  }

  # lt numbers footnotes in call order and gt by position, so the calls go from
  # the spanning headers to the column headers to the body, left to right and
  # in the body row by row
  sh <- sh[order(match(sh$column, columns)), , drop = FALSE]
  sh$label <- vapply(seq_len(nrow(sh)), function(i) {
    as.character(text(sh$spanning_header[i], sh$text_interpret[i]))
  }, character(1))
  fs <- styling$footnote_spanning_header
  fs$label <- sh$label[match(paste(fs$column, fs$level), paste(sh$column, sh$level))]
  # na.last = NA drops a footnote whose spanning header is not shown
  fs <- fs[order(match(fs$label, sh$label), na.last = NA), , drop = FALSE]
  fs_key <- paste(fs$footnote, fs$text_interpret, sep = "\r")
  fh <- styling$footnote_header
  fh <- fh[order(match(fh$column, columns)), , drop = FALSE]
  fb <- styling$footnote_body
  fb <- fb[order(fb$row_numbers, match(fb$column, columns)), , drop = FALSE]
  fh_key <- paste(fh$footnote, fh$text_interpret, sep = "\r")
  footnotes <- c(
    lapply(unique(fs_key), function(k) {
      sub <- fs[fs_key == k, , drop = FALSE]
      lt_call("lt_footnote", text(sub$footnote[1], sub$text_interpret[1]), "spanner", columns = unique(sub$label))
    }),
    lapply(unique(fh_key), function(k) {
      sub <- fh[fh_key == k, , drop = FALSE]
      lt_call("lt_footnote", text(sub$footnote[1], sub$text_interpret[1]), "column", columns = sub$column)
    }),
    if (nrow(fb)) {
      key <- paste(fb$footnote, fb$text_interpret, fb$column, sep = "\r")
      lapply(unique(key), function(k) {
        sub <- fb[key == k, , drop = FALSE]
        lt_call(
          "lt_footnote", text(sub$footnote[1], sub$text_interpret[1]), "body",
          columns = sub$column[1], rows = sort(unique(sub$row_numbers))
        )
      })
    }
  )
  if (length(footnotes)) calls[["lt_footnote"]] <- footnotes

  notes <- list()
  ab <- styling$abbreviation
  if (nrow(ab)) {
    notes[[length(notes) + 1L]] <- lt_call(
      "lt_note", text(abbreviation_note(ab, styling$abbreviation_format), ab$text_interpret[nrow(ab)])
    )
  }
  sn <- styling$source_note
  for (i in seq_len(nrow(sn))) {
    notes[[length(notes) + 1L]] <- lt_call("lt_note", text(sn$source_note[i], sn$text_interpret[i]))
  }
  if (length(notes)) calls[["lt_note"]] <- notes

  ind <- styling$indent[styling$indent$column == first_col, , drop = FALSE]
  if (nrow(ind)) {
    calls[["lt_indent"]] <- lapply(seq_len(nrow(ind)), function(i) {
      lt_call("lt_indent", rows = ind$row_numbers[[i]], level = max(1L, ind$n_spaces[i] %/% 4L))
    })
  }

  tf <- styling$text_format
  if (nrow(tf)) {
    calls[["lt_style"]] <- lapply(seq_len(nrow(tf)), function(i) {
      args <- list(columns = tf$column[i], rows = tf$row_numbers[[i]])
      args[[tf$format_type[i]]] <- TRUE
      do.call(lt_call, c(list("lt_style"), args))
    })
  }

  # a rule above the model statistics of add_glance_table()
  if (length(styling$horizontal_line_above)) {
    calls[["lt_style_line"]] <- lt_call(
      "lt_style", rows = styling$horizontal_line_above, borderTop = "1px solid #888"
    )
  }

  # theme_ltsummary_compact() stores plain values in the theme; the lt call
  # is emitted here so every lt:: call stays in this file (decisions/0015)
  table_style <- theme_element("as_lt-lst:table_style")
  if (!is.null(table_style)) {
    rules <- list()
    if (!is.null(table_style$font_size)) {
      rules[[".lt-table"]] <- list(fontSize = paste0(table_style$font_size, "px"))
    }
    if (!is.null(table_style$cell_padding)) {
      pad <- paste0(table_style$cell_padding, "px")
      rules[[".lt-table th, .lt-table td"]] <- list(paddingTop = pad, paddingBottom = pad)
    }
    if (length(rules)) {
      calls[["lt_css_theme"]] <- do.call(lt_call, c(list("lt_css"), rules))
    }
  }

  if (!is.null(css)) {
    calls[["lt_css"]] <- do.call(lt_call, c(list("lt_css"), as.list(css)))
  }

  unlist_calls(calls)
}

# lt spanners must cover contiguous columns: split each spanner's columns into
# runs in display order and emit one call per run.
spanner_runs <- function(sub, columns, text) {
  out <- list()
  for (label in unique(sub$spanning_header)) {
    rows <- sub[sub$spanning_header == label, , drop = FALSE]
    pos <- sort(match(rows$column, columns))
    run_id <- cumsum(c(1L, diff(pos) != 1L))
    for (r in unique(run_id)) {
      out[[length(out) + 1L]] <- lt_call(
        "lt_spanner", label = text(label, rows$text_interpret[1]), columns = columns[pos[run_id == r]]
      )
    }
  }
  out
}

# lt adds the number of a footnote to a spanner only when the label is plain
# text. An HTML label is an array in lt.js and never equals the label the
# footnote names (lt 0.5 to 1.0), so the number is written into the label here
# (decisions/0009). It is counted as lt counts: in call order, once per text.
# The footnote still names the label without the number, so an lt that finds
# HTML labels will not number them twice. lt.css draws the brackets around a
# number; the hidden ones are for RTF, where lt strips the tags and
# "N = 200" would otherwise become "N = 2001".
mark_spanners <- function(calls) {
  fn <- vapply(calls, function(cl) as.character(cl[[1]][[3]]), character(1))
  notes <- calls[fn == "lt_footnote"]
  texts <- vapply(notes, function(cl) as.character(cl[[3]]), character(1))
  number <- match(texts, unique(texts))
  for (i in which(fn == "lt_spanner")) {
    label <- calls[[i]]$label
    here <- vapply(notes, function(cl) cl[[4]] == "spanner" && as.character(label) %in% cl$columns, logical(1))
    if (inherits(label, "AsIs") && any(here)) {
      calls[[i]]$label <- I(paste0(
        label, "<span hidden> [</span><sup class=\"lt-fnref\">",
        paste(sort(unique(number[here])), collapse = ","), "</sup><span hidden>]</span>"
      ))
    }
  }
  calls
}

# Elements holding several calls are flattened to `name`, `name_2`, ... so
# the list can be subset by name with `include`.
unlist_calls <- function(calls) {
  out <- list()
  for (nm in names(calls)) {
    el <- calls[[nm]]
    if (is.call(el)) {
      out[[nm]] <- el
    } else {
      for (i in seq_along(el)) {
        out[[if (i == 1L) nm else paste0(nm, "_", i)]] <- el[[i]]
      }
    }
  }
  out
}

# Apply formatting functions, merges, missing symbols and (optionally)
# markdown emphasis to table_body, returning an all-character data frame.
# This backs both as_lt() and as.data.frame(), so the two always agree.
flatten_table_body <- function(x, styling = finalize_styling(x), markdown_format = FALSE,
                               indent = FALSE, fmt_missing = TRUE) {
  original <- x$table_body
  body <- original
  ff <- styling$fmt_fun
  for (i in seq_len(nrow(ff))) {
    col <- ff$column[i]
    rows <- ff$row_numbers[[i]]
    formatted <- ff$fmt_fun[[i]](original[[col]][rows])
    if (!is.character(body[[col]])) body[[col]] <- as.character(body[[col]])
    body[[col]][rows] <- as.character(formatted)
  }
  for (col in names(body)) {
    if (!is.character(body[[col]])) body[[col]] <- as.character(body[[col]])
  }
  if (fmt_missing) {
    fm <- styling$fmt_missing
    for (i in seq_len(nrow(fm))) {
      col <- fm$column[i]
      rows <- fm$row_numbers[[i]]
      body[[col]][rows][is.na(body[[col]][rows])] <- fm$symbol[i]
    }
  }
  pf <- styling$post_fmt_fun
  for (i in seq_len(nrow(pf))) {
    col <- pf$column[i]
    rows <- pf$row_numbers[[i]]
    body[[col]][rows] <- as.character(pf$fmt_fun[[i]](body[[col]][rows]))
  }
  # every pattern reads the pre-merge cells, as gtsummary's do: a pattern on
  # one column may reference another column that is itself merged
  cm <- styling$cols_merge
  merge_source <- body
  for (i in seq_len(nrow(cm))) {
    col <- cm$column[i]
    rows <- cm$row_numbers[[i]]
    body[[col]][rows] <- vapply(rows, function(r) {
      glue_lite(cm$pattern[i], data = lapply(merge_source[r, , drop = FALSE], function(v) if (is.na(v)) "NA" else v))
    }, character(1))
  }
  tf <- styling$text_format
  if (markdown_format) {
    for (i in seq_len(nrow(tf))) {
      col <- tf$column[i]
      rows <- tf$row_numbers[[i]]
      marker <- if (tf$format_type[i] == "bold") "__" else "_"
      cells <- body[[col]][rows]
      body[[col]][rows] <- ifelse(is.na(cells), cells, paste0(marker, cells, marker))
    }
  }
  if (indent) {
    ind <- styling$indent
    first_col <- setdiff(styling$header$column, "groupname_col")[1]
    for (i in seq_len(nrow(ind))) {
      col <- ind$column[i]
      if (identical(col, first_col)) next
      rows <- ind$row_numbers[[i]]
      pad <- strrep("\u00a0", ind$n_spaces[i])
      body[[col]][rows] <- paste0(pad, body[[col]][rows])
    }
    for (col in names(body)) body[[col]][is.na(body[[col]])] <- ""
  }
  rownames(body) <- NULL
  body
}

#' Convert an ltsummary table to a data frame
#'
#' Returns the formatted table as a plain data frame, the counterpart of
#' `gtsummary::as_tibble()`. Formatting functions, merged columns and hidden
#' columns are applied; bold and italic cells are wrapped in markdown markers
#' (`__bold__`, `_italic_`); and the column names are the header labels.
#'
#' @inheritParams as_lt
#' @param col_labels (`scalar logical`)\cr Whether to name the columns with
#'   their header labels. Default is `TRUE`; `FALSE` keeps the column names of
#'   `x$table_body`.
#' @param fmt_missing (`scalar logical`)\cr Whether to replace missing values
#'   with the symbols set by [modify_missing_symbol()]. Default is `FALSE`,
#'   which leaves them `NA`.
#' @param row.names,optional Not used.
#'
#' @return A data frame.
#' @family output
#' @export
#' @examples
#' tbl <- trial |>
#'   tbl_summary(by = trt, include = c(age, grade, response)) |>
#'   bold_labels()
#'
#' # Example 1 ----------------------------------
#' as.data.frame(tbl)
#'
#' # Example 2 ----------------------------------
#' # without the header labels, and with the missing-value symbols
#' tbl |>
#'   modify_missing_symbol(
#'     "n/a", columns = all_stat_cols(), rows = row_type == "label"
#'   ) |>
#'   as.data.frame(col_labels = FALSE, fmt_missing = TRUE)
as.data.frame.ltsummary <- function(x, row.names = NULL, optional = FALSE, ...,
                                    col_labels = TRUE, fmt_missing = FALSE) {
  check_scalar_logical(col_labels)
  check_scalar_logical(fmt_missing)
  x <- do.call(theme_element("pkgwide-fun:pre_conversion", identity), list(x))
  styling <- finalize_styling(x)
  body <- flatten_table_body(x, styling, markdown_format = TRUE, indent = FALSE, fmt_missing = fmt_missing)
  body <- body[, styling$header$column, drop = FALSE]
  # a group label is shown on the first row of its group, as in a rendered table
  if ("groupname_col" %in% names(body)) {
    body$groupname_col[duplicated(body$groupname_col)] <- NA
  }
  if (col_labels) {
    names(body) <- styling$header$label
  }
  body
}
