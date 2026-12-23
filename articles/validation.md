# Validation and regulatory use

This article collects the facts a risk assessor needs when qualifying
ltsummary for a validated statistical computing environment: what the
package depends on, how its statistics are tested, and where the
evidence lives. It does not claim the package is “validated”. Validation
attaches to a sponsor’s environment and process, not to a package, and
the assessment is the sponsor’s to make.

## The regulatory frame

FDA’s Statistical Software Clarifying Statement (May 2015) settles the
threshold question: no specific software is required for statistical
analyses, and none is certified. The statement creates one affirmative
obligation, to document the software name, version, and build in the
submission, and points to ICH E9 for the rest: the software should be
reliable, and documentation of software testing procedures should be
available.

What “reliable” means in practice comes from risk-based qualification of
the computing environment. For R, the reference approach is the R
Validation Hub’s white paper (*A Risk-based Approach for Assessing R
package Accuracy within a Validated Infrastructure*, 2020). Base R and
the recommended packages are treated as low risk on the strength of the
R Foundation’s documented development process; qualify the installation
rather than re-validate the code. Every contributed package that users
load themselves needs a documented risk assessment covering its purpose,
maintenance practice, community usage, and testing. The packages it
imports do not need assessments of their own, because the paper counts
their accuracy as verified through the package that uses them.

The imports still have to be managed. The paper warns that installing
one package can bring in more than a hundred others, and that a single
incompatible version among them stops the package you want from
installing. A larger dependency tree therefore costs maintenance: more
packages to install, to keep compatible with each other, to pin, and to
put through change control when one of them is upgraded.

## The dependency footprint

ltsummary imports `lt`, `stats`, and `utils`. Two packages beyond the
ones that come with R are enough to install it: `lt`, and `xfun`, which
lt imports. The package index on CRAN gives the count. ltsummary is not
on CRAN itself, so the code starts from lt:

``` r

db <- available.packages(repos = "https://cloud.r-project.org")
deps <- tools::package_dependencies(
  c("lt", "gtsummary"), db = db,
  which = c("Depends", "Imports", "LinkingTo"), recursive = TRUE
)
base <- rownames(installed.packages(priority = "base"))
lengths(lapply(deps, setdiff, base))
#>        lt gtsummary
#>         1        68
```

That was the result on 23 December 2026, with lt 1.0 and gtsummary
2.7.0. lt is R and JavaScript, and the only compiled code below
ltsummary is a little C in xfun, for base64 encoding and random numbers.
The 68 packages below gtsummary include several that carry C and C++
code (cpp11, Rcpp, stringi, V8, curl). For the functions they share, the
two packages build the same tables; what differs is how many packages
the environment has to install, pin and keep compatible through every
upgrade.

Every statistic ltsummary reports is computed in base R, almost entirely
through `stats`, with two exceptions at run time. The survival package
(a recommended package, inside the Hub’s trusted set) fits the survival
curves and Cox models behind
[`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md),
the event-time rows of
[`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md)
and the `rift_survival_*()` estimators. And broom, when it is installed,
tidies regression models of classes other than `lm`, `glm` and `coxph`.

## How the statistics are tested

The testing policy is recorded in
[`decisions/0016`](https://github.com/tgerke/ltsummary/blob/main/decisions/0016-test-oracles.md)
and separates two kinds of claim.

Quantities (estimates, confidence limits, p-values, counts) are tested
against independent oracles executed inside the test: a `stats::` or
`survival::` call, or hand arithmetic written out in a comment. A
regression table’s cells are compared to
[`coef()`](https://rdrr.io/r/stats/coef.html),
[`confint()`](https://rdrr.io/r/stats/confint.html), and
[`vcov()`](https://rdrr.io/r/stats/vcov.html) on a refit of the same
model; a p-value column is compared to the matching
[`t.test()`](https://rdrr.io/r/stats/t.test.html) or
[`fisher.test()`](https://rdrr.io/r/stats/fisher.test.html); a
Kaplan-Meier cell is compared to `summary(survfit(...))`. The review
criterion is that every expected number can be checked without any other
table package installed. Where gtsummary hands a statistic to another
package, that package is installed as a second oracle in Suggests and
compared directly: smd for the standardized mean difference, car for the
variance inflation factors and effectsize for the effect sizes. The
results tables of
[`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md)
follow the same rule: sandwich for the HC0 covariance, risks for the
risk ratios and differences, cardx for the survival difference and the
incidence rate, and rifttable for every cell of its own article designs.

Formatting rules (how many decimals, when “\<0.001” appears) are tested
against the documented rounding rules, with the boundary cases
hand-derived in decimal arithmetic and annotated in the test.

Two further layers back this up. Snapshot tests pin the full numeric
body of each table type as a regression net, and a live parity suite
compares ltsummary’s output cell for cell against gtsummary 2.7.0 across
a configuration matrix whenever gtsummary is installed, and a second one
against rifttable 0.7.3 whenever rifttable is. The parity suite is
compatibility evidence, not accuracy evidence: it shows the two packages
agree on the displayed convention, while the oracle tests carry the
claim that the numbers are right.

GitHub Actions runs `R CMD check`, and with it the suite, on every push
to the main branch and every pull request, on macOS, Windows, and three
R versions on Ubuntu; an error or a warning fails the run. The local
check before each commit is stricter and fails on a note as well.
Coverage is checked before each release against a 90% target, with 100%
required for the formatting and summary-statistic engines.

## For a package risk assessment

Inputs an assessor will want:

- **Purpose**: statistical summary tables; the package computes
  statistics, so under the Hub model it warrants assessment by a
  statistician.
- **Testing**: the oracle policy above. The test suite is part of the
  source package (`tests/testthat/`). Installing the package does not
  run it, and `R CMD check` on the source package does, so it can be
  rerun in the environment being qualified. Comparisons with packages
  listed in Suggests are skipped where those are not installed.
- **Maintenance**: development happens in the open at
  [github.com/tgerke/ltsummary](https://github.com/tgerke/ltsummary),
  with design decisions recorded as numbered entries in `decisions/` and
  behavior pinned to gtsummary 2.7.0
  ([`decisions/0008`](https://github.com/tgerke/ltsummary/blob/main/decisions/0008-api-version-target.md)
  and
  [`decisions/0024`](https://github.com/tgerke/ltsummary/blob/main/decisions/0024-gtsummary-2-7-0-retarget.md)).
- **Community usage**: low. The package is new, and on this Hub
  criterion it scores below gtsummary, which is widely used. A sponsor
  choosing between the two is weighing a smaller tree to maintain (2
  packages against 68) against a longer history of use, and the
  assessment should say so.

For the submission record itself, document the package version with
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html) output as
usual, and pin the environment (renv or an equivalent lockfile) so the
table code reruns against the same versions.

## Tables in a submission document

The eCTD technical specifications call for PDF documents, and FDA’s
[*Portable Document Format (PDF)
Specifications*](https://www.fda.gov/files/drugs/published/Portable-Document-Format-Specifications.pdf)
(v4.1, September 2016, nonbinding) say what a PDF should look like. lt
renders HTML, so a table reaches a PDF by one of two routes; the [Quarto
and R Markdown
article](https://tgerke.github.io/ltsummary/articles/quarto.md) has the
code for both.

For a report or an appendix, write a Quarto document, set
`options(lt.lt_static = list(fragment = TRUE, css = FALSE))` before the
first table, and render to PDF, either through LaTeX or with
`format: typst`, which needs no LaTeX installation. Quarto converts each
baked HTML table into a native table (a `longtable` in LaTeX, so a long
table paginates with its header repeated). The conversion drops the
indentation of the levels under a variable and, through LaTeX, the bold
or italics that
[`bold_labels()`](https://tgerke.github.io/ltsummary/reference/bold_italicize_labels_levels.md)
and its relatives add; typst keeps those. Column headers are bold in
both. Check a rendered table for that before it goes into a submission.
Without the option the table is absent from the PDF, with no warning.

For a table as a file of its own,
`lt::lt_export(as_lt(tbl), "table.pdf")` writes a vector PDF through a
headless Chromium-based browser, cropped to the table by default or on
letter-size pages with `crop = FALSE`.

Against the PDF specification:

- Version: 1.4 through 1.7 is acceptable. LaTeX writes 1.5 or 1.7
  depending on the installation, typst 1.7, the browser 1.4.
- Text searchable, no JavaScript: all routes. The static table carries
  none of lt’s JavaScript.
- Page size 8.5 by 11 inches, left margin at least 3/4 inch, other
  margins at least 3/8 inch: the Quarto route takes the document’s page
  setup. A cropped browser export is sized to the table and is meant to
  be placed into a document, not submitted as one; with `crop = FALSE`
  the browser prints letter-size pages, and an `@page` rule in a
  stylesheet sets the margins (the article shows one).
- Fonts: any font outside a short list of standard ones (Times New
  Roman, Arial, Courier New, Symbol and Zapf Dingbats) has to be
  embedded in full, with all of its characters. Every route here embeds
  only the characters the document uses, so set the document in a
  standard font and the question does not come up. For an exported file,
  name the font in a stylesheet, as the article shows; lt 1.0 otherwise
  uses a serif stack (Cambria, Georgia, Noto Serif). In a Quarto
  document, set `mainfont: "Times New Roman"`, and for LaTeX also
  `sansfont: "Arial"`, which the headings use.
- Sizes: 9 to 12 point, with 9 to 10 for tables, 10 for footnotes, and
  12-point Times New Roman for narrative text, which the ICH M4 General
  Principles recommend too. lt’s sizes are relative to the browser
  default of 16 pixels, so cells are 12 point and footnotes about 10; a
  stylesheet brings cells to 10.
- Navigation: documents of five pages or more need a table of contents
  and bookmarks. Quarto’s PDF and typst formats provide both with
  `toc: true`.

Two runtime dependencies belong in the environment qualification
although neither is an R package: baking the static table needs Node.js
or a Chromium-based browser, and `lt_export()` to PDF or PNG needs the
browser. Record the version next to the
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html) output.

## Scope limits

The statistical scope is the gtsummary interface for data frames:
[`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md),
[`tbl_continuous()`](https://tgerke.github.io/ltsummary/reference/tbl_continuous.md),
[`tbl_cross()`](https://tgerke.github.io/ltsummary/reference/tbl_cross.md),
the hierarchical tables,
[`tbl_likert()`](https://tgerke.github.io/ltsummary/reference/tbl_likert.md),
[`tbl_wide_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_wide_summary.md),
[`tbl_custom_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_custom_summary.md),
the regression tables for `lm`, `glm`, and `coxph`,
[`tbl_survfit()`](https://tgerke.github.io/ltsummary/reference/tbl_survfit.md),
and their add-on functions.
[`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md)
and the `rift_*()` estimators come on top of that and follow the
rifttable package. Survey designs, multiply-imputed models, and mixed
models are out of scope, and the [migration
article](https://tgerke.github.io/ltsummary/articles/migrating-from-gtsummary.md)
lists every function that is deliberately not mirrored. Where
ltsummary’s behavior departs from gtsummary on purpose (upstream bugs it
fixes rather than reproduces), the departure is recorded in `decisions/`
and in the migration article.
