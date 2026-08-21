# The markdown subset gtsummary's defaults rely on (decisions/0007): bold,
# italics and line breaks. Everything is HTML-escaped first, so user text that
# happens to contain `<` renders literally.

escape_html <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  gsub("\"", "&quot;", x, fixed = TRUE)
}

md_to_html <- function(x) {
  x <- escape_html(x)
  x <- gsub("\\*\\*(.+?)\\*\\*", "<strong>\\1</strong>", x, perl = TRUE)
  x <- gsub("(?<![[:alnum:]*])\\*(?!\\s)(.+?)(?<!\\s)\\*(?![[:alnum:]*])", "<em>\\1</em>", x, perl = TRUE)
  x <- gsub("(?<![[:alnum:]])_(?!\\s)(.+?)(?<!\\s)_(?![[:alnum:]])", "<em>\\1</em>", x, perl = TRUE)
  gsub("[ \t]*\n", "<br>", x)
}

strip_markdown <- function(x) {
  x <- gsub("\\*\\*(.+?)\\*\\*", "\\1", x, perl = TRUE)
  x <- gsub("(?<![[:alnum:]*])\\*(?!\\s)(.+?)(?<!\\s)\\*(?![[:alnum:]*])", "\\1", x, perl = TRUE)
  x <- gsub("(?<![[:alnum:]])_(?!\\s)(.+?)(?<!\\s)_(?![[:alnum:]])", "\\1", x, perl = TRUE)
  gsub("[ \t]*\n", " ", x)
}

# Text destined for lt: raw HTML is wrapped in I() so lt does not escape it.
interpret_text <- function(x, interpret = c("md", "html", "none")) {
  interpret <- match.arg(interpret)
  if (is.null(x) || length(x) == 0L) {
    return(x)
  }
  switch(interpret,
    md = I(md_to_html(x)),
    html = I(x),
    none = x
  )
}
