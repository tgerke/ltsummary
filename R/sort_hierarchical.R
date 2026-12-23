#' Sort a hierarchical table
#'
#' Reorders the sections of a [tbl_hierarchical()] or
#' [tbl_hierarchical_count()] table. `"descending"` (the default) orders the
#' rows of each hierarchy variable by the sum of their counts across the
#' table's columns, highest first, with ties keeping their order;
#' `"alphanumeric"` restores the byte order of the level text. The overall
#' row stays first, and each summary row stays above its section.
#'
#' Sorting a variable outside `include` descending has no stored counts to
#' sum, so its sections are ordered by the summed rates of the first included
#' variable below it, with a message: subjects counted once in each child
#' rate can overlap, so the sum may exceed the section's true rate.
#'
#' @param x (`tbl_hierarchical`, `tbl_hierarchical_count`)\cr A hierarchical
#'   table.
#' @param sort ([formula-list][syntax])\cr `"descending"` (the default) or
#'   `"alphanumeric"`, keyed by the hierarchy variables; a single string
#'   applies to all of them.
#' @param by_level (`scalar`)\cr One level of the table's `by` variable, e.g.
#'   `by_level = "Placebo"`: `"descending"` then ranks the rows by the counts in
#'   that level's column alone. Default is `NULL`, the sum over the `by`
#'   levels. It has no effect on `"alphanumeric"`, and errors when the table
#'   has no `by` variable.
#' @param ... Not used.
#'
#' @return The table with its rows reordered.
#' @family hierarchical tables
#' @export
#' @examples
#' ae <- data.frame(
#'   id = c(1, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6),
#'   trt = rep(c("A", "B"), times = c(7, 4)),
#'   soc = c("Nervous", "Gastro", "Nervous", "Gastro", "Nervous", "Nervous",
#'           "Nervous", "Nervous", "Gastro", "Gastro", "Gastro"),
#'   term = c("Headache", "Nausea", "Headache", "Nausea", "Headache",
#'            "Dizziness", "Headache", "Headache", "Vomiting", "Vomiting",
#'            "Nausea")
#' )
#' enrolled <- data.frame(id = 1:8, trt = rep(c("A", "B"), each = 4))
#' tbl <- tbl_hierarchical(ae, variables = c(soc, term), by = trt,
#'                         denominator = enrolled, id = id)
#'
#' # Example 1 ----------------------------------
#' # most frequent first, counting both arms
#' sort_hierarchical(tbl)
#'
#' # Example 2 ----------------------------------
#' # order by the counts of one arm: Gastro and Vomiting move up
#' sort_hierarchical(tbl, by_level = "B")
sort_hierarchical <- function(x, sort = everything() ~ "descending", by_level = NULL, ...) {
  check_ltsummary(x)
  UseMethod("lts_sort_hierarchical")
}

#' @exportS3Method
#' @noRd
lts_sort_hierarchical.tbl_hierarchical <- function(x, sort = everything() ~ "descending", by_level = NULL, ...) {
  sort_hierarchical_impl(x, sort, by_level, env = parent.frame())
}

#' @exportS3Method
#' @noRd
lts_sort_hierarchical.tbl_hierarchical_count <- function(x, sort = everything() ~ "descending", by_level = NULL, ...) {
  sort_hierarchical_impl(x, sort, by_level, env = parent.frame())
}

#' @exportS3Method
#' @noRd
lts_sort_hierarchical.default <- function(x, ...) {
  abort(
    "`sort_hierarchical()` is available for `tbl_hierarchical` and ",
    "`tbl_hierarchical_count` tables, not ", class_label(x), "."
  )
}

sort_hierarchical_impl <- function(x, sort, by_level, env) {
  variables <- x$inputs$variables
  include <- x$inputs$include
  rates <- inherits(x, "tbl_hierarchical")
  if (is.character(sort) && length(sort) == 1L) {
    sort <- stats::as.formula(paste0("~\"", sort, "\""))
  }
  meta <- data.frame(name = variables, var_type = "categorical", stringsAsFactors = FALSE)
  sort <- resolve_formula_list(sort, variables, env, "sort", meta = meta,
                               data = x$inputs$data[variables])
  sort <- fill_formula_defaults(sort, variables, "descending")
  ok <- vapply(sort, function(s) {
    is.character(s) && length(s) == 1L && s %in% c("descending", "alphanumeric")
  }, logical(1))
  if (!all(ok)) {
    abort("Sorting type must be either \"descending\" or \"alphanumeric\" for all variables.")
  }

  body <- x$table_body
  stats <- x$stats[[class(x)[1]]]
  own_cols <- x$df_by$by_col
  if (!is.null(by_level)) {
    if (is.null(x$inputs$by)) {
      abort("The `by_level` argument cannot be used because `x` has no `by` variable.")
    }
    if (length(by_level) != 1L || is.na(by_level)) {
      abort("The `by_level` argument must be a single level of the `by` variable.")
    }
    idx <- match(as.character(by_level), x$df_by$by_chr)
    if (is.na(idx)) {
      abort(
        "The `by_level` argument must be one of ",
        paste0("\"", x$df_by$by_chr, "\"", collapse = ", "), ", not \"", by_level, "\"."
      )
    }
    own_cols <- own_cols[idx]
  }
  overall_key <- "..ard_hierarchical_overall.."
  gcols <- grep("^group[0-9]+(_level)?$", names(body), value = TRUE)
  body_key <- do.call(paste, c(body[c(gcols, "variable", "label")], list(sep = "\r")))
  stats_key <- do.call(paste, c(stats[c(gcols, "variable", "variable_level")], list(sep = "\r")))

  row_sum <- function(i, stat_name) {
    sel <- stats_key == body_key[i] & stats$stat_name == stat_name & stats$column %in% own_cols
    sum(stats$stat[sel], na.rm = TRUE)
  }
  estimated <- character(0)
  perm <- function(rows, depth) {
    if (!length(rows) || depth > length(variables)) {
      return(rows)
    }
    v <- variables[depth]
    starts <- rows[body$variable[rows] == v]
    if (!length(starts)) {
      return(rows)
    }
    ends <- c(starts[-1] - 1L, rows[length(rows)])
    blocks <- Map(seq, starts, ends)
    ord <- if (identical(sort[[v]], "alphanumeric")) {
      order(body$label[starts], method = "radix")
    } else if (v %in% include) {
      stat_name <- if ("n" %in% unlist(extract_braces(x$inputs$statistic[[v]]))) "n" else "p"
      order(-vapply(starts, row_sum, numeric(1), stat_name = stat_name))
    } else {
      # no stored counts: order by the summed rates of the first included
      # variable below this one
      child <- include[match(include, variables) > depth][1]
      if (rates) estimated <<- unique(c(estimated, paste(v, child, sep = "\r")))
      sums <- vapply(blocks, function(b) {
        heads <- b[body$variable[b] == child]
        sum(vapply(heads, row_sum, numeric(1), stat_name = "n"))
      }, numeric(1))
      order(-sums)
    }
    unlist(lapply(blocks[ord], function(b) {
      c(b[1], if (length(b) > 1L) perm(b[-1], depth + 1L))
    }), use.names = FALSE)
  }
  overall_rows <- which(body$variable == overall_key)
  rest <- setdiff(seq_len(nrow(body)), overall_rows)
  new_order <- c(overall_rows, perm(rest, 1L))
  for (pair in estimated) {
    parts <- strsplit(pair, "\r", fixed = TRUE)[[1]]
    counted <- paste0("\"", c(x$inputs$id, variables), "\"", collapse = ", ")
    counted <- sub(", (\"[^\"]+\")$", ", and \\1", counted)
    inform(
      "The rates for \"", parts[1], "\" have been estimated by summing the \"",
      parts[2], "\" rates. Due to unique counting of values within ", counted,
      ", the summed rates may not reflect the true rates. See the `Details` ",
      "section of `sort_hierarchical()` for an alternative method that uses ",
      "true rates."
    )
  }
  x$table_body <- body[new_order, , drop = FALSE]
  rownames(x$table_body) <- NULL
  x
}
