#' Print and render ltsummary tables
#'
#' @description
#' Printing an ltsummary object converts it with [as_lt()] and prints the lt
#' table: in an interactive session it opens in the viewer, and in knitr, R
#' Markdown, Quarto and litedown documents it renders as HTML. The methods
#' for `knitr::knit_print()`, `xfun::record_print()` (litedown) and
#' `pkgdown::pkgdown_print()` are registered when those packages are loaded.
#'
#' For Word, PDF or typst output from Quarto, set
#' `options(lt.lt_static = list(fragment = TRUE, css = FALSE))` before the
#' first table; lt then emits a static HTML table that Quarto converts to a
#' native one. The indentation is lost on the way, and in Word and LaTeX the
#' bold and italic cells are too. The article linked below shows what each
#' format keeps.
#'
#' The `"data.frame"` print engine prints the formatted data frame from
#' [as.data.frame.ltsummary()] instead, which is useful in the console and in plain
#' text output.
#'
#' @param x (`ltsummary`)\cr An ltsummary object.
#' @param print_engine (`string`)\cr `"lt"` (the default) or `"data.frame"`.
#'   The default can be changed with `options(ltsummary.print_engine = "data.frame")`.
#' @param ... Passed to the underlying print method.
#'
#' @return `x`, invisibly.
#' @family output
#' @seealso The
#'   [Quarto and R Markdown article](https://tgerke.github.io/ltsummary/articles/quarto.html)
#'   for output formats.
#' @export
#' @examples
#' tbl <- trial |>
#'   tbl_summary(by = trt, include = c(age, grade))
#'
#' # Example 1 ----------------------------------
#' # in the console, or when no browser is at hand
#' print(tbl, print_engine = "data.frame")
#'
#' # Example 2 ----------------------------------
#' # the HTML behind the rendered table
#' substr(format(tbl), 1, 60)
#' \donttest{
#' # Example 3 ----------------------------------
#' # the default: open the table in the viewer
#' tbl
#' }
print.ltsummary <- function(x, print_engine = c("lt", "data.frame"), ...) {
  if (missing(print_engine)) {
    print_engine <- theme_element(
      "pkgwide-str:print_engine", getOption("ltsummary.print_engine", "lt")
    )
  }
  print_engine <- arg_match(print_engine, c("lt", "data.frame"))
  if (print_engine == "data.frame") {
    print(as.data.frame(x), row.names = FALSE, ...)
  } else if (isTRUE(getOption("knitr.in.progress"))) {
    # explicit print() while knitting, e.g. in a loop with results = "asis":
    # write the HTML into the document instead of opening a viewer
    cat(knitr::knit_print(as_lt(x)), "\n")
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

# pkgdown passes the visible value of each example through pkgdown_print();
# returning the HTML lets the table show in the reference pages.
#' @rdname print.ltsummary
#' @param visible (`scalar logical`)\cr Whether the value was visible.
#' @exportS3Method pkgdown::pkgdown_print
pkgdown_print.ltsummary <- function(x, visible = TRUE) {
  if (!visible) {
    return(invisible())
  }
  # pkgdown places example output inside <pre><code>; reset what it inherits
  html <- paste0(
    '<div style="font-family: var(--bs-body-font-family, sans-serif); white-space: normal; line-height: normal;">',
    format(as_lt(x)), "</div>"
  )
  structure(html, html = TRUE, class = c("html", "character"))
}
