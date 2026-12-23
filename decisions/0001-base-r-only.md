# 0001. Base R internals, `lt` as the only Import

Date: 2026-08-21

## Context

The reason for the package is install weight. gtsummary has 62 recursive dependencies beyond base R (68 counting the base packages; CRAN, August 2026), most of them arriving through gt (sass, V8 via juicyjuice, htmlwidgets). `lt` has one, `xfun`. A summary-table package that brought rlang, dplyr, tidyselect, glue and cli back in would still be lighter than gt, but it would no longer be in `lt`'s spirit, and it would make "how light is it?" a harder story to tell.

## Decision

`Imports:` contains `lt`, `stats` and `utils` only. All argument parsing, selection, statistics, formatting and templating are written in base R. Optional integrations use R's delayed S3 registration (`S3method(knitr::knit_print, ltsummary)` via roxygen's `@exportS3Method`), so knitr and xfun stay in `Suggests`; `pkgdown_print.ltsummary` is a plain export that pkgdown finds through S3 dispatch, as gtsummary does. The vendored rlang `s3_register()` standalone was tried and rejected because it calls `rlang::` when rlang is installed, which R CMD check reports as an undeclared import. gtsummary itself is a `Suggests`-only test oracle.

## Consequences

- Column selection cannot use tidyselect. A small base-R `eval_select()` supports bare names, strings, `c()`, negation, the `all_*()` selectors and a documented subset of tidyselect helpers (see 0003).
- `{mean} ({sd})` templates are expanded by an internal substitution function, not glue.
- Error messages use `stop(..., call. = FALSE)` and name the offending argument; no cli formatting.
- The summary statistics and hypothesis tests are re-implemented from `stats`. Parity with gtsummary is enforced by tests rather than by sharing code (see 0004).

## Addendum (2026-12-23): what the docs say a dependency costs

The README and the validation article used to say that every package in the dependency tree needs a risk assessment of its own. The R Validation Hub paper says otherwise: the packages a user loads are assessed, and the accuracy of what they import counts as verified through them (sections 4.3, 6.1 and 7). The docs now name the cost the paper does describe (section 4.2), which is installing the tree, pinning it, keeping its versions compatible and putting every upgrade through change control.

The counts beyond the packages that come with R, from CRAN on this date, are 2 for ltsummary (lt 1.0 and xfun) and 68 for gtsummary 2.7.0. The validation article shows the code.
