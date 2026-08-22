# 0011. Survival tables re-evaluate the survfit call where the table is built

Date: 2026-08-22

## Context

gtsummary's `tbl_survfit()` is an S3 generic with `survfit`, `list` and `data.frame` methods (0010 explains why ltsummary cannot define methods of those names). Its `add_p()` and `add_n()` do not use the `survfit` object directly: they extract the `formula` and `data` arguments of the `survfit()` call and evaluate them from inside gtsummary's namespace, so a data frame that is not visible from the global environment makes both functions fail, and a formula stored in a variable makes `tbl_survfit()` itself fail. The estimates come from cardx, which reads `summary.survfit()` and `quantile.survfit()`.

## Decision

`tbl_survfit()` is one plain function that accepts the three kinds of input. The estimates are read from `summary(survfit0(x), times, extend = TRUE)` and `quantile(x, probs)` in the survival package, which stays in Suggests: a `survfit` object cannot exist without it.

The formula and data of each `survfit()` call are evaluated once, when `tbl_survfit()` is called, in the caller's environment, and kept in `x$models`. A formula held in a variable therefore works, and so does a data frame local to the calling function. When either cannot be evaluated the table is still built (the variable name stands in for the label) and `add_p()` stops with a message pointing to `?tbl_survfit_errors`. With a data frame as input the models are built with the data frame inlined in the call, as gtsummary does, so they are always re-evaluable.

`add_n()` reports `sum(x$n)` of the `survfit` object rather than the row count of `model.frame(formula, data)`: the two agree unless the call used `subset`, where the object is right and the model frame is not. `add_nevent()` reports `sum(x$n.event)`. The test statistics are the ones broom reports for gtsummary: `survdiff()`'s chi-square with degrees of freedom counted over the strata with a positive expected count, and the likelihood ratio, Wald and score tests of `summary.coxph()`.

The header gains `modify_stat_time` and `modify_stat_prob` columns so `{time}` and `{prob}` work in `label_header` and `modify_header()`; `update_table_styling()` carries any `modify_stat_*` column a table class adds.

## Consequences

- `tbl_survfit()`, `add_p()`, `add_n()`, `add_nevent()` and `inline_text()` match gtsummary cell for cell on `trial`, including competing-risks models, `type = "risk"` and `"cumhaz"`, and every test; the parity block skips without survival.
- Three deliberate differences, all supersets: a `test` formula list may name models outside `include`; `test.args` accepts the per-variable formula list gtsummary documents but rejects; `{p.value}` may appear in an `inline_text()` pattern next to the estimates. For `probs`, an estimate that is not reached shows the `missing` text in a pattern, where gtsummary shows `NA`.
- The `survfit` objects are kept whole in `x$inputs$x`, so a table built from a data frame carries a copy of the data in each model's call.
