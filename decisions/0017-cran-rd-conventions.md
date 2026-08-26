# 0017. Rd conventions for the CRAN incoming checks

Date: 2026-08-26

## Context

The 0.6.0 incoming pre-tests raised two NOTEs. r-devel flags `\keyword` and
`\concept` entries containing `,`, `;`, tab or newline as likely indexing
several terms, and it flags Rd files that have `\arguments` without `\usage`.
The six flagged files (`add_n_regression`, `add_n_survfit`,
`add_nevent_survfit`, `add_p_continuous`, `add_p_cross`, `add_p_survfit`) are
doc-only `@name` topics describing how a generic such as `add_p()` behaves on
a particular table class. Because dispatch is internal (`decisions/0002`,
`decisions/0010`), there is no function to generate `\usage` from, and adding
one by hand would duplicate the generic's alias and mismatch its formals.

## Decision

- `@family` names contain no commas or semicolons. The four `tbl_merge` /
  `tbl_stack` / `tbl_strata` / `tbl_strata_nested_stack` pages use
  `@family stack and merge`.
- Doc-only method pages describe their arguments in a
  `@section Arguments:` markdown bullet list, not `@param`. New method pages
  follow the same pattern.
- A consequence: such pages cannot be an `@inheritParams` source.
  `add_nevent()` states its `x` and `location` params directly instead of
  inheriting them from `add_n_regression`.

## Consequences

- `?add_p_survfit` and friends still document every argument; the section
  renders as an itemized list rather than the standard arguments table.
- Real exported functions keep ordinary `@param` documentation.
