# Row selectors (`rows =`) are predicates on `table_body`, stored as one-sided
# formulas so they survive later changes to the table (decisions/0002). They
# are resolved to a logical vector only at render time.

# Capture the user's `rows` argument. `expr` is substitute(rows); calls and
# references to table_body columns become predicates, anything else is
# evaluated in the caller's environment (NULL, a formula, a logical vector,
# integer positions, or a function of table_body).
capture_rows <- function(expr, env, table_body) {
  if (is.call(expr)) {
    return(new_rows_formula(expr, env))
  }
  if (is.symbol(expr) && as.character(expr) %in% names(table_body)) {
    return(new_rows_formula(expr, env))
  }
  eval(expr, envir = env)
}

new_rows_formula <- function(expr, env = baseenv()) {
  f <- call("~", expr)
  f <- eval(f, envir = env)
  environment(f) <- env
  f
}

# Internal callers: a predicate with constants inlined via bquote().
rows_predicate <- function(expr) {
  new_rows_formula(expr, baseenv())
}

resolve_rows <- function(rows, table_body, arg = "rows") {
  n <- nrow(table_body)
  if (is.null(rows)) {
    return(rep(TRUE, n))
  }
  if (inherits(rows, "formula")) {
    if (length(rows) != 2L) {
      abort("The `", arg, "` argument must be a one-sided formula, e.g. `~ row_type == \"label\"`.")
    }
    mask <- c(as.list(table_body), list(.data = table_body))
    res <- eval(rows[[2]], envir = mask, enclos = environment(rows) %||% baseenv())
    return(as_row_mask(res, n, arg))
  }
  if (is.function(rows)) {
    return(as_row_mask(rows(table_body), n, arg))
  }
  as_row_mask(rows, n, arg)
}

as_row_mask <- function(res, n, arg) {
  if (is.numeric(res)) {
    if (any(res < 1L | res > n, na.rm = TRUE)) {
      abort("Row positions in the `", arg, "` argument must be between 1 and ", n, ".")
    }
    out <- logical(n)
    out[res[!is.na(res)]] <- TRUE
    return(out)
  }
  if (!is.logical(res)) {
    abort("The `", arg, "` argument must evaluate to a logical vector, not ", class_label(res), ".")
  }
  if (length(res) == 1L) {
    res <- rep(res, n)
  }
  if (length(res) != n) {
    abort(
      "The `", arg, "` argument must evaluate to a logical vector of length ", n,
      " (the number of rows in `x$table_body`), not ", length(res), "."
    )
  }
  res & !is.na(res)
}
