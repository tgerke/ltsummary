## R CMD check results

0 errors | 0 warnings | 1 note

* checking HTML version of manual ... NOTE
  Skipping checking HTML validation: 'tidy' doesn't look like recent enough
  HTML Tidy.

  This is about the version of 'tidy' on the local machine.

## Test environments

* local macOS (aarch64), R 4.6.1
* GitHub Actions: macOS (release), Windows (release), Ubuntu (devel, release, oldrel-1)
* win-builder (devel)

## Notes

The package mirrors the interface of 'gtsummary' and renders with 'lt'.
When 'gtsummary' (>= 2.7.0) is installed, the test suite compares output
against it cell for cell; without it those tests skip.
