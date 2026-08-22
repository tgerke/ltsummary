# Two flavours of `{}` templating, both without glue.
#
# * sub_braces() does literal substitution: `{mean}` is replaced by the value
#   named "mean". Used for statistic strings, where a name such as
#   `{stats::mad}` is a function reference, not an expression to evaluate.
# * glue_lite() evaluates each `{...}` as R code in `data` with `env` as the
#   enclosure. Used for header labels, captions and merge patterns, where
#   gtsummary allows calls like `{style_number(N)}`.

extract_braces <- function(x) {
  m <- regmatches(x, gregexpr("\\{[^{}]+\\}", x))
  lapply(m, function(els) substr(els, 2L, nchar(els) - 1L))
}

sub_braces <- function(template, values) {
  values <- lapply(values, function(v) {
    if (length(v) == 0L) return("")
    if (is.na(v)) "NA" else as.character(v)
  })
  for (nm in names(values)) {
    template <- gsub(paste0("{", nm, "}"), values[[nm]], template, fixed = TRUE)
  }
  template
}

glue_lite <- function(x, data = list(), env = parent.frame()) {
  if (length(x) != 1L) {
    return(vapply(x, glue_lite, character(1), data = data, env = env, USE.NAMES = FALSE))
  }
  if (is.na(x)) {
    return(x)
  }
  m <- gregexpr("\\{[^{}]*\\}", x)
  exprs <- regmatches(x, m)[[1]]
  if (!length(exprs)) {
    return(x)
  }
  data <- as.list(data)
  vals <- vapply(exprs, function(e) {
    code <- substr(e, 2L, nchar(e) - 1L)
    val <- eval(parse(text = code, keep.source = FALSE)[[1]], envir = data, enclos = env)
    paste(as.character(val), collapse = ", ")
  }, character(1), USE.NAMES = FALSE)
  regmatches(x, m) <- list(vals)
  x
}

# The names used inside the `{...}` of a pattern must be columns of `data`
# (arithmetic on them, such as `{conf.level*100}`, is allowed).
check_pattern_columns <- function(pattern, data, arg = "pattern") {
  exprs <- extract_braces(pattern)[[1]]
  used <- unique(unlist(lapply(exprs, function(code) {
    tryCatch(all.vars(parse(text = code, keep.source = FALSE)[[1]]), error = function(e) code)
  })))
  unknown <- setdiff(used, names(data))
  if (length(unknown)) {
    abort(
      "Column", if (length(unknown) > 1L) "s" else "", " ",
      paste0("\"", unknown, "\"", collapse = ", "), " in the `", arg, "` argument ",
      if (length(unknown) > 1L) "do" else "does", " not exist. Available: ",
      paste0("\"", names(data), "\"", collapse = ", "), "."
    )
  }
  invisible(pattern)
}
