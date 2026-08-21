#' @export
print.ltsummary <- function(x, ...) {
  print(x$table_body[, cols_to_show(x), drop = FALSE], row.names = FALSE, ...)
  invisible(x)
}
