# Quarto and R Markdown

ltsummary tables are rendered by the lt package, which builds the HTML
table in the browser from a small JSON specification. That makes HTML
output the native format, and it is the format this website uses. Other
formats are reached through lt’s static rendering or by exporting the
table to a file. This article says what works where, and how.

## Output types

| Format | How | Result |
|:---|:---|:---|
| HTML (Quarto, R Markdown, litedown) | print the table | full output |
| Word, and PDF through LaTeX (Quarto) | print the table with the static option set | native table, without the indentation and the bold or italic cells |
| PDF through typst (Quarto) | print the table with the static option set | native table, without the indentation |
| GitHub Flavored Markdown | print the table with the static option set | HTML table, without the indentation and the bold or italic cells |
| Word and PDF (R Markdown) | export to PNG and include the image | image of the full table |
| PNG, PDF and HTML files | [`lt::lt_export()`](https://rdrr.io/pkg/lt/man/lt_export.html) | full output, one page sized to the table |
| Paginated PDF file | [`lt::lt_export()`](https://rdrr.io/pkg/lt/man/lt_export.html) with `crop = FALSE` | full output on letter-size pages, header and footnotes repeated |

## HTML

Printing a table in a chunk is enough. The package registers methods for
[`knitr::knit_print()`](https://rdrr.io/pkg/knitr/man/knit_print.html)
and for litedown’s
[`xfun::record_print()`](https://rdrr.io/pkg/xfun/man/record_print.html),
so the table renders in Quarto, R Markdown and litedown documents
without any extra code.

```` markdown
```{r}
library(ltsummary)
tbl_summary(trial, by = trt, include = c(age, grade)) |> add_p()
```
````

The JavaScript and CSS that lt needs are emitted once per document, with
the first table.

## Word, PDF and typst with Quarto

lt can bake a static `<table>` instead of the JavaScript specification.
Set the `lt.lt_static` option at the top of the document and print
tables as usual; Quarto then converts the HTML table into a native Word,
LaTeX or typst table.

```` markdown
```{r}
#| include: false
options(lt.lt_static = list(fragment = TRUE, css = FALSE))
library(ltsummary)
```

```{r}
tbl_summary(trial, by = trt, include = c(age, grade)) |>
  add_p() |>
  bold_labels()
```
````

Baking the table needs Node.js or a Chromium-based browser on the
machine that renders the document; lt finds either on its own.

The conversion keeps the headers, the values and the footnotes. It loses
the indentation of the levels, and the statistics are left-aligned
instead of centered. Word and LaTeX also lose the bold of
[`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md)
and any italics, which typst keeps. This is the table above in Word:

![A Word table with the columns Characteristic, Drug A, Drug B and
p-value. The column headers are bold. Age and Grade are in plain text,
and the grades I, II and III are not indented. The two footnotes follow
the table.](images/quarto-word.png)

And in a PDF made with `format: typst`:

![The same table in a PDF. Age and Grade are bold, and the grades I, II
and III are not indented. The two footnotes follow the
table.](images/quarto-typst.png)

The option is what makes the table appear at all in these formats.
Without it the chunk emits lt’s JavaScript specification, Pandoc drops
that from Word, PDF and typst output, and the table is missing from the
document with no warning from Quarto or knitr. A `format: typst`
document renders with the same option and needs no LaTeX installation.
On a Mac without XQuartz it stops with an error from R’s
[`svg()`](https://rdrr.io/r/grDevices/cairo.html) device, with or
without a figure; `fig-format: png` in the document’s header avoids
that.

The same option makes the table render in GitHub Flavored Markdown, for
example in a README built from an R Markdown file, because GitHub
displays raw HTML tables. GitHub removes the styles from that HTML, so
the indentation, the bold or italic cells and the alignment are lost
there too. An exported image keeps them.

## Word and PDF with R Markdown

Pandoc drops raw HTML when it writes Word or LaTeX, so in R Markdown the
static option is not enough. Export the table to an image and include
it:

```` markdown
```{r, echo = FALSE}
tbl <- tbl_summary(trial, by = trt, include = c(age, grade)) |> add_p()
lt::lt_export(as_lt(tbl), "table1.png")
knitr::include_graphics("table1.png")
```
````

The image is cropped to the table and keeps every formatting feature.
`lt_export()` renders through a headless Chromium-based browser, and
cropping a PNG also needs the magick package. Without magick, lt warns
and exports the whole browser window; `crop = FALSE` with a `width` a
little larger than the table, in pixels, gives a tight image too:

``` r

lt::lt_export(as_lt(tbl), "table1.png", crop = FALSE, width = 600)
```

Alternatively, switch to Quarto for the document: the Quarto route above
gives a real table that Word users can edit.

## Images and files

[`lt::lt_export()`](https://rdrr.io/pkg/lt/man/lt_export.html) writes a
table to disk. The file extension chooses the format: `.html` for a
standalone web page, `.pdf` for a vector PDF and `.png` for an image.
PDF and PNG are rendered by a headless Chromium-based browser, which lt
finds on its own.

``` r

tbl <- tbl_summary(trial, by = trt, include = c(age, grade)) |> add_p()

lt::lt_export(as_lt(tbl), "table1.html")
lt::lt_export(as_lt(tbl), "table1.pdf")
lt::lt_export(as_lt(tbl), "table1.png", width = 500)
```

A PDF comes in two shapes. The default, `crop = TRUE`, is a single page
sized to the table, for placing the table into another document as a
figure. With `crop = FALSE` the table is printed on letter-size pages,
and the column header and the footnotes repeat on every page:

``` r

lt::lt_export(as_lt(tbl), "table1.pdf", crop = FALSE)
```

lt picks the font of an exported page, and the pick has changed between
releases: the system font in lt 0.5, a serif stack (Cambria, Georgia,
Noto Serif) in lt 1.0. Name the font you want in a stylesheet. For
`crop = FALSE`, an `@page` rule in the same stylesheet sets the page
size and margins.

``` r

# submission.css:
# @page { size: letter; margin: 0.375in 0.375in 0.375in 0.75in; }
# body { font-family: "Times New Roman", Times, serif; }
# td, th { font-size: 10pt; }
lt::lt_export(as_lt(tbl, css = "submission.css"), "table1.pdf", crop = FALSE)
```

lt 1.0 also writes `.rtf` and `.csv` files. Check one before you rely on
it: the RTF file has no numbered footnotes and loses the bold of
[`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md),
the CSV file has no title or notes at all, and in both the two lines of
a column header run together, as in `Drug AN = 95`. A spanning header
with a footnote keeps its number in the RTF file, as in `Treatment [1]`,
though the note is missing. For a table that Word users will edit, the
Quarto route keeps the footnotes.

The README of the package is built this way: the table is exported to
PNG and the image is included, which is why it shows on GitHub.

## Plain text

[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) returns
the formatted cells as a data frame, with the header labels as column
names. Print it, or pass it to
[`knitr::kable()`](https://rdrr.io/pkg/knitr/man/kable.html), when a
plain table is all that is needed. The `data.frame` print engine does
the same at the console.

``` r

tbl <- tbl_summary(trial, by = trt, include = c(age, grade)) |> add_p()
as.data.frame(tbl)
#>   **Characteristic** **Drug A**  \nN = 95 **Drug B**  \nN = 105 **p-value**
#> 1                Age          59 (51, 66)           62 (54, 71)       0.043
#> 2            Unknown                    4                     7        <NA>
#> 3              Grade                 <NA>                  <NA>         0.3
#> 4                  I             25 (26%)              37 (35%)        <NA>
#> 5                 II             40 (42%)              43 (41%)        <NA>
#> 6                III             30 (32%)              25 (24%)        <NA>
```

The header labels carry markdown (`**Drug A**`) and line breaks, which
`kable()` does not interpret, and empty cells are `NA`. Tidy both before
passing the data frame on:

``` r

df <- as.data.frame(tbl)
names(df) <- gsub("  \n", ", ", gsub("**", "", names(df), fixed = TRUE))
df[is.na(df)] <- ""
knitr::kable(df)
```

| Characteristic | Drug A, N = 95 | Drug B, N = 105 | p-value |
|:---------------|:---------------|:----------------|:--------|
| Age            | 59 (51, 66)    | 62 (54, 71)     | 0.043   |
| Unknown        | 4              | 7               |         |
| Grade          |                |                 | 0.3     |
| I              | 25 (26%)       | 37 (35%)        |         |
| II             | 40 (42%)       | 43 (41%)        |         |
| III            | 30 (32%)       | 25 (24%)        |         |

## Tips

When printing tables in a loop, use
[`print()`](https://rdrr.io/r/base/print.html) in a chunk with
`results = "asis"`:

```` markdown
```{r loop_print, results = "asis"}
for (v in c("age", "grade")) {
  tbl <- tbl_summary(trial, by = trt, include = all_of(v))
  print(tbl)
}
```
````

[`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
quotes the table in the text; the [inline_text()
tutorial](https://tgerke.github.io/ltsummary/articles/inline_text.md)
shows how.
