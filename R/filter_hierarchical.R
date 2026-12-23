#' Filter a hierarchical table
#'
#' @description
#' Keeps the rows of a [tbl_hierarchical()] or [tbl_hierarchical_count()]
#' table whose statistics satisfy an expression, e.g.
#' `filter_hierarchical(x, n > 5)`. The expression is evaluated once per row
#' of the target variable (`var`, by default the innermost one), where these
#' names are available:
#'
#' * `n`, `N`, `p`: the row's statistics, as vectors across the table's
#'   columns, so `n > 5` keeps rows where any column's count exceeds 5
#'   (`tbl_hierarchical_count()` tables only have `n`);
#' * the `by` variable's values under its own name, e.g. `n > 5 & trt == "B"`;
#' * `n_1`, `p_2`, ...: one column's statistic, by column position;
#' * `n_overall`, `N_overall`, `p_overall`: sums across the columns.
#'
#' A section whose rows are all removed loses its summary row too, unless
#' `keep_empty = TRUE`. Filtering on an outer variable removes failing
#' sections whole. The overall row always stays.
#'
#' @param x (`tbl_hierarchical`, `tbl_hierarchical_count`)\cr A hierarchical
#'   table.
#' @param filter (`expression`)\cr An unquoted filter expression.
#' @param var ([selector][select_helpers])\cr The hierarchy variable whose
#'   rows the expression tests. Default is the last `include` variable.
#' @param keep_empty (`scalar logical`)\cr Whether emptied sections keep
#'   their summary rows. Default is `FALSE`.
#' @param quiet (`scalar logical`)\cr Whether to suppress the message naming
#'   the column of each indexed statistic. Default is `FALSE`.
#' @param ... Not used.
#'
#' @return The table with the failing rows removed.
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
#' # keep the terms that two or more subjects of an arm report
#' filter_hierarchical(tbl, n > 1)
#'
#' # Example 2 ----------------------------------
#' # keep the terms that more than 40% of all subjects report
#' filter_hierarchical(tbl, p_overall > 0.4)
filter_hierarchical <- function(x, filter, var = NULL, keep_empty = FALSE, quiet = FALSE, ...) {
  check_ltsummary(x)
  UseMethod("lts_filter_hierarchical")
}

#' @exportS3Method
#' @noRd
lts_filter_hierarchical.tbl_hierarchical <- function(x, filter, var = NULL,
                                                     keep_empty = FALSE, quiet = FALSE, ...) {
  if (missing(filter)) {
    abort("The `filter` argument cannot be missing.")
  }
  filter_hierarchical_impl(x, substitute(filter), substitute(var), keep_empty, quiet,
                           env = parent.frame())
}

#' @exportS3Method
#' @noRd
lts_filter_hierarchical.tbl_hierarchical_count <- function(x, filter, var = NULL,
                                                           keep_empty = FALSE, quiet = FALSE, ...) {
  if (missing(filter)) {
    abort("The `filter` argument cannot be missing.")
  }
  filter_hierarchical_impl(x, substitute(filter), substitute(var), keep_empty, quiet,
                           env = parent.frame())
}

#' @exportS3Method
#' @noRd
lts_filter_hierarchical.default <- function(x, ...) {
  abort(
    "`filter_hierarchical()` is available for `tbl_hierarchical` and ",
    "`tbl_hierarchical_count` tables, not ", class_label(x), "."
  )
}

filter_hierarchical_impl <- function(x, filter_expr, var_expr, keep_empty, quiet, env) {
  check_scalar_logical(keep_empty)
  check_scalar_logical(quiet)
  if (!is.call(filter_expr) && !is.symbol(filter_expr)) {
    abort("The `filter` argument must be an expression.")
  }
  variables <- x$inputs$variables
  include <- x$inputs$include
  rates <- inherits(x, "tbl_hierarchical")
  var <- if (is.null(var_expr)) {
    include[length(include)]
  } else {
    v <- eval_select(var_expr, variables, env = env, meta = table_meta(x), arg = "var")
    if (length(v) != 1L) {
      abort("Only one variable can be selected as `var`.")
    }
    if (!v %in% include) {
      abort(
        "No statistics available for variable \"", v, "\". In order to filter on \"",
        v, "\" it must be specified in the `include` argument of `", class(x)[1], "()`."
      )
    }
    v
  }

  body <- x$table_body
  stats <- x$stats[[class(x)[1]]]
  own_cols <- x$df_by$by_col
  by <- x$inputs$by
  overall_key <- "..ard_hierarchical_overall.."
  gcols <- grep("^group[0-9]+(_level)?$", names(body), value = TRUE)
  body_key <- do.call(paste, c(body[c(gcols, "variable", "label")], list(sep = "\r")))
  stats_key <- do.call(paste, c(stats[c(gcols, "variable", "variable_level")], list(sep = "\r")))

  available <- if (rates) c("n", "N", "p") else "n"
  indexed <- as.vector(outer(c("n", "N", "p"), seq_along(own_cols), paste, sep = "_"))
  overall_names <- c("n_overall", "N_overall", "p_overall")
  used <- all.vars(filter_expr)
  bad <- used[used %in% c(setdiff(c("n", "N", "p"), available),
                          indexed[!sub("_.*", "", indexed) %in% available],
                          if (!rates) overall_names[-1])]
  if (length(bad)) {
    abort(
      "The expression provided as `filter` includes condition for statistic \"",
      sub("_.*", "", bad[1]), "\" which is not present in the table and does not ",
      "correspond to any of the `by` variable levels."
    )
  }

  target <- which(body$variable == var)
  drop <- rep(FALSE, nrow(body))
  for (i in target) {
    vals <- lapply(stats::setNames(nm = available), function(s) {
      vapply(own_cols, function(col) {
        sel <- stats_key == body_key[i] & stats$stat_name == s & stats$column == col
        if (any(sel)) stats$stat[sel][1] else NA_real_
      }, numeric(1), USE.NAMES = FALSE)
    })
    mask <- vals
    if (!is.null(by)) {
      mask[[by]] <- x$df_by$by_chr
    }
    for (j in seq_along(own_cols)) {
      for (s in available) {
        mask[[paste0(s, "_", j)]] <- vals[[s]][j]
      }
    }
    mask$n_overall <- sum(vals$n, na.rm = TRUE)
    if (rates) {
      mask$N_overall <- sum(vals$N, na.rm = TRUE)
      mask$p_overall <- sum(vals$n, na.rm = TRUE) / sum(vals$N, na.rm = TRUE)
    }
    res <- tryCatch(eval(filter_expr, mask, enclos = env), error = function(e) {
      abort("The `filter` expression could not be evaluated: ", conditionMessage(e))
    })
    if (!any(res %in% TRUE)) {
      drop[i] <- TRUE
    }
  }
  if (!quiet && !is.null(by) && any(used %in% indexed)) {
    inform(
      "When applying filters on specific levels of `by` variable \"", by, "\" ",
      paste0("xx_", seq_along(own_cols), " = \"", x$df_by$by_chr, "\"",
             collapse = " and "), "."
    )
  }

  # a failing row of an outer variable takes its whole section along
  depth_of <- match(body$variable, variables)
  k <- length(variables)
  var_depth <- match(var, variables)
  if (var_depth < k) {
    for (i in target[drop[target]]) {
      j <- i + 1L
      while (j <= nrow(body) && !is.na(depth_of[j]) && depth_of[j] > var_depth) {
        drop[j] <- TRUE
        j <- j + 1L
      }
    }
  }
  # sections that lost every child lose their heads, unless keep_empty
  if (!keep_empty) {
    for (d in rev(seq_len(k - 1L))) {
      heads <- which(depth_of == d & !drop)
      for (i in heads) {
        j <- i + 1L
        alive <- FALSE
        while (j <= nrow(body) && !is.na(depth_of[j]) && depth_of[j] > d) {
          if (!drop[j]) {
            alive <- TRUE
            break
          }
          j <- j + 1L
        }
        if (!alive) {
          drop[i] <- TRUE
        }
      }
    }
  }
  drop[body$variable == overall_key] <- FALSE
  x$table_body <- body[!drop, , drop = FALSE]
  rownames(x$table_body) <- NULL
  x$stats[[class(x)[1]]] <- stats[stats_key %in% body_key[!drop], , drop = FALSE]
  x
}
