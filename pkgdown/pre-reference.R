# pkgdown runs this file before the examples of the reference pages. lt has no
# pkgdown_print() method, so the tables of ?as_lt would be missing from the site;
# show them the way pkgdown_print.ltsummary() in R/print.R shows ours.
registerS3method(
  "pkgdown_print", "lt_tbl",
  function(x, visible = TRUE) {
    if (!visible) {
      return(invisible())
    }
    html <- paste0(
      '<div style="font-family: var(--bs-body-font-family, sans-serif); white-space: normal; line-height: normal;">',
      format(x, fragment = TRUE, inline_assets = TRUE, assets = TRUE), "</div>"
    )
    structure(html, html = TRUE, class = c("html", "character"))
  },
  envir = asNamespace("pkgdown")
)
