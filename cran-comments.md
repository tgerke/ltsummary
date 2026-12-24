## R CMD check results

0 errors | 0 warnings | 1 note

* New submission.

  Version 0.6.0 was submitted on 2026-08-25 and stopped at the pre-tests with
  two notes about Rd files: commas in a \concept entry, and \arguments without
  \usage on six pages. Both are fixed.

## Test environments

* local macOS (aarch64), R 4.6.1
* GitHub Actions: macOS (release), Windows (release), Ubuntu (devel, release, oldrel-1)
* win-builder (devel, 2026-12-23 r91149)

## Notes

The package mirrors the interface of 'gtsummary' and renders with 'lt'. The
tests that compare its output with 'gtsummary' and 'rifttable' cell for cell
are skipped on CRAN, so that a release of either package cannot fail the checks
there. The tests that remain check the statistics against 'stats', 'survival'
or hand arithmetic.
