# The active theme. A plain environment in the namespace: bindings stay
# mutable after the namespace is locked, and an empty environment means no
# theme is set.
env_ltsummary_theme <- new.env(parent = emptyenv())

# Read one theme element, falling back to `default`. Formula-list elements
# are returned as stored; they carry their own environments, which
# resolve_formula_list() evaluates, so no quoting machinery is needed.
theme_element <- function(name, default = NULL) {
  env_ltsummary_theme[[name]] %||% default
}

# The accepted theme elements. The names follow gtsummary's grammar,
# "<fn>-<kind>:<name>", so a theme list written for gtsummary carries over
# element by element. Elements of gtsummary 2.6.1 that are not mirrored
# (decisions/0015, 0021): the tbl_svysummary/tbl_likert/tbl_hierarchical/
# tbl_custom_summary families (functions absent), the four print-engine
# `addl_cmds` lists (as_lt-lst:table_style replaces them), the save_flex_docx
# elements and pkgwide-chr:footnote_symbol (functions absent), the elements
# with no consumer in gtsummary 2.5.1 (tbl_summary-fn:N_fun,
# tbl_summary-str:missing_stat, tbl_regression-arg:tidy_fun,
# add_q-arg:method), the lme4-defaulting test attributes, and the deprecated
# elements.
df_theme_elements <- data.frame(
  fn = c(
    rep("Package-wide", 7L),
    rep("style_number", 2L),
    "assign_summary_type",
    rep("tbl_summary", 14L),
    "tbl_hierarchical", "tbl_hierarchical_count",
    rep("add_p.tbl_summary", 5L),
    rep("add_p.tbl_cross", 2L),
    "add_difference",
    "add_stat_label",
    "add_overall.tbl_summary",
    "add_ci.tbl_summary",
    "add_q",
    "add_global_p",
    rep("modify_abbreviation", 3L),
    rep("tbl_regression", 7L),
    "tbl_survfit",
    "tbl_stack",
    "as_lt"
  ),
  name = c(
    "pkgwide-str:theme_name", "pkgwide-str:language", "pkgwide-str:ci.sep",
    "pkgwide-str:print_engine", "pkgwide-fn:pvalue_fun", "pkgwide-fn:prependpvalue_fun",
    "pkgwide-fun:pre_conversion",
    "style_number-arg:decimal.mark", "style_number-arg:big.mark",
    "assign_summary_type-arg:cat_threshold",
    "tbl_summary-arg:statistic", "tbl_summary-arg:digits", "tbl_summary-arg:type",
    "tbl_summary-arg:value", "tbl_summary-arg:missing", "tbl_summary-arg:missing_text",
    "tbl_summary-arg:missing_stat", "tbl_summary-arg:percent", "tbl_summary-arg:sort",
    "tbl_summary-str:default_con_type", "tbl_summary-str:header-noby",
    "tbl_summary-str:header-withby", "tbl_summary-fn:percent_fun",
    "tbl_summary-fn:addnl-fn-to-run",
    "tbl_hierarchical-fn:addnl-fn-to-run", "tbl_hierarchical_count-fn:addnl-fn-to-run",
    "add_p.tbl_summary-attr:test.continuous_by2", "add_p.tbl_summary-attr:test.continuous",
    "add_p.tbl_summary-attr:test.categorical",
    "add_p.tbl_summary-attr:test.categorical.low_count", "add_p.tbl_summary-arg:test",
    "add_p.tbl_cross-arg:test", "add_p.tbl_cross-arg:source_note",
    "add_difference-fn:addnl-fn-to-run",
    "add_stat_label-arg:location",
    "add_overall.tbl_summary-arg:col_label",
    "add_ci.tbl_summary-arg:method",
    "add_q-arg:pvalue_fun",
    "add_global_p-str:type",
    "modify_abbreviation-arg:prefix", "modify_abbreviation-arg:sep1", "modify_abbreviation-arg:sep2",
    "tbl_regression-arg:conf.level", "tbl_regression-arg:conf.int",
    "tbl_regression-arg:estimate_fun", "tbl_regression-arg:add_estimate_to_reference_rows",
    "tbl_regression-str:coef_header", "tbl_regression-str:ref_row_text",
    "tbl_regression-fn:addnl-fn-to-run",
    "tbl_survfit-arg:statistic",
    "tbl_stack-str:group_header",
    "as_lt-lst:table_style"
  ),
  stringsAsFactors = FALSE
)

#' Set, get, and reset the ltsummary theme
#'
#' @description
#' A theme is a named list of *theme elements* that changes the defaults of
#' the package's functions: the statistics `tbl_summary()` reports, the tests
#' `add_p()` runs, the decimal mark, the language of the default headers and
#' footnotes, and so on. Themes only change defaults; an argument passed
#' explicitly always wins, and a theme outranks the `ltsummary.*` options.
#'
#' `set_ltsummary_theme()` activates the elements of `x` on top of whatever
#' theme is already active, so themes layer; `reset_ltsummary_theme()` clears
#' every element. `get_ltsummary_theme()` returns the active theme as a named
#' list. `with_ltsummary_theme()` evaluates one expression with a theme
#' active and then restores the previous theme, which keeps code chunks and
#' tests self-contained, and `without_ltsummary_theme()` evaluates one with no
#' theme active, the package defaults, before restoring it. `check_ltsummary_theme()` reports whether a list is
#' a valid theme without setting it.
#'
#' Element names follow gtsummary's grammar, `"<fn>-<kind>:<name>"`, e.g.
#' `"tbl_summary-arg:statistic"` or `"pkgwide-str:language"`, so a theme list
#' written for gtsummary carries over element by element. The
#' [theme_ltsummary] constructors return ready-made lists.
#'
#' @param x (named `list`)\cr A named list of theme elements, e.g. the return
#'   value of a [`theme_ltsummary_*()`][theme_ltsummary] function called with
#'   `set_theme = FALSE`.
#' @param expr An expression to evaluate while the theme of `x` is active, or
#'   with no theme active.
#' @param env (`environment`)\cr Where `expr` is evaluated. Default is the
#'   calling environment.
#'
#' @return `set_ltsummary_theme()`, `reset_ltsummary_theme()` and
#'   `check_ltsummary_theme()` return `NULL` invisibly;
#'   `get_ltsummary_theme()` returns a named list;
#'   `with_ltsummary_theme()` and `without_ltsummary_theme()` return the value
#'   of `expr`.
#' @family themes
#' @seealso The [`theme_ltsummary_*()`][theme_ltsummary] constructors.
#' @name set_ltsummary_theme
#' @examples
#' # activate a theme, build a table, then clear it
#' set_ltsummary_theme(theme_ltsummary_mean_sd(set_theme = FALSE))
#' tbl_summary(trial, include = age)
#' reset_ltsummary_theme()
#'
#' # scope a theme to one expression
#' with_ltsummary_theme(
#'   theme_ltsummary_journal("jama", set_theme = FALSE),
#'   tbl_summary(trial, by = trt, include = age)
#' )
#'
#' # the package defaults while a theme is active
#' set_ltsummary_theme(theme_ltsummary_mean_sd(set_theme = FALSE))
#' without_ltsummary_theme(tbl_summary(trial, include = age))
#' reset_ltsummary_theme()
NULL

#' @rdname set_ltsummary_theme
#' @export
set_ltsummary_theme <- function(x) {
  if (is.null(x) || (is.list(x) && !length(x))) {
    return(invisible(NULL))
  }
  if (!is.list(x) || is.null(names(x)) || !all(nzchar(names(x)))) {
    abort("The `x` argument must be a named list of theme elements.")
  }
  bad <- setdiff(names(x), df_theme_elements$name)
  if (length(bad)) {
    abort(
      "The following names of `x` are not accepted theme elements: ",
      paste0("\"", bad, "\"", collapse = ", "), "."
    )
  }
  if (!is.null(x[["pkgwide-str:theme_name"]])) {
    inform("Setting theme \"", x[["pkgwide-str:theme_name"]], "\"")
  }
  for (nm in names(x)) {
    assign(nm, x[[nm]], envir = env_ltsummary_theme)
  }
  invisible(NULL)
}

#' @rdname set_ltsummary_theme
#' @export
get_ltsummary_theme <- function() {
  as.list(env_ltsummary_theme)
}

#' @rdname set_ltsummary_theme
#' @export
reset_ltsummary_theme <- function() {
  rm(list = ls(envir = env_ltsummary_theme, all.names = TRUE), envir = env_ltsummary_theme)
  invisible(NULL)
}

#' @rdname set_ltsummary_theme
#' @export
check_ltsummary_theme <- function(x) {
  if (!is.list(x) || is.null(names(x)) || !all(nzchar(names(x)))) {
    warning("The `x` argument must be a named list of theme elements.", call. = FALSE)
    return(invisible(NULL))
  }
  bad <- setdiff(names(x), df_theme_elements$name)
  if (length(bad)) {
    warning(
      "The following names of `x` are not accepted theme elements: ",
      paste0("\"", bad, "\"", collapse = ", "), ".",
      call. = FALSE
    )
  } else {
    inform("Looks good!")
  }
  invisible(NULL)
}

#' @rdname set_ltsummary_theme
#' @export
with_ltsummary_theme <- function(x, expr) {
  old <- get_ltsummary_theme()
  on.exit(
    {
      reset_ltsummary_theme()
      suppressMessages(set_ltsummary_theme(old))
    },
    add = TRUE
  )
  suppressMessages(set_ltsummary_theme(x))
  expr
}

#' @rdname set_ltsummary_theme
#' @export
without_ltsummary_theme <- function(expr, env = parent.frame()) {
  old <- get_ltsummary_theme()
  on.exit(
    {
      reset_ltsummary_theme()
      suppressMessages(set_ltsummary_theme(old))
    },
    add = TRUE
  )
  reset_ltsummary_theme()
  eval(substitute(expr), envir = env)
}

#' Theme constructors
#'
#' @description
#' Each `theme_ltsummary_*()` function builds a theme, activates it with
#' [set_ltsummary_theme()] (unless `set_theme = FALSE`), and returns the
#' element list invisibly. Clear the active theme with
#' [reset_ltsummary_theme()].
#'
#' - `theme_ltsummary_mean_sd()`: continuous variables report
#'   `"{mean} ({sd})"`, and `add_p()` defaults to `"t.test"` and
#'   `"oneway.test"` for them.
#' - `theme_ltsummary_continuous2()`: continuous variables default to the
#'   multi-line `"continuous2"` type, with the statistics of the `statistic`
#'   argument.
#' - `theme_ltsummary_eda()`: every continuous variable gets three lines,
#'   median with quartiles, mean with standard deviation, and the range, and
#'   percentages show one decimal place.
#' - `theme_ltsummary_compact()`: tables render with a smaller font and less
#'   cell padding.
#' - `theme_ltsummary_journal()`: the reporting conventions of a journal; see
#'   below.
#' - `theme_ltsummary_language()`: the default labels, headers and footnotes
#'   are translated; see below.
#'
#' @section Journals:
#' - `"jama"`, *JAMA*: p-values with two significant digits, the quartiles of
#'   the interquartile range separated by an en dash, percentages without the
#'   `%` sign, statistic labels on each row with the quartile label shortened
#'   to `"IQR"`, and the estimate of `tbl_regression()` and
#'   `add_difference()` merged with its confidence interval into one column.
#' - `"nejm"`, *New England Journal of Medicine*: as JAMA, without the
#'   relocated statistic labels and merged columns.
#' - `"lancet"`, *The Lancet*: the interpunct as decimal mark, a space as big
#'   mark, and p-values rounded to the journal's rules.
#' - `"qjecon"`, *The Quarterly Journal of Economics*: percentages with one
#'   decimal place, and regression tables with the standard error under the
#'   estimate, significance stars from [add_significance_stars()] and no
#'   confidence interval column.
#'
#' @section Languages:
#' `theme_ltsummary_language()` translates the default headers, labels and
#' footnotes ("Characteristic", "Median", "Unknown", the test names, ...)
#' with the translation table of gtsummary 2.5.1. Text from your data, such
#' as variable labels and factor levels, is not translated. `decimal.mark`
#' and `big.mark` change the number formatting; `iqr.sep` and `ci.sep`
#' change the separators of the interquartile range in `tbl_summary()` and of
#' confidence intervals. When `decimal.mark = ","` is given, the separators
#' default to an en dash so numbers stay unambiguous.
#'
#' @param set_theme (`scalar logical`)\cr Whether to activate the theme with
#'   [set_ltsummary_theme()]. Default is `TRUE`. With `FALSE`, the element
#'   list is returned (invisibly) without side effects.
#' @param statistic (`string`)\cr The statistic string of continuous
#'   variables in `theme_ltsummary_continuous2()`. Default is
#'   `"{median} ({p25}, {p75})"`.
#' @param font_size (`numeric`)\cr Font size of the compact theme in pixels.
#'   Default is 13.
#' @param journal (`string`)\cr One of `"jama"`, `"lancet"`, `"nejm"` and
#'   `"qjecon"`.
#' @param language (`string`)\cr One of `"de"` (German), `"en"` (English),
#'   `"es"` (Spanish), `"fr"` (French), `"gu"` (Gujarati), `"hi"` (Hindi),
#'   `"is"` (Icelandic), `"ja"` (Japanese), `"kr"` (Korean), `"mr"`
#'   (Marathi), `"nl"` (Dutch), `"no"` (Norwegian), `"pt"` (Portuguese),
#'   `"se"` (Swedish), `"zh-cn"` (Chinese Simplified), `"zh-tw"` (Chinese
#'   Traditional) and `"ba"` (Bosnian).
#' @param decimal.mark,big.mark (`string`)\cr The marks passed to the
#'   `style_*()` formatters while the theme is active. Default is `NULL`,
#'   which leaves the marks unchanged.
#' @param iqr.sep,ci.sep (`string`)\cr Separators of the interquartile range
#'   and of confidence intervals.
#'
#' @return A named list of theme elements, invisibly.
#' @family themes
#' @seealso [set_ltsummary_theme()], [reset_ltsummary_theme()],
#'   [with_ltsummary_theme()].
#' @name theme_ltsummary
#' @examples
#' set_ltsummary_theme(theme_ltsummary_eda(set_theme = FALSE))
#' tbl_summary(trial, include = c(age, grade))
#' reset_ltsummary_theme()
#'
#' with_ltsummary_theme(
#'   theme_ltsummary_language("es", set_theme = FALSE),
#'   tbl_summary(trial, by = trt, include = age)
#' )
NULL

#' @rdname theme_ltsummary
#' @export
theme_ltsummary_mean_sd <- function(set_theme = TRUE) {
  lst_theme <- list(
    "tbl_summary-arg:statistic" = list(
      all_continuous() ~ "{mean} ({sd})",
      all_categorical() ~ "{n} ({p}%)"
    ),
    "add_p.tbl_summary-attr:test.continuous_by2" = "t.test",
    "add_p.tbl_summary-attr:test.continuous" = "oneway.test"
  )
  if (isTRUE(set_theme)) set_ltsummary_theme(lst_theme)
  invisible(lst_theme)
}

#' @rdname theme_ltsummary
#' @export
theme_ltsummary_continuous2 <- function(statistic = "{median} ({p25}, {p75})", set_theme = TRUE) {
  check_string(statistic)
  lst_theme <- list(
    "tbl_summary-str:default_con_type" = "continuous2",
    "tbl_summary-arg:statistic" = list(
      all_continuous() ~ statistic,
      all_categorical() ~ "{n} ({p}%)"
    )
  )
  if (isTRUE(set_theme)) set_ltsummary_theme(lst_theme)
  invisible(lst_theme)
}

#' @rdname theme_ltsummary
#' @export
theme_ltsummary_eda <- function(set_theme = TRUE) {
  lst_theme <- list(
    "pkgwide-str:theme_name" = "Exploratory Data Analysis",
    "tbl_summary-str:default_con_type" = "continuous2",
    "tbl_summary-arg:statistic" = list(
      all_continuous() ~ c("{median} ({p25}, {p75})", "{mean} ({sd})", "{min}, {max}"),
      all_categorical() ~ "{n} ({p}%)"
    ),
    "tbl_summary-fn:percent_fun" = label_style_percent(digits = 1)
  )
  if (isTRUE(set_theme)) set_ltsummary_theme(lst_theme)
  invisible(lst_theme)
}

#' @rdname theme_ltsummary
#' @export
theme_ltsummary_compact <- function(set_theme = TRUE, font_size = NULL) {
  lst_theme <- list(
    "pkgwide-str:theme_name" = "Compact",
    "as_lt-lst:table_style" = list(font_size = font_size %||% 13, cell_padding = 1)
  )
  if (isTRUE(set_theme)) set_ltsummary_theme(lst_theme)
  invisible(lst_theme)
}

#' @rdname theme_ltsummary
#' @export
theme_ltsummary_journal <- function(journal = c("jama", "lancet", "nejm", "qjecon"),
                                    set_theme = TRUE) {
  journal <- arg_match(journal, c("jama", "lancet", "nejm", "qjecon"))
  lst_theme <- switch(journal,
    jama = list(
      "pkgwide-str:theme_name" = "JAMA",
      "pkgwide-fn:pvalue_fun" = label_style_pvalue(digits = 2),
      "pkgwide-fn:prependpvalue_fun" = label_style_pvalue(digits = 2, prepend_p = TRUE),
      "pkgwide-str:ci.sep" = " to ",
      "style_number-arg:decimal.mark" = ".",
      "style_number-arg:big.mark" = ",",
      "add_stat_label-arg:location" = "row",
      "tbl_summary-arg:statistic" = list(
        all_continuous() ~ "{median} ({p25} \u2013 {p75})",
        all_categorical() ~ "{n} ({p})"
      ),
      "tbl_summary-fn:addnl-fn-to-run" = function(x) {
        x <- add_stat_label(x)
        modify_table_body(x, function(body) {
          if ("stat_label" %in% names(body)) {
            body$stat_label <- gsub("Q1 \u2013 Q3", "IQR", body$stat_label, fixed = TRUE)
          }
          body
        })
      },
      "add_difference-fn:addnl-fn-to-run" = function(x) {
        tryCatch(
          {
            header <- x$table_styling$header
            new_header_text <- paste0(
              header$label[header$column == "estimate"], " **(**",
              header$label[header$column == "conf.low"], "**)**"
            )
            x <- .modify_table_styling(
              x, "estimate", rows = rows_predicate(quote(!is.na(estimate))),
              cols_merge_pattern = "{estimate} ({conf.low} to {conf.high})"
            )
            modify_header(x, estimate = new_header_text)
          },
          error = function(e) x
        )
      },
      "tbl_regression-fn:addnl-fn-to-run" = function(x) {
        tryCatch(
          {
            header <- x$table_styling$header
            new_header_text <- paste0(
              header$label[header$column == "estimate"],
              " **(", style_number(x$inputs$conf.level, scale = 100), "% CI)**"
            )
            x <- .modify_table_styling(
              x, "estimate",
              rows = rows_predicate(quote(!is.na(estimate) & !reference_row %in% TRUE)),
              cols_merge_pattern = "{estimate} ({conf.low} to {conf.high})"
            )
            modify_header(x, estimate = new_header_text)
          },
          error = function(e) x
        )
      }
    ),
    nejm = list(
      "pkgwide-str:theme_name" = "New England Journal of Medicine",
      "pkgwide-fn:pvalue_fun" = label_style_pvalue(digits = 2),
      "pkgwide-fn:prependpvalue_fun" = label_style_pvalue(digits = 2, prepend_p = TRUE),
      "style_number-arg:decimal.mark" = ".",
      "style_number-arg:big.mark" = ",",
      "tbl_summary-arg:statistic" = list(
        all_continuous() ~ "{median} ({p25} \u2013 {p75})",
        all_categorical() ~ "{n} ({p})"
      ),
      "pkgwide-str:ci.sep" = " to ",
      "tbl_summary-fn:addnl-fn-to-run" = function(x) {
        x$table_styling$footnote_header$footnote <-
          gsub("Q1 \u2013 Q3", "IQR", x$table_styling$footnote_header$footnote, fixed = TRUE)
        x
      }
    ),
    lancet = list(
      "pkgwide-str:theme_name" = "The Lancet",
      "pkgwide-fn:pvalue_fun" = lancet_pvalue_fun(prepend_p_default = FALSE),
      "pkgwide-fn:prependpvalue_fun" = lancet_pvalue_fun(prepend_p_default = TRUE),
      "tbl_summary-arg:statistic" = list(
        all_continuous() ~ "{median} ({p25} \u2013 {p75})",
        all_categorical() ~ "{n} ({p}%)"
      ),
      "style_number-arg:decimal.mark" = "\u00b7",
      "style_number-arg:big.mark" = " ",
      "pkgwide-str:ci.sep" = " to ",
      "tbl_summary-fn:addnl-fn-to-run" = function(x) {
        x$table_styling$footnote_header$footnote <-
          gsub("Q1 \u2013 Q3", "IQR", x$table_styling$footnote_header$footnote, fixed = TRUE)
        x
      }
    ),
    qjecon = list(
      "pkgwide-str:theme_name" = "The Quarterly Journal of Economics",
      "tbl_regression-arg:conf.int" = FALSE,
      "tbl_summary-fn:percent_fun" = label_style_number(digits = 1, scale = 100),
      "tbl_regression-fn:addnl-fn-to-run" = function(x) {
        header <- x$table_styling$header
        estimate_header <- paste(header$label[header$column == "estimate"], "**(SE)**", sep = "  \n")
        x <- add_significance_stars(x, pattern = "{estimate}{stars}  \n({std.error})", hide_se = TRUE)
        modify_header(x, estimate = estimate_header)
      }
    )
  )
  if (isTRUE(set_theme)) set_ltsummary_theme(lst_theme)
  invisible(lst_theme)
}

# The Lancet's p-value rounding: ">0.99" above 0.99, two digits down to 0.1,
# three down to 0.01, four down to 0.0001, "<0.0001" below. Values outside
# [0, 1] format as NA. Reproduces gtsummary 2.5.1's theme functions in base
# R; style_number() is called at format time, so the theme's interpunct
# decimal mark applies.
lancet_pvalue_fun <- function(prepend_p_default) {
  function(x, prepend_p = prepend_p_default) {
    p_fmt <- rep(NA_character_, length(x))
    ok <- !is.na(x) & x >= 0 - 1e-15 & x <= 1 + 1e-15
    hi <- ok & x > 0.99
    d2 <- ok & !hi & round5(x, 2) >= 0.1
    d3 <- ok & !hi & !d2 & round5(x, 3) >= 0.01
    d4 <- ok & !hi & !d2 & !d3 & x >= 1e-4
    lo <- ok & !hi & !d2 & !d3 & !d4
    p_fmt[hi] <- paste0(">", style_number(0.99, digits = 2))
    p_fmt[d2] <- style_number(x[d2], digits = 2)
    p_fmt[d3] <- style_number(x[d3], digits = 3)
    p_fmt[d4] <- style_number(x[d4], digits = 4)
    p_fmt[lo] <- paste0("<", style_number(1e-4, digits = 4))
    if (isTRUE(prepend_p)) {
      has_sign <- !is.na(p_fmt) & substr(p_fmt, 1L, 1L) %in% c("<", ">")
      p_fmt[has_sign] <- paste0("p", p_fmt[has_sign])
      p_fmt[!is.na(p_fmt) & !has_sign] <- paste0("p=", p_fmt[!is.na(p_fmt) & !has_sign])
    }
    attributes(p_fmt) <- attributes(unclass(x))
    p_fmt
  }
}

#' @rdname theme_ltsummary
#' @export
theme_ltsummary_language <- function(language = c(
                                       "de", "en", "es", "fr", "gu", "hi", "is", "ja", "kr",
                                       "mr", "nl", "no", "pt", "se", "zh-cn", "zh-tw", "ba"
                                     ),
                                     decimal.mark = NULL,
                                     big.mark = NULL,
                                     iqr.sep = NULL,
                                     ci.sep = NULL,
                                     set_theme = TRUE) {
  language <- arg_match(language, c(
    "de", "en", "es", "fr", "gu", "hi", "is", "ja", "kr",
    "mr", "nl", "no", "pt", "se", "zh-cn", "zh-tw", "ba"
  ))
  check_string(decimal.mark, allow_null = TRUE)
  check_string(big.mark, allow_null = TRUE)
  check_string(iqr.sep, allow_null = TRUE)
  check_string(ci.sep, allow_null = TRUE)
  lst_theme <- list(
    "pkgwide-str:theme_name" = paste("language:", language),
    "pkgwide-str:language" = language
  )
  if (!is.null(decimal.mark)) {
    lst_theme[["style_number-arg:decimal.mark"]] <- decimal.mark
  }
  if (!is.null(big.mark)) {
    lst_theme[["style_number-arg:big.mark"]] <- big.mark
  }
  if (is.null(iqr.sep) && identical(decimal.mark, ",")) {
    iqr.sep <- " \u2013 "
  }
  if (!is.null(iqr.sep)) {
    lst_theme[["tbl_summary-arg:statistic"]] <- list(
      all_continuous() ~ paste0("{median} ({p25}", iqr.sep, "{p75})"),
      all_categorical() ~ "{n} ({p}%)"
    )
  }
  if (is.null(ci.sep) && identical(decimal.mark, ",")) {
    ci.sep <- " \u2013 "
  }
  if (!is.null(ci.sep)) {
    lst_theme[["pkgwide-str:ci.sep"]] <- ci.sep
  }
  if (isTRUE(set_theme)) set_ltsummary_theme(lst_theme)
  invisible(lst_theme)
}
