# Numeric columns are rounded so the snapshot does not depend on the last
# digits of a platform's arithmetic.
snap_body <- function(x, digits = 4) {
  testthat::local_reproducible_output(width = 200)
  body <- as.data.frame(x$table_body)
  for (col in names(body)) {
    if (is.numeric(body[[col]])) body[[col]] <- signif(body[[col]], digits)
  }
  print(body, right = FALSE, row.names = FALSE)
}

snap_styling <- function(x, element) {
  testthat::local_reproducible_output(width = 200)
  df <- x$table_styling[[element]]
  if ("rows" %in% names(df)) df$rows <- vapply(df$rows, function(r) if (is.null(r)) "NULL" else deparse1(r), character(1))
  if ("fmt_fun" %in% names(df)) df$fmt_fun <- vapply(df$fmt_fun, function(f) class(f)[1], character(1))
  print(df, right = FALSE, row.names = FALSE)
}

# The lt spec (JSON) behind a table; these snapshots may change when lt does
snap_lt <- function(x, ...) {
  cat(format(as_lt(x, ...), assets = FALSE))
}
