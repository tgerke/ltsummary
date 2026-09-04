# 0021. API target: gtsummary 2.6.1

Date: 2026-09-04

## Context

gtsummary 2.6.0 (CRAN 2026-08-25) and 2.6.1 (2026-09-04) followed the 2.5.1
release that `0008` targets, and lt 0.4 (2026-09-01) followed lt 0.3. Per
`0008`, a new gtsummary release is adopted deliberately: survey its NEWS,
adopt changed defaults and new functions in a minor release, move the pin.

The survey (NEWS and the NAMESPACE diff between the two releases) found no
deprecations and no changed table defaults; the parity suite passes against
2.6.1 without a code change. The additions are:

- `add_difference(levels =)` on `tbl_summary`, choosing and ordering the two
  `by` levels compared, with a "Difference: A - B" header footnote.
- `add_difference()` methods for the hierarchical tables (rate differences,
  computed upstream by `cards::diff_ard_hierarchical()`).
- `sort_hierarchical(by_level =)`, restricting the descending sums to one
  `by` level.
- `without_gtsummary_theme()`.
- `modify_abbreviation()` in its released form: `prefix` is a length-two
  singular/plural vector, `sep1` and `sep2` default to `NULL` and resolve
  through the theme elements `modify_abbreviation-arg:prefix`, `:sep1` and
  `:sep2`, and the built-in prefix is the only one translated. `0008` adopted
  the development version early with a single-string `prefix`.
- Translations: French revised, Bosnian added as `"ba"`.
- `modify_footnote_symbol()`, `remove_footnote_symbol()` and the
  `pkgwide-chr:footnote_symbol` element; `save_flex_docx()`; a list argument
  to `as_hux_xlsx()`; matrix input to the `style_*()` functions (ltsummary's
  already preserve dimensions).

lt 0.4 formats numbers to significant digits (`lt_format(sig_digits =)`) and
shows an em dash for `NA` cells by default, a runtime default changed with
`options(lt.missing =)` or `lt_sub(missing =)`. Its `lt.js` still renders one
row of spanning headers; the development version (0.5) reorders a spanner's
columns into display order but does not stack rows.

## Decision

- The public API, defaults and output strings follow gtsummary 2.6.1. The
  parity pin in `Suggests` and the skips in the parity tests move to 2.6.1.
- Adopted in 0.8.0: `add_difference(levels =)`, the `tbl_hierarchical` method
  of `add_difference()` (counting directly, as `0020` does for the tables),
  `sort_hierarchical(by_level =)`, `without_ltsummary_theme()`, the released
  `modify_abbreviation()` semantics with the three theme elements, and the
  2.6.1 translation table.
- Two deferrals ride along because they need nothing outside base R:
  `add_significance_stars()`, which also completes the
  `theme_ltsummary_journal("qjecon")` regression element, and `add_vif()`,
  computing `car::vif()`'s generalized variance inflation factors in base R
  with car in `Suggests` as the test oracle, the `add_global_p()` precedent.
- Not mirrored: `save_flex_docx()` (flextable and officer), the footnote
  symbol functions and element (lt numbers footnotes itself, as `0008`
  records), the `tbl_ard_hierarchical` method (ARD family), and the `plot()`
  method (ggstats).
- lt 0.4 needs no change. `as_lt()` blanks every `NA` cell in
  `flatten_table_body(indent = TRUE)` before the body reaches lt, so lt's
  em dash never applies and rendering is identical under 0.3 and 0.4; a test
  in `test-as_lt.R` guards the blanking. `Imports: lt (>= 0.3)` stays, and
  `0009` stands.

## Consequences

- Comments in `R/` that say "observed in gtsummary 2.5.1" stay: they record
  where a behaviour was observed, and the observation remains true. Only the
  statements of the target move to 2.6.1.
- `modify_abbreviation(prefix =)` changes shape from a string to a length-two
  vector, the one user-visible change of the retarget; NEWS says so.
- The next gtsummary release goes through the same survey before the pin
  moves again.
