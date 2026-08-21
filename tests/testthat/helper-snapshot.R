snap_body <- function(x) {
  testthat::local_reproducible_output(width = 200)
  print(as.data.frame(x$table_body), right = FALSE, row.names = FALSE)
}

snap_styling <- function(x, element) {
  testthat::local_reproducible_output(width = 200)
  df <- x$table_styling[[element]]
  if ("rows" %in% names(df)) df$rows <- vapply(df$rows, function(r) if (is.null(r)) "NULL" else deparse1(r), character(1))
  if ("fmt_fun" %in% names(df)) df$fmt_fun <- vapply(df$fmt_fun, function(f) class(f)[1], character(1))
  print(df, right = FALSE, row.names = FALSE)
}
