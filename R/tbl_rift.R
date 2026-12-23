#' Results table from a design
#'
#' @description
#' Builds a results table in the manner of the rifttable package: a `design`
#' data frame names one estimand per row (counts, risks, rates, means,
#' survival, and model-based ratios and differences), and the table shows
#' each estimand for every level of an exposure, so that the descriptive
#' data and the comparative estimates sit in one table, as Rothman (2017)
#' asks. The `design` vocabulary is rifttable's: a design written for
#' `rifttable::rifttable()` builds the same table here, computed in base R
#' (plus survival for the event-time rows), and the result is an ltsummary
#' table, so `modify_header()`, `bold_labels()`, [inline_text()] and
#' [as_lt()] apply. See [tbl_rift_design] for every column of the design and
#' every `type`, and the
#' [tbl_rift() tutorial](https://tgerke.github.io/ltsummary/articles/tbl_rift.html).
#'
#' @param design (`data.frame`)\cr One row per table row, with at least a
#'   `type` column; the other columns are described in [tbl_rift_design].
#' @param data (`data.frame`)\cr The data the design refers to.
#' @param id (`string`)\cr Reserved for clustered observations; only `""`
#'   (the default) is supported in this version.
#' @param layout (`string`)\cr Only `"rows"` (the design as rows, the
#'   exposure levels as columns) is supported in this version.
#' @param factor (`scalar numeric`)\cr Rates are reported per this much
#'   person-time. Default is `1000`.
#' @param risk_percent (`scalar logical`)\cr Whether risks, cumulative
#'   incidences, survival probabilities and their differences are shown as
#'   percentages. Default is `FALSE`.
#' @param risk_digits,diff_digits,ratio_digits,rate_digits (`integer`)\cr
#'   Decimal places of risks (default `2`, or `0` with `risk_percent`), of
#'   means and differences (`2`), of ratios (`2`) and of rates (`1`). A
#'   `digits` column of the design overrides them row by row.
#' @param ratio_digits_decrease (named `numeric`)\cr Fewer decimals for large
#'   ratios: by default one fewer at or above `2.995` and two fewer at or
#'   above `9.95`, so ratios read `1.23`, `3.5` and `12`. `NULL` keeps
#'   `ratio_digits` everywhere.
#' @param to (`string`)\cr The separator between confidence limits and
#'   between the bounds of a range. Default is the `pkgwide-str:ci.sep` theme
#'   element, `", "` unless a theme sets it. A `to` column of the design
#'   overrides it.
#' @param reference (`string`)\cr The text after the null value in the cell
#'   of the reference level. Default is `"(reference)"`, giving
#'   `"1 (reference)"` for ratios and `"0 (reference)"` for differences.
#' @param type2_layout (`string`)\cr Reserved for a second estimand per row
#'   (`type2`), not supported in this version.
#' @param overall (`scalar logical`)\cr Whether a first column shows the
#'   descriptive estimands over all exposure levels. Default is `FALSE`;
#'   [add_overall()] adds the column later.
#' @param exposure_levels (`string`)\cr Which levels of the exposure become
#'   columns: `"noempty"` (the default), the levels present in the data plus a
#'   column for missing values when there are any; `"nona"`, the same without
#'   the missing values; or `"all"`, every level of the factor.
#' @param conf.level (`scalar numeric`)\cr The confidence level of every
#'   interval. Default is `0.95`. A `ci` column of the design overrides it
#'   row by row.
#'
#' @return A table of class `c("tbl_rift", "ltsummary")`. The body has one
#'   row per design row, with the level rows (labels starting with two
#'   spaces) indented, one column per exposure level (`stat_1`, `stat_2`,
#'   ...), `stat_0` for the overall column and `trend` for the slope column.
#'   The numbers behind every cell are in `x$stats$tbl_rift`, and
#'   [inline_text()] reads them: `inline_text(x, variable = "Risk ratio",
#'   column = "Drug B", pattern = "{estimate} ({conf.low}, {conf.high})")`.
#'
#' @section Differences from rifttable:
#' Numbers are rounded half away from zero with the theme's decimal and big
#' marks. A continuous exposure is an error rather than a warning. The
#' reference level's mean interval is the normal interval, as in rifttable,
#' where [add_ci()] uses the t interval. Models that do not converge, or
#' cannot be fit, show `"--"` and the message is reported once after the
#' table is built. Custom `estimate_*()` functions, `type2`,
#' `layout = "cols"`, `weights` and `id` are not available in this version.
#'
#' @references
#' Rothman KJ. The growing rift between epidemiologists and their data.
#' Eur J Epidemiol 2017;32:863-5.
#'
#' Stopsack KH. rifttable: Results tables to bridge the rift between
#' epidemiologists and their data. R package,
#' \url{https://stopsack.github.io/rifttable/}.
#'
#' @family results tables
#' @family table builders
#' @seealso [tbl_rift_design] for the design vocabulary; [rift_risk],
#'   [rift_survival] and [rift_rate()] for the estimators on their own.
#' @export
#' @examples
#' # Example 1 ----------------------------------
#' # tumor response by treatment: the counts, the risk, and two contrasts;
#' # `na_rm` leaves out the patients whose response is missing
#' design <- data.frame(
#'   label = c("Responders/N", "Risk (95% CI)",
#'             "Risk ratio (95% CI)", "Risk difference (95% CI)"),
#'   type = c("outcomes/total", "risk (ci)", "rr", "rd"),
#'   exposure = "trt",
#'   outcome = "response",
#'   na_rm = TRUE
#' )
#' tbl_rift(design, trial, risk_percent = TRUE)
#'
#' # Example 2 ----------------------------------
#' # a design with section headers, indented rows, an effect modifier and a
#' # joint model, in rifttable's own notation
#' design2 <- data.frame(
#'   label = c("**All patients**", "  Deaths/N", "  Rate per 100 months (95% CI)",
#'             "  Hazard ratio (95% CI)", "  Age-adjusted HR (95% CI)", "",
#'             "**Grade I**", "  Deaths/N", "  Hazard ratio (95% CI)",
#'             "**Joint model**", "  Grade I", "  Grade II"),
#'   type = c("", "events/total", "rate (ci)", "hr", "hr", "",
#'            "", "events/total", "hr", "", "hr_joint", "hr_joint"),
#'   confounders = c("", "", "", "", "+ age", "", "", "", "", "", "", ""),
#'   effect_modifier = c(NA, NA, NA, NA, NA, NA,
#'                       "grade", "grade", "grade", NA, "grade", "grade"),
#'   stratum = c(NA, NA, NA, NA, NA, NA, "I", "I", "I", NA, "I", "II")
#' )
#' design2$exposure <- "trt"
#' design2$time <- "ttdeath"
#' design2$event <- "death"
#' if (requireNamespace("survival", quietly = TRUE)) {
#'   tbl_rift(design2, trial, factor = 100) |>
#'     add_overall()
#' }
#'
#' # Example 3 ----------------------------------
#' # a continuous outcome with a per-unit trend and a time point for survival
#' trial$grade_number <- as.integer(trial$grade)
#' design3 <- data.frame(
#'   label = c("Mean age (SD)", "Difference in age (95% CI)",
#'             "12-month survival (95% CI)", "Difference in 12-month survival"),
#'   type = c("mean (sd)", "diff", "surv (ci)", "survdiff"),
#'   outcome = c("age", "age", NA, NA),
#'   time = c(NA, NA, "ttdeath", "ttdeath"),
#'   event = c(NA, NA, "death", "death"),
#'   timepoint = c(NA, NA, 12, 12),
#'   trend = c(NA, "grade_number", NA, NA),
#'   exposure = "grade",
#'   digits = c(1, 1, 2, 2),
#'   na_rm = TRUE
#' )
#' if (requireNamespace("survival", quietly = TRUE)) {
#'   tbl_rift(design3, trial) |>
#'     modify_header(trend = "**Per grade**")
#' }
tbl_rift <- function(design,
                     data,
                     id = "",
                     layout = c("rows", "cols"),
                     factor = 1000,
                     risk_percent = FALSE,
                     risk_digits = if (risk_percent) 0 else 2,
                     diff_digits = 2,
                     ratio_digits = 2,
                     ratio_digits_decrease = c("2.995" = -1, "9.95" = -2),
                     rate_digits = 1,
                     to = NULL,
                     reference = "(reference)",
                     type2_layout = c("rows", "columns"),
                     overall = FALSE,
                     exposure_levels = c("noempty", "nona", "all"),
                     conf.level = 0.95) {
  call <- match.call()
  env <- parent.frame()
  # `factor` masks the base function inside this body
  rate_factor <- factor
  if (missing(design)) {
    abort("The `design` argument cannot be missing.")
  }
  if (missing(data)) {
    abort("The `data` argument cannot be missing.")
  }
  check_data_frame(data)
  check_string(id)
  if (nzchar(id)) {
    abort("The `id` argument (clustered observations) is not supported in ltsummary 0.10.0.")
  }
  layout <- arg_match(layout, c("rows", "cols"))
  if (layout == "cols") {
    abort("`layout = \"cols\"` is not supported in ltsummary 0.10.0.")
  }
  type2_layout <- arg_match(type2_layout, c("rows", "columns"))
  if (!is.numeric(rate_factor) || length(rate_factor) != 1L || is.na(rate_factor) || rate_factor <= 0) {
    abort("The `factor` argument must be a positive number.")
  }
  check_scalar_logical(risk_percent)
  check_scalar_logical(overall)
  check_scalar_integerish(risk_digits, min = 0)
  check_scalar_integerish(diff_digits, min = 0)
  check_scalar_integerish(ratio_digits, min = 0)
  check_scalar_integerish(rate_digits, min = 0)
  check_ratio_digits_decrease(ratio_digits_decrease)
  to <- to %||% theme_element("pkgwide-str:ci.sep", ", ")
  check_string(to)
  check_string(reference)
  exposure_levels <- arg_match(exposure_levels, c("noempty", "nona", "all"))
  check_conf_level(conf.level)

  global <- list(
    factor = rate_factor, risk_percent = risk_percent, risk_digits = risk_digits,
    diff_digits = diff_digits, ratio_digits = ratio_digits,
    ratio_digits_decrease = ratio_digits_decrease, rate_digits = rate_digits, to = to,
    reference = translate_string(reference), conf.level = conf.level
  )
  x <- tbl_rift_impl(design, data, global, overall, exposure_levels, env)
  x$inputs <- c(x$inputs, list(
    id = id, layout = layout, factor = rate_factor, risk_percent = risk_percent,
    risk_digits = risk_digits, diff_digits = diff_digits, ratio_digits = ratio_digits,
    ratio_digits_decrease = ratio_digits_decrease, rate_digits = rate_digits, to = to,
    reference = reference, type2_layout = type2_layout, overall = overall,
    exposure_levels = exposure_levels, conf.level = conf.level
  ))
  x$call_list <- list(tbl_rift = call)
  x
}

# Standard-evaluation core, shared with add_overall(): `global` carries the
# resolved formatting arguments.
tbl_rift_impl <- function(design, data, global, overall, exposure_levels, env) {
  data <- as.data.frame(data, stringsAsFactors = FALSE)
  if (!nrow(data) || !ncol(data)) {
    abort("The `data` argument must have at least one row and one column.")
  }
  reserved <- intersect(c(".exposure", ".outcome", ".time", ".event"), names(data))
  if (length(reserved)) {
    abort("Columns named ", quote_and(reserved), " are reserved; rename them in `data`.")
  }
  d <- rift_design(design, data)
  if (any(d$family %in% rift_survival_families, na.rm = TRUE) &&
      !requireNamespace("survival", quietly = TRUE)) {
    abort("The survival package must be installed for the event-time types of `design`.")
  }

  exposures <- unique(stats::na.omit(d$exposure))
  if (length(exposures) > 1L) {
    abort(
      "Every row of `design` must name the same `exposure` in ltsummary 0.10.0; found ",
      paste0("\"", exposures, "\"", collapse = ", "), "."
    )
  }
  exposure <- if (length(exposures)) exposures else NULL
  if (!is.null(exposure)) {
    x <- rift_exposure_factor(data[[exposure]], exposure, all_levels = exposure_levels == "all")
    if (exposure_levels == "nona") {
      keep <- !is.na(x)
      data <- subset_rows(data, keep)
      x <- x[keep]
    }
    data$.exposure <- x
    columns <- c(levels(x), if (anyNA(x)) NA_character_)
    column_labels <- ifelse(is.na(columns), "NA", columns)
    stat_cols <- paste0("stat_", seq_along(columns))
    label_header <- attr(data[[exposure]], "label") %||% exposure
  } else {
    data$.exposure <- base::factor(rep(translate_string("Overall"), nrow(data)))
    columns <- levels(data$.exposure)
    column_labels <- columns
    stat_cols <- "stat_0"
    label_header <- translate_string("Summary")
    overall <- FALSE
  }
  counts <- vapply(columns, function(lvl) {
    if (is.na(lvl)) sum(is.na(data$.exposure)) else sum(!is.na(data$.exposure) & data$.exposure == lvl)
  }, integer(1))
  fenv <- rift_model_env(env)
  has_trend <- any(!is.na(d$trend))

  ids <- ifelse(nzchar(d$display), d$display, paste0("row_", d$row))
  ids <- make.unique(ids, sep = "_")
  cells <- matrix(NA_character_, nrow(d), length(columns))
  overall_cells <- rep(NA_character_, nrow(d))
  trend_cells <- rep(NA_character_, nrow(d))
  stat_rows <- list()
  for (i in seq_len(nrow(d))) {
    res <- rift_compute_row(rift_row(d, i), data, columns, stat_cols, global, fenv, overall,
                            is.null(exposure), ids[i], column_labels)
    cells[i, ] <- res$cells
    overall_cells[i] <- res$overall
    trend_cells[i] <- res$trend
    stat_rows <- c(stat_rows, res$stats)
  }
  stats <- if (length(stat_rows)) bind_stat_rows(stat_rows) else bind_stat_rows(list(list(
    variable = NA_character_, variable_level = NA_character_, group_level = NA_character_,
    column = NA_character_, context = NA_character_, stat_name = NA_character_, stat = NA_real_,
    stat_fmt = NA_character_, warning = NA_character_, error = NA_character_
  )))[0, , drop = FALSE]

  body <- data.frame(
    variable = ids, var_label = d$display, row_type = ifelse(d$indent, "level", "label"),
    label = d$display, type = d$type, stringsAsFactors = FALSE
  )
  if (overall) body$stat_0 <- overall_cells
  for (j in seq_along(stat_cols)) body[[stat_cols[j]]] <- cells[, j]
  if (has_trend) body$trend <- trend_cells

  df_by <- data.frame(
    by = exposure %||% NA_character_, by_col = stat_cols, by_chr = column_labels, n = unname(counts),
    N = nrow(data), p = unname(counts) / nrow(data), stringsAsFactors = FALSE
  )
  x <- new_ltsummary(
    body,
    stats = list(tbl_rift = stats),
    df_by = df_by,
    inputs = list(design = design, data = data[setdiff(names(data), ".exposure")], exposure = exposure, env = env),
    class = "tbl_rift"
  )
  x <- .modify_table_styling(x, "label", label = paste0("**", label_header, "**"), hide = FALSE)
  x <- .modify_table_styling(x, "label", rows = rows_predicate(quote(row_type == "level")), indent = 4L)
  if (any(d$bold)) {
    x <- .modify_table_styling(x, "label", rows = rows_predicate(bquote(variable %in% .(ids[d$bold]))), text_format = "bold")
  }
  if (any(d$italic)) {
    x <- .modify_table_styling(x, "label", rows = rows_predicate(bquote(variable %in% .(ids[d$italic]))), text_format = "italic")
  }
  x <- .modify_table_styling(x, stat_cols, hide = FALSE, label = paste0("**", column_labels, "**"))
  if (overall) {
    x <- .modify_table_styling(x, "stat_0", hide = FALSE, label = paste0("**", translate_string("Overall"), "**"))
  }
  if (has_trend) {
    x <- .modify_table_styling(x, "trend", hide = FALSE, label = paste0("**", translate_string("Trend"), "**"))
  }
  x <- rift_header_stats(x, df_by, overall, has_trend)
  report_stat_conditions(
    stats[!duplicated(stats[c("variable", "column")]), , drop = FALSE], "tbl_rift()", by_variable = TRUE
  )
  x
}

# The header statistics of the exposure columns, so `{level}`, `{n}`, `{N}`
# and `{p}` work in modify_header(); the overall and trend columns carry
# their names as the level.
rift_header_stats <- function(x, df_by, overall, has_trend) {
  header <- x$table_styling$header
  header$modify_stat_N <- df_by$N[1]
  idx <- match(df_by$by_col, header$column)
  header$modify_stat_level[idx] <- df_by$by_chr
  header$modify_stat_n[idx] <- df_by$n
  header$modify_stat_p[idx] <- df_by$p
  if (overall) {
    i <- match("stat_0", header$column)
    header$modify_stat_level[i] <- translate_string("Overall")
    header$modify_stat_n[i] <- df_by$N[1]
    header$modify_stat_p[i] <- 1
  }
  if (has_trend) {
    header$modify_stat_level[match("trend", header$column)] <- translate_string("Trend")
  }
  x$table_styling$header <- header
  x
}

# The cells and statistics of one design row.
rift_compute_row <- function(row, data, columns, stat_cols, global, fenv, overall, unstratified,
                             id, column_labels) {
  k <- length(columns)
  out <- list(cells = rep(NA_character_, k), overall = NA_character_, trend = NA_character_, stats = list())
  if (row$type == "") {
    return(out)
  }
  digits <- rift_row_digits(row, global)
  ci <- if (is.na(row$ci)) global$conf.level else row$ci
  to <- if (is.na(row$to)) global$to else row$to
  nmin <- if (is.na(row$nmin)) 0 else row$nmin
  family <- row$family
  suppress <- rift_suppress_family(family)
  ratio <- row$base_type %in% rift_ratio_types
  decrease <- if (ratio) global$ratio_digits_decrease else NULL
  percent <- global$risk_percent && rift_digit_family(row$base_type) == "risk"
  scale <- if (percent) 100 else 1
  suffix <- if (percent) "%" else ""
  add_stats <- function(res, column, level) {
    for (nm in names(res$stats)) {
      out$stats[[length(out$stats) + 1L]] <<- list(
        variable = id, variable_level = NA_character_, group_level = level, column = column,
        context = family, stat_name = nm, stat = res$stats[[nm]],
        stat_fmt = as.character(res$fmt[[nm]] %||% NA_character_),
        warning = res$warning %||% NA_character_, error = res$error %||% NA_character_
      )
    }
  }
  failed <- function(error, warning = NA_character_) {
    list(cell = "--", stats = list(estimate = NA_real_), fmt = list(estimate = "--"), warning = warning, error = error)
  }
  df <- rift_prepare(data, row)
  event_type <- attr(df, "event_type")
  time2 <- attr(df, "time2")

  if (family %in% rift_descriptive_families) {
    compute <- function(g) {
      res <- capture_stat(rift_descriptive_cell(family, g, row, digits, ci, to, global, event_type, time2))
      value <- if (is.na(res$error)) res$value else failed(res$error, res$warning)
      value$warning <- res$warning
      value$error <- res$error
      count <- rift_counts(g, suppress)
      if (sum(count) < nmin) value$cell <- rift_suppressed_cell(nmin)
      value
    }
    for (j in seq_len(k)) {
      idx <- if (is.na(columns[j])) is.na(df$.exposure) else !is.na(df$.exposure) & df$.exposure == columns[j]
      res <- compute(subset_rows(df, idx))
      out$cells[j] <- res$cell
      add_stats(res, stat_cols[j], column_labels[j])
    }
    if (overall) {
      res <- compute(df)
      out$overall <- res$cell
      add_stats(res, "stat_0", translate_string("Overall"))
    }
    return(out)
  }

  # comparative types: blank without an exposure, and never in the NA column
  if (!unstratified && !is.na(row$exposure)) {
    joint <- attr(df, "joint")
    levels <- joint %||% columns[!is.na(columns)]
    reference <- levels == levels(df$.exposure)[1]
    counts <- rift_counts(df, suppress)
    res <- capture_stat(
      if (family == "survdiff") {
        rift_fit_survdiff(row$base_type, df, ci, row$arguments, event_type, time2, fenv)
      } else {
        rift_fit(row$base_type, df, row$confounders, ci, row$arguments, fenv, time2)
      }
    )
    fitted <- if (is.na(res$error)) res$value
    cells <- rift_model_cells(fitted, levels, reference, ratio, digits, decrease, scale, suffix, to,
                              global$reference, nmin, counts, res$error)
    for (j in seq_along(levels)) {
      out$cells[j] <- cells[[j]]$cell
      cells[[j]]$warning <- res$warning
      cells[[j]]$error <- res$error
      add_stats(cells[[j]], stat_cols[j], column_labels[j])
    }
  }
  if (!is.na(row$trend) && family != "survdiff") {
    df_trend <- rift_prepare(data, row, is_trend = TRUE)
    res <- capture_stat(rift_fit(row$base_type, df_trend, row$confounders, ci, row$arguments, fenv, time2))
    fitted <- if (is.na(res$error)) res$value
    cell <- rift_model_cells(fitted, "", FALSE, ratio, digits, decrease, scale, suffix, to,
                             global$reference, nmin, stats::setNames(sum(rift_counts(df_trend, suppress)), ""), res$error)[[1]]
    out$trend <- cell$cell
    cell$warning <- res$warning
    cell$error <- res$error
    add_stats(cell, "trend", translate_string("Trend"))
  }
  out
}

rift_row_digits <- function(row, global) {
  if (!is.na(row$digits)) {
    return(row$digits)
  }
  switch(rift_digit_family(row$base_type),
    ratio = global$ratio_digits, risk = global$risk_digits, rate = global$rate_digits,
    time = 0, count = 0, global$diff_digits
  )
}

#' @exportS3Method
#' @noRd
lts_inline_text.tbl_rift <- function(x,
                                     variable,
                                     column = NULL,
                                     level = NULL,
                                     pattern = NULL,
                                     pvalue_fun = label_style_pvalue(prepend_p = TRUE),
                                     ...) {
  if (missing(variable)) {
    abort("The `variable` argument cannot be missing.")
  }
  if (missing(pvalue_fun)) pvalue_fun <- theme_element("pkgwide-fn:prependpvalue_fun", pvalue_fun)
  x$stats$tbl_summary <- x$stats$tbl_rift
  x$inputs$by <- x$inputs$exposure
  inline_text_summary_nse(x, substitute(variable), substitute(column), level, pattern,
                          pvalue_fun, env = parent.frame())
}

#' @exportS3Method
#' @noRd
lts_add_overall.tbl_rift <- function(x, last = FALSE, col_label = "**Overall**", ...) {
  updated_call_list <- c(x$call_list, list(add_overall = match.call()))
  check_scalar_logical(last)
  check_string(col_label)
  if (missing(col_label)) col_label <- paste0("**", translate_string("Overall"), "**")
  if (is.null(x$inputs$exposure)) {
    inform("Cannot add an overall column when the design has no `exposure`. Returning table unaltered.")
    return(x)
  }
  if ("stat_0" %in% names(x$table_body)) {
    inform("The table already has an overall column. Returning table unaltered.")
    return(x)
  }
  inputs <- x$inputs
  global <- list(
    factor = inputs$factor, risk_percent = inputs$risk_percent, risk_digits = inputs$risk_digits,
    diff_digits = inputs$diff_digits, ratio_digits = inputs$ratio_digits,
    ratio_digits_decrease = inputs$ratio_digits_decrease, rate_digits = inputs$rate_digits,
    to = inputs$to, reference = translate_string(inputs$reference), conf.level = inputs$conf.level
  )
  y <- suppressMessages(tbl_rift_impl(inputs$design, inputs$data, global, TRUE, inputs$exposure_levels, inputs$env))
  x <- modify_table_body(x, function(body) {
    body$stat_0 <- y$table_body$stat_0
    relocate_column(body, "stat_0", after = if (last) utils::tail(setdiff(names(body), "stat_0"), 1L) else "label")
  })
  x <- .modify_table_styling(x, "stat_0", hide = FALSE, label = glue_lite(col_label, list(N = nrow(inputs$data))))
  header <- x$table_styling$header
  i <- match("stat_0", header$column)
  header$modify_stat_level[i] <- translate_string("Overall")
  header$modify_stat_n[i] <- nrow(inputs$data)
  header$modify_stat_p[i] <- 1
  x$table_styling$header <- header
  x <- fill_header_stats(x)
  stats <- y$stats$tbl_rift
  x$stats$tbl_rift <- rbind(x$stats$tbl_rift, stats[stats$column == "stat_0", , drop = FALSE])
  x$call_list <- updated_call_list
  x
}
