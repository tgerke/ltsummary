# 0005. Vignettes use knitr + rmarkdown

Date: 2026-08-21

## Context

`lt` itself suggests litedown, which is lighter than rmarkdown and would be the most consistent choice. The package author writes in Quarto. pkgdown 2.1.3 renders vignettes through rmarkdown regardless of the declared engine and has no litedown support.

## Decision

`VignetteBuilder: knitr` with `.Rmd` vignettes. knitr and rmarkdown are in `Suggests` only, so the runtime footprint is unaffected. Quarto's knitr engine means chunk conventions transfer to the author's day-to-day reports.

## Consequences

- Tables render in vignettes with no extra code because lt registers `knit_print.lt_tbl` and ltsummary registers `knit_print.ltsummary`.
- Revisit if pkgdown gains litedown support.
