# ltsummary

gtsummary-style summary tables rendered with the `lt` package. The design is recorded in `decisions/`; read the relevant entry before changing a cross-cutting behaviour.

## Hard constraints

- `Imports:` is `lt`, `stats`, `utils` and nothing else. Do not add rlang, dplyr, tidyselect, glue, cli, purrr, cards, or any tidyverse package. Test-only or optional packages go in `Suggests` and are guarded with `requireNamespace()`. Methods for generics in Suggests packages use `@exportS3Method pkg::generic` (delayed registration), never `.onLoad()` tricks.
- The public API mirrors gtsummary 2.7.0: same function names, argument names, argument order, defaults, and output strings. Functions and arguments that are deprecated in gtsummary 2.7.0 are not mirrored.
- Never recall gtsummary behaviour from memory. Run the installed gtsummary (`Rscript -e 'gtsummary::...'`) or read its source, then paste the observed result into the test or the code comment.
- Every call into `lt::` lives in `R/as_lt.R`. Nothing else in the package touches lt.
- No S3 method may carry the name of a method of a gtsummary generic (`tbl_regression.default`, `add_n.tbl_regression`, `inline_text.tbl_summary`, ...): with both packages attached, gtsummary's generic finds it on the search path. Public functions are plain functions that dispatch through the internal `lts_*` generics (`decisions/0002`, `decisions/0010`).
- Base-R style: `vapply()` not `sapply()`, `stop(..., call. = FALSE)` with a message that names the argument, `%||%` is defined in `R/utils.R` (base only has it from R 4.4).

## Commands

Run non-interactively from the package root:

```r
devtools::document()                 # after any roxygen change; never edit NAMESPACE by hand
devtools::test()                     # all tests; devtools::test(filter = "style") to narrow
devtools::check(error_on = "note")   # before every commit that finishes a unit of work
devtools::build_readme()             # README.md is generated; the pre-commit hook enforces it
```

## Tests

- `tests/testthat/test-<file>.R` mirrors `R/<file>.R`.
- Known-answer tests first (tiny hand-computable data), then `expect_snapshot(snap_body(x))` on `table_body`, then a small number of lt-spec snapshots (`snap_lt(x)`). Body snapshots must never change on an lt upgrade; lt-spec snapshots may.
- Parity tests against gtsummary live in `test-parity-gtsummary.R` and skip on CRAN, and when gtsummary < 2.7.0 or broom is not installed (the regression block also needs broom.helpers).
- Review `_snaps/` diffs before accepting them.

## Git

- The user is the sole author. No `Co-Authored-By` trailers, no "Generated with" lines.
- Commit completed units of work with a clear message. Never push.
