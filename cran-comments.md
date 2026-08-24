## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission.

## Test environments

* local macOS (aarch64), R 4.5.2
* GitHub Actions: macOS (release), Windows (release), Ubuntu (devel, release, oldrel-1)
* win-builder (devel)
* mac-builder (release)

## Notes

The package mirrors the interface of 'gtsummary' and renders with 'lt'.
When 'gtsummary' (>= 2.5.1) is installed, the test suite compares output
against it cell for cell; without it those tests skip.
