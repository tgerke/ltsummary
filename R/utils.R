# base R only gained `%||%` in 4.4; the package supports 4.1
`%||%` <- function(x, y) if (is.null(x)) y else x

# Round half away from zero. The epsilon term protects values such as 0.15,
# whose binary representation sits just below the halfway point. Identical to
# cards::round5(), which gtsummary uses everywhere.
round5 <- function(x, digits = 0) {
  trunc(abs(x) * 10^digits + 0.5 + sqrt(.Machine$double.eps)) / 10^digits *
    sign(as.numeric(x))
}

# Every user-facing default string passes through here. With a language
# theme active (theme_ltsummary_language()), strings with a translation are
# replaced; everything else, including text from the data, passes unchanged.
# The table lives in R/sysdata.rda (data-raw/translations.R). Vectorized.
translate_string <- function(x) {
  lang <- theme_element("pkgwide-str:language", "en")
  if (identical(lang, "en") || !length(x)) {
    return(x)
  }
  tab <- lst_translations[[lang]]
  if (is.null(tab)) {
    return(x)
  }
  hit <- unname(tab[x])
  x[!is.na(hit)] <- hit[!is.na(hit)]
  x
}

# Package errors carry a class so wrappers can tell them apart from errors
# raised by user code evaluated on their behalf.
abort <- function(...) {
  cond <- structure(
    class = c("ltsummary_error", "error", "condition"),
    list(message = paste0(...), call = NULL)
  )
  stop(cond)
}

inform <- function(...) {
  message(paste0(...))
}

# rbind data frames whose columns may differ: the result has the union of the
# columns in first-seen order, with missing cells NA (empty lists for list
# columns such as `rows` and `fmt_fun`).
bind_rows_lite <- function(dfs) {
  dfs <- dfs[!vapply(dfs, is.null, logical(1))]
  if (!length(dfs)) {
    return(NULL)
  }
  columns <- unique(unlist(lapply(dfs, names)))
  list_col <- vapply(columns, function(col) {
    any(vapply(dfs, function(d) col %in% names(d) && is.list(d[[col]]), logical(1)))
  }, logical(1))
  dfs <- lapply(dfs, function(d) {
    for (col in setdiff(columns, names(d))) {
      d[[col]] <- if (list_col[[col]]) I(vector("list", nrow(d))) else NA
    }
    d[columns]
  })
  out <- do.call(rbind, c(dfs, list(make.row.names = FALSE)))
  rownames(out) <- NULL
  out
}

# A one-sided formula becomes a function with purrr's lambda arguments:
# `.x` (also `.`) and `.y`, evaluated in the formula's environment.
formula_to_function <- function(f, arg = ".tbl_fun") {
  if (is.function(f)) {
    return(f)
  }
  if (inherits(f, "formula") && length(f) == 2L) {
    expr <- f[[2]]
    env <- environment(f) %||% parent.frame()
    return(function(.x, .y, ...) {
      mask <- new.env(parent = env)
      mask$.x <- .x
      mask$. <- .x
      if (!missing(.y)) {
        mask$.y <- .y
      }
      eval(expr, mask)
    })
  }
  abort("The `", arg, "` argument must be a function or a one-sided formula, e.g. `~ tbl_summary(.x)`.")
}

# "a"; "a" and "b"; "a", "b", and "c" -- with each element double-quoted, as
# cli renders lists of column names.
quote_and <- function(x) {
  x <- encodeString(x, quote = "\"")
  n <- length(x)
  if (n == 1L) {
    return(x)
  }
  if (n == 2L) {
    return(paste(x, collapse = " and "))
  }
  paste0(paste(x[-n], collapse = ", "), ", and ", x[n])
}
