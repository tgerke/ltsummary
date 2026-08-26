## Resubmission

The incoming pre-tests of the previous submission raised two NOTEs, both
fixed here:

* Four Rd files had a \concept entry containing commas ("stack, merge and
  stratify"), which indexes as several terms. The concept is renamed
  "stack and merge".
* Six Rd files had \arguments without \usage. These pages document how a
  generic such as add_p() behaves on a particular table class and have no
  function of their own, so the argument descriptions now live in a
  regular "Arguments" section instead of \arguments.

## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission.

## Test environments

* local macOS (aarch64), R 4.5.2
* GitHub Actions: macOS (release), Windows (release), Ubuntu (devel, release, oldrel-1)
* win-builder (devel)

## Notes

The package mirrors the interface of 'gtsummary' and renders with 'lt'.
When 'gtsummary' (>= 2.5.1) is installed, the test suite compares output
against it cell for cell; without it those tests skip.
