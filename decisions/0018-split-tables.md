# 0018. The split-table object

Date: 2026-08-27

## Context

`tbl_split_by_rows()` and `tbl_split_by_columns()` return a list of tables. gtsummary gives that list the class `c("tbl_split", "list")` and registers `print.tbl_split`. `print` is a base generic: S3 registrations for it from every attached package land in one method table keyed by class name, so if ltsummary also registered `print.tbl_split`, whichever package loaded last would print both packages' split objects.

## Decision

The split object carries `c("ltsummary_split", "tbl_split", "list")`, and every method is registered on the head class: `print.ltsummary_split()`, plus `knit_print`, `record_print` and `pkgdown_print` methods so a split renders in knitr, litedown and pkgdown documents (gtsummary registers none of these; its splits print console output into documents). Dispatch always finds ltsummary's method first, gtsummary's objects never match it, and `inherits(x, "tbl_split")` written against gtsummary documentation still holds. Printing loops over the pieces through `print.ltsummary`, so rendering stays inside `R/as_lt.R`.

Two upstream behaviours are widened on purpose: `print()` forwards `...` to each piece (`print(x, print_engine = "data.frame")` works; upstream requires empty dots), and a removed caption is stored as `table_styling["caption"] <- list(NULL)` so the styling list keeps its element names (assigning `NULL` would delete the element, and the stack/merge tests pin those names).

## Consequences

- Dispatch is deterministic in any attach order.
- If a future gtsummary registers more `tbl_split` methods on base generics, they could catch ltsummary splits through the middle class; dropping `"tbl_split"` from the vector is the escape hatch.
- A chained split flattens to a single list and forwards only `variables` (rows) or `keys` and `groups` (columns) to the pieces, as upstream.
