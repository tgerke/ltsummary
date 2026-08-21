# 0006. The example dataset is called `trial`

Date: 2026-08-21

## Context

gtsummary ships a simulated `trial` data frame that every example in its documentation uses. Reusing the name means gtsummary examples port to ltsummary verbatim. The cost is a masking message when both packages are attached.

## Decision

Ship `ltsummary::trial`, simulated in `data-raw/trial.R` with a fixed seed, with the same column names, types and `label` attributes as gtsummary's (`trt`, `age`, `marker`, `stage`, `grade`, `response`, `death`, `ttdeath`). The values are different; only the schema is shared.

## Consequences

- Parity tests use `gtsummary::trial` explicitly on both sides so the data is identical.
- The migration article namespaces the two datasets when it shows them side by side.
