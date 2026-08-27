#' Create an ltsummary object
#'
#' Ingests a data frame and adds the infrastructure around it to make it an
#' ltsummary object, so that the `modify_*()` and `bold_*()` functions,
#' [as_lt()] and the print methods can be used with it. Every column is shown
#' and labelled with its `label` attribute or its name, and a column named
#' `label` is left-aligned.
#'
#' @param table_body (`data.frame`)\cr A data frame that becomes the
#'   `table_body` of the object.
#' @param ... Other objects added to the ltsummary list, such as `inputs` or
#'   `call_list`.
#'
#' @return An object of class `"ltsummary"`: a list with elements
#'   `table_body` and `table_styling`, plus anything passed through `...`.
#' @family building blocks
#' @seealso The
#'   [object definition article](https://tgerke.github.io/ltsummary/articles/ltsummary-definition.html)
#'   describes `table_body` and `table_styling`.
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' data.frame(label = c("Age", "Grade"), stat_0 = c("47 (38, 57)", "62 (31%)")) |>
#'   as_ltsummary()
#'
#' # Example 2 ----------------------------------
#' # a data frame of results, styled with the modifier functions
#' df <- data.frame(
#'   label = c("Age", "Marker"),
#'   estimate = c(1.234, -0.567),
#'   conf.low = c(0.9, -1.1),
#'   conf.high = c(1.6, 0.02),
#'   p.value = c(0.0004, 0.21)
#' )
#' as_ltsummary(df) |>
#'   modify_header(
#'     label = "**Variable**", estimate = "**Beta**",
#'     conf.low = "**95% CI**", p.value = "**p-value**"
#'   ) |>
#'   modify_fmt_fun(
#'     c(estimate, conf.low, conf.high) ~ label_style_sigfig(),
#'     p.value = label_style_pvalue()
#'   ) |>
#'   modify_column_merge(pattern = "{conf.low}, {conf.high}") |>
#'   modify_abbreviation("CI = Confidence Interval") |>
#'   bold_p()
as_ltsummary <- function(table_body, ...) {
  check_data_frame(table_body)
  table_body <- as.data.frame(table_body, stringsAsFactors = FALSE)
  x <- list(table_body = table_body, table_styling = new_table_styling(table_body))
  x <- c(x, list(...))
  structure(x, class = "ltsummary")
}

# Internal constructor: as_ltsummary() with every column except `label` hidden.
new_ltsummary <- function(table_body, ..., class = character()) {
  x <- as_ltsummary(table_body, ...)
  x$table_styling$header$hide <- x$table_styling$header$column != "label"
  class(x) <- unique(c(class, "ltsummary"))
  x
}

new_table_styling <- function(table_body) {
  columns <- names(table_body)
  labels <- vapply(columns, function(col) attr(table_body[[col]], "label") %||% col, character(1))
  list(
    header = data.frame(
      column = columns,
      hide = FALSE,
      align = ifelse(columns == "label", "left", "center"),
      interpret_label = "md",
      label = unname(labels),
      modify_stat_level = NA_character_,
      modify_stat_N = NA_real_,
      modify_stat_n = NA_real_,
      modify_stat_p = NA_real_,
      modify_stat_N_event = NA_real_,
      stringsAsFactors = FALSE
    ),
    spanning_header = data.frame(
      level = integer(), column = character(), spanning_header = character(),
      text_interpret = character(), remove = logical(), stringsAsFactors = FALSE
    ),
    footnote_header = data.frame(
      column = character(), footnote = character(), text_interpret = character(),
      replace = logical(), remove = logical(), stringsAsFactors = FALSE
    ),
    footnote_body = data.frame(
      column = character(), rows = I(list()), footnote = character(),
      text_interpret = character(), replace = logical(), remove = logical(),
      stringsAsFactors = FALSE
    ),
    footnote_spanning_header = data.frame(
      column = character(), footnote = character(), level = integer(),
      text_interpret = character(), replace = logical(), remove = logical(),
      stringsAsFactors = FALSE
    ),
    abbreviation = data.frame(
      column = character(), abbreviation = character(), text_interpret = character(),
      stringsAsFactors = FALSE
    ),
    source_note = data.frame(
      id = integer(), source_note = character(), text_interpret = character(),
      remove = logical(), stringsAsFactors = FALSE
    ),
    text_format = data.frame(
      column = character(), rows = I(list()), format_type = character(),
      undo_text_format = logical(), stringsAsFactors = FALSE
    ),
    indent = data.frame(column = character(), rows = I(list()), n_spaces = integer(), stringsAsFactors = FALSE),
    fmt_missing = data.frame(column = character(), rows = I(list()), symbol = character(), stringsAsFactors = FALSE),
    fmt_fun = data.frame(column = character(), rows = I(list()), fmt_fun = I(list()), stringsAsFactors = FALSE),
    cols_merge = data.frame(column = character(), rows = I(list()), pattern = character(), stringsAsFactors = FALSE),
    post_fmt_fun = data.frame(column = character(), rows = I(list()), fmt_fun = I(list()), stringsAsFactors = FALSE),
    caption = NULL,
    horizontal_line_above = NULL
  )
}

# Build rows for a styling table. Vector arguments are recycled over `column`;
# `rows` and `fmt_fun` are stored as list columns.
styling_rows <- function(column, ...) {
  args <- list(...)
  n <- length(column)
  out <- data.frame(column = column, stringsAsFactors = FALSE)
  for (nm in names(args)) {
    val <- args[[nm]]
    if (nm %in% c("rows", "fmt_fun")) {
      out[[nm]] <- I(rep(list(val), n))
    } else {
      out[[nm]] <- rep_len(val, n)
    }
  }
  out
}

append_styling <- function(x, element, new_rows) {
  x$table_styling[[element]] <- rbind(x$table_styling[[element]], new_rows)
  rownames(x$table_styling[[element]]) <- NULL
  x
}

# Keep `table_styling$header` in sync with `table_body`: new columns are added
# hidden, styling for deleted columns is dropped.
update_table_styling <- function(x) {
  header <- x$table_styling$header
  deleted <- setdiff(header$column, names(x$table_body))
  if (length(deleted)) {
    for (element in names(x$table_styling)) {
      el <- x$table_styling[[element]]
      if (is.data.frame(el) && "column" %in% names(el)) {
        x$table_styling[[element]] <- el[!el$column %in% deleted, , drop = FALSE]
      }
    }
    header <- header[!header$column %in% deleted, , drop = FALSE]
  }
  added <- setdiff(names(x$table_body), header$column)
  if (length(added)) {
    # an all-NA row per column keeps any extra modify_stat_* columns a table
    # class has added (time and prob for survival tables)
    new_rows <- header[rep(NA_integer_, length(added)), , drop = FALSE]
    new_rows$column <- added
    new_rows$hide <- TRUE
    new_rows$align <- "center"
    new_rows$interpret_label <- "md"
    new_rows$label <- added
    header <- rbind(header, new_rows)
  }
  header <- header[match(names(x$table_body), header$column), , drop = FALSE]
  rownames(header) <- NULL
  x$table_styling$header <- header
  x
}

cols_to_show <- function(x) {
  header <- x$table_styling$header
  header$column[!header$hide]
}

# The group column of a stacked table renders as separator rows, not as a
# body column, so the label column keeps its role as the first column
# (bold_labels(), indentation).
first_unhidden_column <- function(x) {
  setdiff(cols_to_show(x), "groupname_col")[1]
}

# Variable metadata used to resolve the all_*() selectors against a table.
table_meta <- function(x) {
  body <- x$table_body
  vars <- unique(body$variable)
  meta <- data.frame(name = vars, stringsAsFactors = FALSE)
  idx <- match(vars, body$variable)
  if ("var_type" %in% names(body)) meta$var_type <- body$var_type[idx]
  if ("test_name" %in% names(body)) meta$test_name <- body$test_name[idx]
  if ("contrasts_type" %in% names(body)) meta$contrasts_type <- body$contrasts_type[idx]
  meta
}

#' Modify table body
#'
#' @description
#' For advanced manipulation of a table. Applies a function to
#' `x$table_body`, the data frame that is printed as the table, and keeps the
#' styling instructions in sync: styling for columns that disappear is
#' dropped, and new columns are added hidden. To show a new column, give it a
#' header with [modify_header()] or call [modify_column_unhide()].
#'
#' @param x (`ltsummary`)\cr An ltsummary object.
#' @param fun (`function`)\cr A function whose first argument is the
#'   `table_body` data frame and which returns a data frame.
#' @param ... Additional arguments passed to `fun`.
#'
#' @return An ltsummary object.
#' @family building blocks
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # add a column with the difference in median age, formatted and shown
#' medians <- tapply(trial$age, trial$trt, median, na.rm = TRUE)
#' trial |>
#'   tbl_summary(by = trt, include = c(age, marker), missing = "no") |>
#'   modify_table_body(function(body) {
#'     body$diff <- ifelse(body$variable == "age", medians[["Drug B"]] - medians[["Drug A"]], NA)
#'     body
#'   }) |>
#'   modify_header(diff = "**Difference in medians**") |>
#'   modify_fmt_fun(diff = label_style_number(digits = 1))
#'
#' # Example 2 ----------------------------------
#' # reorder the rows: the missing row first
#' trial |>
#'   tbl_summary(include = age) |>
#'   modify_table_body(function(body) body[c(2, 1), ])
modify_table_body <- function(x, fun, ...) {
  check_ltsummary(x)
  check_function(fun)
  body <- fun(x$table_body, ...)
  check_data_frame(body, arg = "fun(x$table_body)")
  x$table_body <- as.data.frame(body, stringsAsFactors = FALSE)
  update_table_styling(x)
}

#' Modify table styling
#'
#' @description
#' **This function is for developers.** It does little checking of its
#' arguments, by design. Most users should reach for the functions built on
#' it: [modify_header()], [modify_spanning_header()], [modify_column_hide()],
#' [modify_column_unhide()], [modify_footnote_header()],
#' [modify_footnote_body()], [modify_abbreviation()],
#' [modify_column_alignment()], [modify_fmt_fun()], [modify_indent()],
#' [modify_column_merge()], [modify_missing_symbol()], [modify_bold()] and
#' [modify_italic()].
#'
#' `modify_table_styling()` records styling instructions for one or more
#' columns by appending to the data frames of `x$table_styling`. The
#' [object definition article](https://tgerke.github.io/ltsummary/articles/ltsummary-definition.html)
#' describes them.
#'
#' @param x (`ltsummary`)\cr An ltsummary object.
#' @param columns ([selector][select_helpers])\cr Columns of `x$table_body`.
#' @param rows (predicate `expression`)\cr Expression selecting rows of
#'   `x$table_body`, e.g. `row_type == "label"`. Used for footnotes,
#'   formatting functions, missing symbols, indentation and text formatting.
#'   Default is `NULL`, which selects every row (or, for a footnote, places
#'   it in the column header). See the section below.
#' @param label (`character`)\cr Column header label(s), recycled over
#'   `columns`.
#' @param spanning_header (`string`)\cr Text of a spanning header.
#' @param hide (`scalar logical`)\cr Whether to hide the columns.
#' @param footnote (`string`)\cr Footnote text.
#' @param footnote_abbrev (`string`)\cr An abbreviation definition, e.g.
#'   `"CI = Confidence Interval"`.
#' @param align (`string`)\cr Column alignment, one of
#'   `c("left", "right", "center")`.
#' @param missing_symbol (`string`)\cr Text shown for missing values.
#' @param fmt_fun (`function`)\cr Function that formats the values in the
#'   selected columns and rows.
#' @param text_format,undo_text_format (`string`, `scalar logical`)\cr
#'   `text_format` is `"bold"` or `"italic"`; `undo_text_format = TRUE`
#'   removes the formatting instead of adding it.
#' @param indent (`integer`)\cr Number of spaces of indentation.
#' @param text_interpret (`string`)\cr How `label`, `spanning_header`,
#'   `footnote` and `footnote_abbrev` are interpreted: `"md"` (the default;
#'   the markdown subset `**bold**`, `_italic_` and line breaks), `"html"`
#'   (raw HTML) or `"none"` (verbatim).
#' @param cols_merge_pattern (`string`)\cr Glue-style pattern merging columns
#'   of `x$table_body`, e.g. `"{conf.low}, {conf.high}"`. The first column
#'   named in the pattern must be the single column passed in `columns`; the
#'   other columns are hidden.
#'
#' @section rows argument:
#' The `rows` argument is a predicate expression that selects the rows the
#' styling applies to. It is evaluated in `x$table_body`, so its column names
#' are available as variables, and it must give a logical vector. To style
#' the rows of the age variable pass `rows = variable == "age"`; to style the
#' variable label rows pass `rows = row_type == "label"`. A logical vector,
#' a vector of row numbers or a function of `table_body` are also accepted.
#'
#' Objects from the calling environment can be used in the expression, e.g.
#' `rows = variable == vars[1]`, as long as they do not share a name with a
#' column of `x$table_body`. The expression is stored, not its result, and
#' resolved when the table is printed, so it survives later changes to the
#' table such as [remove_row_type()].
#'
#' @section cols_merge_pattern argument:
#' Merging replaces the first column of the pattern with the merged text
#' after the formatting functions of every column have been applied, so a
#' numeric column becomes character once merged. The merge is recorded and
#' carried out at print time.
#'
#' @return An ltsummary object.
#' @family building blocks
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # bold the label rows of the statistic columns
#' trial |>
#'   tbl_summary(include = c(age, grade), by = trt) |>
#'   modify_table_styling(
#'     columns = all_stat_cols(),
#'     rows = row_type == "label",
#'     text_format = "bold"
#'   )
#'
#' # Example 2 ----------------------------------
#' # a header, an abbreviation and a footnote in one call
#' trial |>
#'   tbl_summary(include = age, by = trt) |>
#'   modify_table_styling(
#'     columns = all_stat_cols(),
#'     label = c("**A**", "**B**"),
#'     footnote = "Median (IQR)",
#'     footnote_abbrev = "IQR = Interquartile Range"
#'   )
modify_table_styling <- function(x,
                                 columns,
                                 rows = NULL,
                                 label = NULL,
                                 spanning_header = NULL,
                                 hide = NULL,
                                 footnote = NULL,
                                 footnote_abbrev = NULL,
                                 align = NULL,
                                 missing_symbol = NULL,
                                 fmt_fun = NULL,
                                 text_format = NULL,
                                 undo_text_format = NULL,
                                 indent = NULL,
                                 text_interpret = "md",
                                 cols_merge_pattern = NULL) {
  check_ltsummary(x)
  x <- update_table_styling(x)
  env <- parent.frame()
  columns <- eval_select(substitute(columns), x$table_styling$header$column, env = env,
                         meta = table_meta(x), arg = "columns")
  rows <- capture_rows(substitute(rows), env, x$table_body)
  .modify_table_styling(
    x, columns = columns, rows = rows, label = label, spanning_header = spanning_header,
    hide = hide, footnote = footnote, footnote_abbrev = footnote_abbrev, align = align,
    missing_symbol = missing_symbol, fmt_fun = fmt_fun, text_format = text_format,
    undo_text_format = undo_text_format, indent = indent, text_interpret = text_interpret,
    cols_merge_pattern = cols_merge_pattern
  )
}

# Standard-evaluation twin of modify_table_styling(): `columns` is a character
# vector and `rows` is NULL, a one-sided formula, a logical/integer vector or
# a function of table_body.
.modify_table_styling <- function(x,
                                  columns,
                                  rows = NULL,
                                  label = NULL,
                                  spanning_header = NULL,
                                  hide = NULL,
                                  footnote = NULL,
                                  footnote_abbrev = NULL,
                                  align = NULL,
                                  missing_symbol = NULL,
                                  fmt_fun = NULL,
                                  text_format = NULL,
                                  undo_text_format = NULL,
                                  indent = NULL,
                                  text_interpret = "md",
                                  cols_merge_pattern = NULL,
                                  level = 1L) {
  text_interpret <- match.arg(text_interpret, c("md", "html", "none"))
  if (!length(columns)) {
    return(x)
  }
  idx <- match(columns, x$table_styling$header$column)
  if (anyNA(idx)) {
    abort_missing_columns(columns[is.na(idx)], x$table_styling$header$column, "columns")
  }

  if (!is.null(label)) {
    check_character(label)
    x$table_styling$header$label[idx] <- rep_len(label, length(columns))
    x$table_styling$header$interpret_label[idx] <- text_interpret
  }
  if (!is.null(spanning_header)) {
    x <- append_styling(x, "spanning_header", styling_rows(
      columns, level = as.integer(level), spanning_header = spanning_header,
      text_interpret = text_interpret, remove = is.na(spanning_header)
    ))
  }
  if (!is.null(hide)) {
    check_scalar_logical(hide)
    x$table_styling$header$hide[idx] <- hide
  }
  if (!is.null(footnote)) {
    if (is.null(rows)) {
      x <- append_styling(x, "footnote_header", styling_rows(
        columns, footnote = footnote, text_interpret = text_interpret,
        replace = TRUE, remove = is.na(footnote)
      ))
    } else {
      x <- append_styling(x, "footnote_body", styling_rows(
        columns, rows = rows, footnote = footnote, text_interpret = text_interpret,
        replace = TRUE, remove = is.na(footnote)
      ))
    }
  }
  if (!is.null(footnote_abbrev)) {
    x <- append_styling(x, "abbreviation", styling_rows(
      columns, abbreviation = footnote_abbrev, text_interpret = text_interpret
    ))
  }
  if (!is.null(align)) {
    align <- match.arg(align, c("left", "right", "center"))
    x$table_styling$header$align[idx] <- align
  }
  if (!is.null(missing_symbol)) {
    check_string(missing_symbol)
    x <- append_styling(x, "fmt_missing", styling_rows(columns, rows = rows, symbol = missing_symbol))
  }
  if (!is.null(fmt_fun)) {
    check_function(fmt_fun)
    x <- append_styling(x, "fmt_fun", styling_rows(columns, rows = rows, fmt_fun = fmt_fun))
  }
  if (!is.null(text_format)) {
    text_format <- match.arg(text_format, c("bold", "italic"))
    x <- append_styling(x, "text_format", styling_rows(
      columns, rows = rows, format_type = text_format,
      undo_text_format = isTRUE(undo_text_format)
    ))
  }
  if (!is.null(indent)) {
    check_scalar_integerish(indent, min = 0)
    x <- append_styling(x, "indent", styling_rows(columns, rows = rows, n_spaces = as.integer(indent)))
  }
  if (!is.null(cols_merge_pattern)) {
    check_string(cols_merge_pattern)
    merged <- extract_braces(cols_merge_pattern)[[1]]
    if (!length(merged) || merged[1] != columns[1]) {
      abort(
        "The first column referenced in `cols_merge_pattern` must be the column ",
        "passed in `columns` (\"", columns[1], "\")."
      )
    }
    unknown <- setdiff(merged, x$table_styling$header$column)
    if (length(unknown)) {
      abort_missing_columns(unknown, x$table_styling$header$column, "cols_merge_pattern")
    }
    x <- append_styling(x, "cols_merge", styling_rows(columns[1], rows = rows, pattern = cols_merge_pattern))
    x$table_styling$header$hide[x$table_styling$header$column %in% merged[-1]] <- TRUE
  }
  x
}

# Record the call that produced the current state, as gtsummary does.
add_call <- function(x, name, call) {
  x$call_list[[name]] <- call
  x
}

#' @export
dim.ltsummary <- function(x) {
  dim(x$table_body)
}

#' @export
head.ltsummary <- function(x, n = 6L, ...) {
  modify_table_body(x, function(body) utils::head(body, n = n))
}

#' @export
tail.ltsummary <- function(x, n = 6L, ...) {
  modify_table_body(x, function(body) utils::tail(body, n = n))
}

# ---- Resolution of styling instructions -----------------------------------
# Converts row predicates to row numbers and applies gtsummary's precedence
# rules: per cell, the most recent instruction wins; footnotes honour
# `replace` and `remove`; everything for hidden columns is dropped.

# For a styling table with `column` and `rows`, return the same table with a
# `row_numbers` list column holding the cells each entry still owns after later
# entries have taken precedence. `group` names an extra column that partitions
# ownership (e.g. format_type).
resolve_cells <- function(df, table_body, visible = NULL, group = NULL) {
  if (!is.null(visible)) {
    df <- df[df$column %in% visible, , drop = FALSE]
  }
  n <- nrow(table_body)
  owners <- list()
  keys <- character(nrow(df))
  for (i in seq_len(nrow(df))) {
    rows <- which(resolve_rows(df$rows[[i]], table_body))
    keys[i] <- paste(df$column[i], if (!is.null(group)) df[[group]][i] else "", sep = "\r")
    owner <- owners[[keys[i]]] %||% integer(n)
    owner[rows] <- i
    owners[[keys[i]]] <- owner
  }
  row_numbers <- lapply(seq_len(nrow(df)), function(i) which(owners[[keys[i]]] == i))
  df$rows <- NULL
  df$row_numbers <- I(row_numbers)
  df <- df[lengths(row_numbers) > 0L, , drop = FALSE]
  rownames(df) <- NULL
  df
}

# Within each group, an entry followed by a later `replace` or `remove` entry
# is dropped, and so are `remove` entries themselves.
filter_replaced_or_removed <- function(df, keys) {
  if (!nrow(df)) {
    return(df)
  }
  key <- do.call(paste, c(unname(as.list(df[keys])), sep = "\r"))
  keep <- logical(nrow(df))
  for (k in unique(key)) {
    idx <- which(key == k)
    later <- rev(cumsum(rev(df$replace[idx] | df$remove[idx])))
    superseded <- c(later[-1], 0L) > 0L
    keep[idx] <- !superseded & !df$remove[idx]
  }
  df <- df[keep, , drop = FALSE]
  rownames(df) <- NULL
  df
}

finalize_styling <- function(x) {
  x <- update_table_styling(x)
  body <- x$table_body
  ts <- x$table_styling
  visible <- cols_to_show(x)
  out <- list()

  out$header <- ts$header[ts$header$column %in% visible, , drop = FALSE]

  tf <- resolve_cells(ts$text_format, body, visible, group = "format_type")
  out$text_format <- tf[!tf$undo_text_format, setdiff(names(tf), "undo_text_format"), drop = FALSE]

  ind <- resolve_cells(ts$indent, body, visible)
  out$indent <- ind[ind$n_spaces != 0L, , drop = FALSE]

  out$fmt_missing <- resolve_cells(ts$fmt_missing, body, visible)
  out$fmt_fun <- resolve_cells(ts$fmt_fun, body)
  out$post_fmt_fun <- resolve_cells(ts$post_fmt_fun, body)

  cm <- ts$cols_merge
  cm <- cm[!is.na(cm$pattern), , drop = FALSE]
  cm <- cm[!duplicated(cm$column, fromLast = TRUE), , drop = FALSE]
  out$cols_merge <- resolve_cells(cm, body)

  sh <- ts$spanning_header
  sh$remove <- sh$remove | is.na(sh$spanning_header)
  sh <- sh[!duplicated(sh[c("column", "level")], fromLast = TRUE), , drop = FALSE]
  sh <- sh[!sh$remove & sh$column %in% visible, , drop = FALSE]
  sh <- sh[order(sh$level), , drop = FALSE]
  if (nrow(sh) && !setequal(unique(sh$level), seq_len(max(sh$level)))) {
    abort(
      "Each spanning header level must be defined; level ",
      paste(setdiff(seq_len(max(sh$level)), unique(sh$level)), collapse = ", "),
      " is missing."
    )
  }
  rownames(sh) <- NULL
  out$spanning_header <- sh

  fh <- ts$footnote_header
  fh$remove <- fh$remove | is.na(fh$footnote)
  fh <- filter_replaced_or_removed(fh, "column")
  out$footnote_header <- fh[fh$column %in% visible, c("column", "footnote", "text_interpret"), drop = FALSE]

  fb <- ts$footnote_body
  fb$remove <- fb$remove | is.na(fb$footnote)
  if (nrow(fb)) {
    expanded <- lapply(seq_len(nrow(fb)), function(i) {
      rows <- which(resolve_rows(fb$rows[[i]], body))
      if (!length(rows)) return(NULL)
      data.frame(
        column = fb$column[i], row_numbers = rows, footnote = fb$footnote[i],
        text_interpret = fb$text_interpret[i], replace = fb$replace[i], remove = fb$remove[i],
        stringsAsFactors = FALSE
      )
    })
    # drop the entries whose predicate matched no rows before binding; with
    # only NULLs, rbind() would treat make.row.names as data
    expanded <- expanded[!vapply(expanded, is.null, logical(1))]
    fb <- if (length(expanded)) do.call(rbind, c(expanded, list(make.row.names = FALSE)))
  }
  if (is.null(fb) || !nrow(fb)) {
    fb <- data.frame(
      column = character(), row_numbers = integer(), footnote = character(),
      text_interpret = character(), stringsAsFactors = FALSE
    )
  } else {
    fb <- filter_replaced_or_removed(fb, c("column", "row_numbers"))
    fb <- fb[fb$column %in% visible, c("column", "row_numbers", "footnote", "text_interpret"), drop = FALSE]
  }
  rownames(fb) <- NULL
  out$footnote_body <- fb

  fs <- ts$footnote_spanning_header
  fs$remove <- fs$remove | is.na(fs$footnote)
  fs <- filter_replaced_or_removed(fs, c("column", "level"))
  out$footnote_spanning_header <- fs[fs$column %in% visible, c("column", "footnote", "level", "text_interpret"), drop = FALSE]

  merge_cols <- unlist(extract_braces(out$cols_merge$pattern), use.names = FALSE)
  ab <- ts$abbreviation
  ab <- ab[is.na(ab$column) | ab$column %in% c(visible, merge_cols), , drop = FALSE]
  ab <- ab[!duplicated(ab$abbreviation, fromLast = TRUE), , drop = FALSE]
  ab <- ab[order(ab$abbreviation), , drop = FALSE]
  rownames(ab) <- NULL
  out$abbreviation <- ab
  out$abbreviation_format <- ts$abbreviation_format

  sn <- ts$source_note[!ts$source_note$remove, , drop = FALSE]
  rownames(sn) <- NULL
  out$source_note <- sn
  out$caption <- ts$caption
  out$horizontal_line_above <- if (!is.null(ts$horizontal_line_above)) {
    which(resolve_rows(ts$horizontal_line_above, body))
  }
  out
}

# After columns are added, give every header row the table's total N so the
# `{N}` placeholder works in any header.
fill_header_stats <- function(x) {
  header <- x$table_styling$header
  for (col in c("modify_stat_N", "modify_stat_N_event")) {
    total <- header[[col]][!is.na(header[[col]])][1]
    if (!is.na(total)) {
      header[[col]][is.na(header[[col]])] <- total
    }
  }
  x$table_styling$header <- header
  x
}

# Move one column of a data frame next to another.
relocate_column <- function(body, column, after = NULL, before = NULL) {
  cols <- setdiff(names(body), column)
  pos <- if (!is.null(after)) match(after, cols) else match(before, cols) - 1L
  body[append(cols, column, after = pos)]
}

# Internal generics behind the public functions that dispatch on the
# "tbl_summary" class (decisions/0002, addendum). UseMethod() looks for a
# function with the generic's name to decide which namespace holds the
# methods, so these must exist even though the public functions call
# UseMethod() themselves.
lts_add_p <- function(x, ...) UseMethod("lts_add_p")
lts_add_overall <- function(x, ...) UseMethod("lts_add_overall")
lts_add_n <- function(x, ...) UseMethod("lts_add_n")
lts_add_stat_label <- function(x, ...) UseMethod("lts_add_stat_label")
lts_inline_text <- function(x, ...) UseMethod("lts_inline_text")
lts_add_nevent <- function(x, ...) UseMethod("lts_add_nevent")
lts_add_global_p <- function(x, ...) UseMethod("lts_add_global_p")
lts_add_difference <- function(x, ...) UseMethod("lts_add_difference")
lts_add_difference_row <- function(x, ...) UseMethod("lts_add_difference_row")
lts_add_ci <- function(x, ...) UseMethod("lts_add_ci")
lts_sort_hierarchical <- function(x, ...) UseMethod("lts_sort_hierarchical")
lts_filter_hierarchical <- function(x, ...) UseMethod("lts_filter_hierarchical")
