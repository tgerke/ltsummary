#' Print and render ltsummary tables
#'
#' Printing an ltsummary object converts it with [as_lt()] and prints the
#' resulting lt table, which opens in the viewer in an interactive session and
#' renders as HTML in knitr, R Markdown, Quarto and litedown documents. The
#' `"data.frame"` engine prints the formatted data frame instead, which is
#' useful in the console.
#'
#' @param x (`ltsummary`)\cr An ltsummary object.
#' @param print_engine (`string`)\cr `"lt"` (the default) or `"data.frame"`.
#'   The default can be set with `options(ltsummary.print_engine = )`.
#' @param ... Passed to the underlying print method.
#'
#' @return `x`, invisibly.
#' @family output
#' @export
#' @examples
#' tbl <- tbl_summary(trial, include = c(age, grade))
#' print(tbl, print_engine = "data.frame")
#' \donttest{
#' tbl
#' }
print.ltsummary <- function(x, print_engine = c("lt", "data.frame"), ...) {
  if (missing(print_engine)) {
    print_engine <- getOption("ltsummary.print_engine", "lt")
  }
  print_engine <- arg_match(print_engine, c("lt", "data.frame"))
  if (print_engine == "data.frame") {
    print(as.data.frame(x), row.names = FALSE, ...)
  } else {
    print(as_lt(x), ...)
  }
  invisible(x)
}

#' @rdname print.ltsummary
#' @param fragment,inline_assets,assets Passed to `lt`'s `format()` method;
#'   see `?lt::lt` for details.
#' @return `format()` returns the HTML of the table as a character string.
#' @export
format.ltsummary <- function(x, fragment = TRUE, inline_assets = TRUE, assets = TRUE, ...) {
  format(as_lt(x), fragment = fragment, inline_assets = inline_assets, assets = assets, ...)
}

#' @rdname print.ltsummary
#' @exportS3Method knitr::knit_print
knit_print.ltsummary <- function(x, ...) {
  knitr::knit_print(as_lt(x), ...)
}

#' @rdname print.ltsummary
#' @exportS3Method xfun::record_print
record_print.ltsummary <- function(x, ...) {
  xfun::record_print(as_lt(x), ...)
}

# pkgdown calls print() on the visible value of each example; returning the
# HTML lets the table show in the reference pages. Found by S3 dispatch on the
# search path, as gtsummary does, so pkgdown need not be declared.
#' @rdname print.ltsummary
#' @param visible (`scalar logical`)\cr Whether the value was visible.
#' @export
pkgdown_print.ltsummary <- function(x, visible = TRUE) {
  if (!visible) {
    return(invisible())
  }
  structure(as.character(format(as_lt(x))), html = TRUE, class = c("html", "character"))
}
