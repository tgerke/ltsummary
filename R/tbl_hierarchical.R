#' Hierarchical table
#'
#' @description
#' `tbl_hierarchical()` and `tbl_hierarchical_count()` build nested summary
#' tables, e.g. adverse events by system organ class and preferred term.
#' `tbl_hierarchical()` reports subject rates: within each cell, `{n}` counts
#' the *distinct* values of `id` (a subject with two events of one term counts
#' once), `{N}` comes from `denominator`, and `{p}` is their ratio.
#' `tbl_hierarchical_count()` reports plain event counts: `{n}` counts rows,
#' and `denominator` only decorates the headers.
#'
#' Rows are ordered depth first, siblings by the byte order of their level
#' text; only observed combinations appear, and a combination observed in one
#' `by` column shows zero cells in the others. When the last hierarchy
#' variable of a rate table is an ordered factor and there are at least two
#' variables, each subject is tabulated once per section, at its highest
#' level; `tbl_hierarchical_count()` counts an ordered factor like an
#' unordered one (gtsummary errors there).
#'
#' @param data (`data.frame`)\cr A data frame with one row per event.
#' @param variables ([selector][select_helpers])\cr The hierarchy, outermost
#'   first, e.g. `variables = c(AESOC, AEDECOD)`.
#' @param id ([selector][select_helpers])\cr The column identifying the
#'   subjects, e.g. `id = USUBJID`. Rates count each subject once per cell.
#' @param denominator (`data.frame` or `integer`)\cr The denominators of the
#'   rates: a data frame with one row per subject (its rows per `by` level
#'   are the column denominators), or a single integer used for every column.
#'   Optional in `tbl_hierarchical_count()`, where it only fills the header
#'   statistics.
#' @param by ([selector][select_helpers])\cr A single column of `data`; one
#'   table column per level found in `data`. Default is `NULL`.
#' @param include ([selector][select_helpers])\cr The hierarchy variables
#'   that get summary rows. Default is `everything()`; the last variable is
#'   always included, and the levels of an excluded variable become plain
#'   label rows.
#' @param statistic ([formula-list][syntax])\cr The cell statistic per
#'   hierarchy variable. `tbl_hierarchical()` accepts `{n}`, `{N}` and `{p}`
#'   with default `"{n} ({p}%)"`; `tbl_hierarchical_count()` accepts `{n}`
#'   with default `"{n}"`. The overall row is addressed as
#'   `"..ard_hierarchical_overall.."`.
#' @param overall_row (`scalar logical`)\cr Whether to add a first row
#'   summarizing all events (`tbl_hierarchical_count()`) or the subjects with
#'   any event (`tbl_hierarchical()`). Default is `FALSE`.
#' @param label ([formula-list][syntax])\cr Variable labels, keyed by the
#'   hierarchy variables and `"..ard_hierarchical_overall.."`. The defaults
#'   are the `label` attributes or the column names, and
#'   `"Number of patients with event"` / `"Total number of events"` for the
#'   overall row.
#' @param digits ([formula-list][syntax])\cr How the statistics are rounded,
#'   as in [tbl_summary()] categorical variables.
#'
#' @return A table of class `c("tbl_hierarchical", "ltsummary")` or
#'   `c("tbl_hierarchical_count", "ltsummary")`.
#' @family hierarchical tables
#' @seealso [sort_hierarchical()], [filter_hierarchical()]; [add_overall()]
#'   works on both classes.
#' @export
#' @examples
#' ae <- data.frame(
#'   id = c(1L, 1L, 1L, 2L, 2L, 3L, 5L, 5L, 6L),
#'   trt = c("A", "A", "A", "A", "A", "A", "B", "B", "B"),
#'   soc = c("Nervous", "Nervous", "Gastro", "Nervous", "Gastro",
#'           "Gastro", "Nervous", "Gastro", "Gastro"),
#'   term = c("Headache", "Headache", "Nausea", "Dizziness", "Nausea",
#'            "Vomiting", "Headache", "Nausea", "Nausea")
#' )
#' enrolled <- data.frame(id = 1:8, trt = rep(c("A", "B"), each = 4))
#'
#' # Example 1 ----------------------------------
#' # subjects with events, by system organ class and preferred term
#' tbl_hierarchical(ae, variables = c(soc, term), by = trt,
#'                  denominator = enrolled, id = id, overall_row = TRUE)
#'
#' # Example 2 ----------------------------------
#' # event counts, no denominator
#' tbl_hierarchical_count(ae, variables = c(soc, term), by = trt)
tbl_hierarchical <- function(data, variables, id, denominator, by = NULL,
                             include = everything(),
                             statistic = everything() ~ "{n} ({p}%)",
                             overall_row = FALSE, label = NULL, digits = NULL) {
  check_data_frame(data)
  env <- parent.frame()
  if (missing(variables)) {
    abort("The `variables` argument cannot be missing.")
  }
  variables <- eval_select(substitute(variables), names(data), env = env, data = data, arg = "variables")
  if (missing(id)) {
    abort("The `id` argument cannot be missing.")
  }
  id <- eval_select(substitute(id), names(data), env = env, data = data, arg = "id")
  if (!length(id)) {
    abort("The `id` argument cannot be empty.")
  }
  if (missing(denominator)) {
    abort("The `denominator` argument cannot be missing.")
  }
  by <- eval_select(substitute(by), names(data), env = env, data = data, arg = "by")
  include <- eval_select(substitute(include), variables, env = env, arg = "include")
  tbl_hierarchical_impl(
    data = data, variables = variables, by = by, id = id, denominator = denominator,
    include = include, statistic = statistic, overall_row = overall_row,
    label = label, digits = digits, env = env, call = match.call(),
    calling_fun = "tbl_hierarchical"
  )
}

#' @rdname tbl_hierarchical
#' @export
tbl_hierarchical_count <- function(data, variables, denominator = NULL, by = NULL,
                                   include = everything(), overall_row = FALSE,
                                   statistic = everything() ~ "{n}", label = NULL,
                                   digits = NULL) {
  check_data_frame(data)
  env <- parent.frame()
  if (missing(variables)) {
    abort("The `variables` argument cannot be missing.")
  }
  variables <- eval_select(substitute(variables), names(data), env = env, data = data, arg = "variables")
  by <- eval_select(substitute(by), names(data), env = env, data = data, arg = "by")
  include <- eval_select(substitute(include), variables, env = env, arg = "include")
  tbl_hierarchical_impl(
    data = data, variables = variables, by = by, id = character(), denominator = denominator,
    include = include, statistic = statistic, overall_row = overall_row,
    label = label, digits = digits, env = env, call = match.call(),
    calling_fun = "tbl_hierarchical_count"
  )
}

# Standard-evaluation core shared with add_overall(): `variables`, `by`, `id`
# and `include` are character vectors. gtsummary computes these tables on its
# cards ARD stack; the engine below reproduces the observed output by direct
# counting (decisions/0020).
tbl_hierarchical_impl <- function(data, variables, by, id, denominator, include,
                                  statistic, overall_row, label, digits, env, call,
                                  calling_fun) {
  rates <- identical(calling_fun, "tbl_hierarchical")
  overall_key <- "..ard_hierarchical_overall.."
  data <- as.data.frame(data, stringsAsFactors = FALSE)
  if (!nrow(data) || !ncol(data)) {
    abort("The `data` argument must have at least one row and one column.")
  }
  if (!length(variables)) {
    abort("The `variables` argument must select at least one variable.")
  }
  if (overall_key %in% variables) {
    abort("The `variables` argument cannot include a column named \"", overall_key, "\".")
  }
  if (anyDuplicated(variables)) {
    abort("The `variables` argument cannot contain repeated variables.")
  }
  if (length(by) > 1L) {
    abort(
      "The `by` argument must be length 1 or empty. ",
      "Use `tbl_strata()` for more than one `by` variable."
    )
  }
  by <- if (length(by)) by else NULL
  check_scalar_logical(overall_row)
  integerish <- function(x) {
    is.numeric(x) && length(x) == 1L && !is.na(x) && x == trunc(x)
  }
  if (rates) {
    if (!is.data.frame(denominator) && !integerish(denominator)) {
      abort("The `denominator` argument must be a data frame or an integer.")
    }
  } else if (!is.null(denominator) && !is.data.frame(denominator) && !integerish(denominator)) {
    abort("The `denominator` argument must be empty, a data frame, or an integer.")
  }
  if (is.data.frame(denominator) && !is.null(by) &&
      !identical(class(data[[by]]), class(denominator[[by]]))) {
    abort(
      "The class of the \"", by, "\" column in the `data` data frame (<",
      paste(class(data[[by]]), collapse = "/"), ">) must match the class in the ",
      "`denominator` data frame (<", paste(class(denominator[[by]]), collapse = "/"), ">)."
    )
  }

  include <- variables[variables %in% union(include, variables[length(variables)])]
  keys <- c(include, overall_key)
  k <- length(variables)

  # rows with a missing hierarchy or by value belong to no cell
  na_cols <- c(by, variables)
  drop <- Reduce(`|`, lapply(na_cols, function(v) is.na(data[[v]])))
  if (any(drop)) {
    shown <- paste0("\"", na_cols, "\"", collapse = ", ")
    if (length(na_cols) > 1L) {
      shown <- sub(", (\"[^\"]+\")$", ", and \\1", shown)
    }
    inform(
      "Removing ", sum(drop), " row", if (sum(drop) > 1L) "s", " from `data` with ",
      "NA or NaN values in ", shown, " column", if (length(na_cols) > 1L) "s", "."
    )
    data <- data[!drop, , drop = FALSE]
  }
  is_ordered <- rates && k >= 2L && is.ordered(data[[variables[k]]])

  # `statistic` and `digits` are keyed by the include variables and the
  # overall row; `label` by every hierarchy variable and the overall row
  df_keys <- data[include]
  df_keys[[overall_key]] <- data[[include[1]]]
  meta_keys <- data.frame(name = keys, var_type = "categorical", stringsAsFactors = FALSE)
  statistic <- resolve_formula_list(statistic, keys, env, "statistic", meta = meta_keys, data = df_keys)
  statistic <- fill_formula_defaults(statistic, keys, if (rates) "{n} ({p}%)" else "{n}")
  allowed <- if (rates) c("n", "N", "p") else "n"
  for (v in keys) {
    ok <- is.character(statistic[[v]]) && length(statistic[[v]]) == 1L && !is.na(statistic[[v]])
    used <- if (ok) unique(unlist(extract_braces(statistic[[v]]))) else character(0)
    if (!ok || !length(used) || length(setdiff(used, allowed))) {
      abort(
        "Values passed in the `statistic` argument must be strings with glue ",
        "elements containing one or more of ",
        paste0("\"", allowed, "\"", collapse = ", "), "."
      )
    }
  }
  digits <- resolve_formula_list(digits, keys, env, "digits", meta = meta_keys, data = df_keys)
  digits <- assign_summary_digits(df_keys, statistic, rep_named(keys, list("categorical")), digits)
  digits <- lapply(digits, function(x) x[intersect(names(x), allowed)])

  df_all <- data[variables]
  df_all[[overall_key]] <- data[[include[1]]]
  if (overall_row) {
    attr(df_all[[overall_key]], "label") <-
      if (rates) "Number of patients with event" else "Total number of events"
  }
  label_keys <- c(variables, overall_key)
  meta_all <- data.frame(name = label_keys, var_type = "categorical", stringsAsFactors = FALSE)
  label <- resolve_formula_list(label, label_keys, env, "label", meta = meta_all, data = df_all)
  check_formula_list_values(label, "label", function(v) is.character(v) && length(v) == 1L && !is.na(v), "a string")
  label <- fill_formula_defaults(label, label_keys, function(v) attr(df_all[[v]], "label") %||% v)

  # table columns and their row sets
  by_levels <- NULL
  if (!is.null(by)) {
    by_fct <- as_factor_full(data[[by]])
    by_levels <- levels(by_fct)
  }
  stat_cols <- if (is.null(by)) "stat_0" else paste0("stat_", seq_along(by_levels))
  col_rows <- if (is.null(by)) {
    list(stat_0 = seq_len(nrow(data)))
  } else {
    stats::setNames(lapply(by_levels, function(l) which(by_fct == l)), stat_cols)
  }

  # cell denominators: a data frame counts its rows per by level, an integer
  # applies everywhere, and a count table without one has no {N} or {p}
  cell_N <- if (is.data.frame(denominator)) {
    if (is.null(by)) {
      stats::setNames(nrow(denominator), "stat_0")
    } else {
      stats::setNames(
        as.integer(table(factor(as.character(denominator[[by]]), levels = by_levels))),
        stat_cols
      )
    }
  } else if (!is.null(denominator)) {
    stats::setNames(rep(as.integer(denominator), length(stat_cols)), stat_cols)
  } else {
    stats::setNames(rep(NA_integer_, length(stat_cols)), stat_cols)
  }

  # header statistics come only from a data-frame denominator, except the
  # single-column N of an integer denominator (observed in gtsummary 2.5.1)
  if (is.null(by)) {
    N_hdr <- if (is.data.frame(denominator)) {
      nrow(denominator)
    } else if (!is.null(denominator)) {
      as.integer(denominator)
    } else {
      NA_integer_
    }
    df_by <- data.frame(
      by = NA_character_, by_col = "stat_0", by_chr = NA_character_,
      n = N_hdr, N = N_hdr, p = if (is.na(N_hdr)) NA_real_ else 1,
      stringsAsFactors = FALSE
    )
  } else {
    if (is.data.frame(denominator)) {
      N_hdr <- nrow(denominator)
      n_hdr <- as.integer(table(factor(as.character(denominator[[by]]), levels = by_levels)))
      p_hdr <- n_hdr / N_hdr
    } else {
      N_hdr <- NA_integer_
      n_hdr <- rep(NA_integer_, length(by_levels))
      p_hdr <- rep(NA_real_, length(by_levels))
    }
    df_by <- data.frame(
      by = by, by_col = stat_cols, by_chr = by_levels,
      n = n_hdr, N = rep(N_hdr, length(by_levels)), p = p_hdr,
      stringsAsFactors = FALSE
    )
  }

  id_key <- if (rates) do.call(paste, c(data[id], list(sep = "\r")))
  count_cell <- function(rows, col) {
    rr <- intersect(rows, col_rows[[col]])
    if (rates) length(unique(id_key[rr])) else length(rr)
  }

  group_cols <- if (k >= 2L) paste0("group", seq_len(k - 1L)) else character(0)
  body_rows <- list()
  stat_rows <- list()
  empty_groups <- if (length(group_cols)) {
    stats::setNames(
      rep(list(NA_character_), 2L * length(group_cols)),
      as.vector(rbind(group_cols, paste0(group_cols, "_level")))
    )
  } else {
    list()
  }
  path_groups <- function(path_vars, path_lvls) {
    g <- empty_groups
    n_show <- min(length(path_vars), k - 1L)
    for (j in seq_len(n_show)) {
      g[[group_cols[j]]] <- path_vars[j]
      g[[paste0(group_cols[j], "_level")]] <- path_lvls[j]
    }
    g
  }
  add_body_row <- function(row_type, groups, var_label, variable, lab, cells) {
    body_rows[[length(body_rows) + 1L]] <<- c(
      list(row_type = row_type), groups,
      list(var_label = var_label, variable = variable, label = lab),
      stats::setNames(as.list(cells), stat_cols)
    )
  }
  add_stat_rows <- function(groups, variable, variable_level, n_by_col) {
    for (col in stat_cols) {
      n <- n_by_col[[col]]
      N <- cell_N[[col]]
      vals <- list(n = n)
      if (rates) {
        vals$N <- N
        vals$p <- n / N
      }
      for (nm in names(vals)) {
        stat_rows[[length(stat_rows) + 1L]] <<- c(
          groups,
          list(variable = variable, variable_level = variable_level, column = col,
               stat_name = nm, stat = as.numeric(vals[[nm]]),
               stat_fmt = format_stat(vals[[nm]], digits[[variable]][[nm]]))
        )
      }
    }
  }
  fmt_cells <- function(v_key, n_by_col) {
    vapply(stat_cols, function(col) {
      n <- n_by_col[[col]]
      vals <- list(n = format_stat(n, digits[[v_key]]$n))
      if (rates) {
        vals$N <- format_stat(cell_N[[col]], digits[[v_key]]$N)
        vals$p <- format_stat(n / cell_N[[col]], digits[[v_key]]$p)
      }
      sub_braces(statistic[[v_key]], vals)
    }, character(1), USE.NAMES = FALSE)
  }

  if (overall_row) {
    n_over <- lapply(stats::setNames(nm = stat_cols), function(col) {
      count_cell(seq_len(nrow(data)), col)
    })
    groups <- empty_groups
    if (length(group_cols)) {
      groups[[group_cols[1]]] <- overall_key
    }
    add_body_row("level", groups, NA_character_, overall_key, label[[overall_key]],
                 fmt_cells(overall_key, n_over))
    add_stat_rows(empty_groups, overall_key, NA_character_, n_over)
  }

  walk_level <- function(depth, rows, path_vars, path_lvls) {
    v <- variables[depth]
    if (depth == k && is_ordered) {
      # each subject tabulates once per section, at its highest level
      fct <- data[[v]]
      lvls <- levels(fct)
      n_by_lvl <- lapply(stats::setNames(nm = stat_cols), function(col) {
        rr <- intersect(rows, col_rows[[col]])
        if (!length(rr)) {
          return(stats::setNames(rep(0L, length(lvls)), lvls))
        }
        max_code <- tapply(as.integer(fct[rr]), id_key[rr], max)
        tab <- table(factor(lvls[max_code], levels = lvls))
        stats::setNames(as.integer(tab), lvls)
      })
      keep <- lvls[vapply(lvls, function(l) {
        sum(vapply(n_by_lvl, function(x) x[[l]], integer(1))) > 0L
      }, logical(1))]
      # with only the last variable in `include`, rows keep the factor order;
      # otherwise they are resorted by their text (both observed)
      if (length(setdiff(include, v))) {
        keep <- sort(keep, method = "radix")
      }
      for (lvl in keep) {
        n_col <- lapply(n_by_lvl, function(x) x[[lvl]])
        groups <- path_groups(path_vars, path_lvls)
        add_body_row("level", groups, NA_character_, v, lvl, fmt_cells(v, n_col))
        add_stat_rows(groups, v, lvl, n_col)
      }
      return(invisible())
    }
    obs <- sort(unique(as.character(data[[v]][rows])), method = "radix")
    for (lvl in obs) {
      sub_rows <- rows[as.character(data[[v]][rows]) == lvl]
      groups <- path_groups(c(path_vars, v), c(path_lvls, lvl))
      if (v %in% include) {
        n_col <- lapply(stats::setNames(nm = stat_cols), function(col) count_cell(sub_rows, col))
        add_body_row("level", groups, NA_character_, v, lvl, fmt_cells(v, n_col))
        add_stat_rows(groups, v, lvl, n_col)
      } else {
        add_body_row("label", groups, lvl, v, lvl, rep(NA_character_, length(stat_cols)))
      }
      if (depth < k) {
        walk_level(depth + 1L, sub_rows, c(path_vars, v), c(path_lvls, lvl))
      }
    }
  }
  walk_level(1L, seq_len(nrow(data)), character(0), character(0))

  table_body <- do.call(rbind, lapply(body_rows, function(r) {
    as.data.frame(r, stringsAsFactors = FALSE, check.names = FALSE)
  }))
  rownames(table_body) <- NULL
  stats_df <- do.call(rbind, lapply(stat_rows, function(r) {
    as.data.frame(r, stringsAsFactors = FALSE, check.names = FALSE)
  }))
  rownames(stats_df) <- NULL

  inputs <- list(
    data = data, variables = variables, by = by, denominator = denominator,
    include = include, statistic = statistic, overall_row = overall_row,
    label = label, digits = digits
  )
  if (rates) {
    inputs$id <- id
  }
  x <- new_ltsummary(
    table_body,
    stats = stats::setNames(list(stats_df), calling_fun),
    df_by = df_by,
    inputs = inputs,
    call_list = stats::setNames(list(call), calling_fun),
    class = calling_fun
  )

  # the indent uses no-break spaces, as upstream: markdown collapses plain ones
  hierarchy_header <- paste(vapply(seq_len(k), function(i) {
    paste0(strrep("\u00a0", 4L * (i - 1L)), "**", label[[variables[i]]], "**", if (i < k) "  ")
  }, character(1)), collapse = "\n")
  x <- .modify_table_styling(x, "label", label = hierarchy_header, hide = FALSE)
  x <- .modify_table_styling(x, stat_cols, hide = FALSE)
  x <- .modify_table_styling(
    x, "label", rows = rows_predicate(quote(row_type %in% c("level", "missing"))), indent = 4L
  )
  for (i in seq_len(k)) {
    x <- .modify_table_styling(
      x, "label", rows = rows_predicate(bquote(variable == .(variables[i]))),
      indent = as.integer(4L * (i - 1L))
    )
  }
  if (overall_row) {
    x <- .modify_table_styling(
      x, "label", rows = rows_predicate(bquote(variable == .(overall_key))), indent = 0L
    )
  }
  notes <- unique(vapply(include, function(v) {
    tmpl <- gsub("\\{(p)\\}%", "{\\1}", statistic[[v]])
    sub_braces(tmpl, template_stat_labels(tmpl))
  }, character(1), USE.NAMES = FALSE))
  x <- .modify_table_styling(x, stat_cols, footnote = paste(notes, collapse = "; "))

  x <- set_header_stats(x, df_by, by)
  header <- x$table_styling$header
  template <- if (is.null(by)) {
    if (!is.na(df_by$N[1])) {
      theme_element("tbl_hierarchical-str:header-noby", "**N = {style_number(N)}**")
    } else {
      theme_element("tbl_hierarchical-str:header-noby-noN", "**Overall**")
    }
  } else if (!all(is.na(df_by$n))) {
    theme_element("tbl_hierarchical-str:header-withby", "**{level}**  \nN = {style_number(n)}")
  } else {
    theme_element("tbl_hierarchical-str:header-withby-noN", "**{level}**")
  }
  labels <- vapply(stat_cols, function(col) {
    i <- match(col, header$column)
    glue_lite(template, list(
      N = header$modify_stat_N[i], n = header$modify_stat_n[i],
      p = header$modify_stat_p[i], level = header$modify_stat_level[i]
    ), env = environment())
  }, character(1), USE.NAMES = FALSE)
  x <- .modify_table_styling(x, stat_cols, label = labels)
  do.call(theme_element(paste0(calling_fun, "-fn:addnl-fn-to-run"), identity), list(x))
}
