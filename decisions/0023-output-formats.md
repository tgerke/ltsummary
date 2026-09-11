# 0023. Output formats: HTML is native, documents go through Quarto, files through `lt_export()`

Date: 2026-09-09

## Context

lt renders HTML only. Its README says it targets HTML and has no LaTeX or RTF backend; PDF and PNG come from a headless Chromium-based browser through `lt::lt_export()`. Journals and regulatory submissions require PDF, and in reply to the lt announcement (Bluesky, August 2026) Frank Harrell asked whether an HTML-only table package can serve them. Every call into lt lives in `R/as_lt.R` (0001, 0018), so a second renderer would be output code outside lt and outside that file.

## Decision

Three routes, and no fourth:

- HTML is the native format. Printing in knitr, Quarto and litedown emits lt's JavaScript specification.
- Documents in Word, PDF (through LaTeX) and typst come from Quarto and lt's static table: the document sets `options(lt.lt_static = list(fragment = TRUE, css = FALSE))`, lt bakes a static `<table>`, and Quarto's HTML table conversion turns it into a native table. The conversion drops inline styles, so the indentation of levels and the bold or italics of `bold_labels()` and relatives are lost; column-header bold, values and footnotes survive. Without the option the table is silently absent from those formats, because Pandoc drops raw HTML.
- Files come from `lt::lt_export()`: HTML, a vector PDF (cropped to the table, or letter-size pages with `crop = FALSE`) or PNG.

ltsummary adds no LaTeX, RTF or Word output and no wrapper around `lt_export()`. The user-facing account of the routes, what each keeps, and how the PDF routes measure against FDA's PDF specifications is in the Quarto and validation articles.

## Consequences

- Defects in the export path are lt's to fix and are reported upstream. Two were found in lt 0.4 on macOS: a cropped PDF spilled a second page for tables with two footnote rows (fixed by rounding the measured height up, [yihui/lt#6](https://github.com/yihui/lt/pull/6)), and the documentation did not say that extra browser flags must keep `"default"` in `args`, or that a relative stylesheet path does not resolve during export.
- Restoring indentation and emphasis in the static route would mean rewriting cell text when the option is set (non-breaking spaces and `<strong>` tags, which Pandoc keeps). That changes what `as_lt()` emits and gets its own entry if it is done.
- Rendering a document needs Node.js or a Chromium-based browser for baking, and `lt_export()` needs the browser. Neither is an R dependency, so DESCRIPTION does not declare them and the validation article tells assessors to record them.

## Addendum (2026-09-11): the upstream fixes landed

yihui/lt#6 was merged on 2026-09-10 (lt 0.4.3), and yihui/lt#7 was closed on 2026-09-11 with three changes: `?lt_export` now documents that extra browser flags must keep `"default"` in `args`; [yihui/lt#8](https://github.com/yihui/lt/pull/8) makes `lt_export()` absolutize relative stylesheet paths for the render (lt 0.4.4); and [yihui/xfun#130](https://github.com/yihui/xfun/pull/130) makes `xfun::browser_print()` pass `--no-pdf-header-footer` by default for PDF (xfun 0.60.3, released as 0.61). CRAN still carries lt 0.4 and xfun 0.60, so the Quarto article keeps the instructions for those and names the development versions that remove each caveat. When lt 0.5 and xfun 0.61 are on CRAN, drop the lt 0.4 page-count caveat, the header flag and the absolute-path rule from the article, and consider `Imports: lt (>= 0.5)`; xfun stays lt's dependency, not ltsummary's (0001).
