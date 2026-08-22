# 0010. Regression tables are tidied in base R

Date: 2026-08-22

## Context

gtsummary's `tbl_regression()` hands the model to broom.helpers, which tidies it with broom (or parameters), maps coefficients to variables, adds reference and header rows and counts observations per term. broom.helpers imports dplyr, tidyr, purrr, stringr, tibble, rlang, cli and labelled. The point of ltsummary is the install footprint (0001), so that path is not available.

## Decision

`R/tidy-model.R` re-implements the parts of broom.helpers that the three supported model classes need.

- `tidy_model()` returns the columns of `broom::tidy(conf.int = TRUE)`. `lm` uses `summary()` and `confint()`; `glm` uses `summary()` and the profile-likelihood `stats::confint()`, which is what broom reports (the Wald interval of `confint.default()` differs at display precision); `coxph` uses `summary()` and Wald limits from `vcov()`, which is what broom reports because survival has no `confint()` method for `coxph`. `stats::confint.glm` exists from R 4.4; on R 4.1 to 4.3 `confint()` delegates to MASS, a recommended package. Other classes go through `tidy_fun`, or through `broom::tidy()` when broom is installed.
- `tidy_terms()` maps coefficient names to the terms of the model formula through `attr(model.matrix(x), "assign")`, reads levels from `x$xlevels` (plus logical and character variables), classifies the contrasts as broom.helpers does (treatment, SAS and sum codings get a reference row; Helmert, polynomial and custom codings keep the coefficient names), labels interaction terms by their parts joined with `" * "`, inserts a header row for every variable with two or more rows or a term named differently from the variable, and counts the observations of each term from a model matrix with the numeric variables shifted above zero (broom.helpers' terms-contribution matrix), using only positive entries so sum and Helmert codings count their own level.
- Variable labels come from the `label` attribute of the model frame. `model.frame.coxph()` drops the attribute of factors when it subsets rows, so labels missing there are taken from `model.frame.default()` on the call's data.
- `global_pvalue_fun()` reproduces `car::Anova(type = "III")`, gtsummary's default through cardx: a Wald F test on each term's coefficients for `lm`, a likelihood-ratio test from `drop1()` for `glm` with deviances scaled by the dispersion, and a likelihood-ratio test from a `survival::coxph()` refit on the model matrix for `coxph`. `type = "II"` is `drop1()` with a test statistic. Other classes get a Wald chi-square test from `vcov()`.
- `glance_fun_s3()` computes `broom::glance()`'s columns for the three classes in base R and returns `broom::glance` for anything else.

`tbl_regression()`, `tbl_uvregression()` and `glance_fun_s3()` are plain functions, not S3 generics. gtsummary's generics of the same names have `.default` (and `.data.frame`) methods, and a method with the same name in ltsummary is found by gtsummary's generic when both packages are attached, as the addendum to 0002 describes for the `tbl_summary` class. The parity tests caught this: `gtsummary::tbl_regression()` dispatched to ltsummary's method and the comparison was ltsummary against itself.

## Consequences

- The tidier supports `lm`, `glm` and `coxph` fully, including interactions, transformed terms, multi-column terms such as `splines::ns()`, rank-deficient fits and non-syntactic names. Mixed, ordinal, multinomial and multiply-imputed models are out of scope; a `tidy_fun` gets their coefficients into the table without variable metadata.
- `add_vif()` is not mirrored: it needs car's generalized variance inflation factors.
- The regression parity tests need broom.helpers, car and parameters, gtsummary's own dependencies for these functions; they are listed in `Suggests` as oracles only and the tests skip without them.
- No function in ltsummary may define an S3 method whose name matches a method of a gtsummary generic (`tbl_regression.default`, `add_n.tbl_regression`, `inline_text.tbl_regression`, ...). Dispatch on model or table classes goes through the internal `lts_*` generics.
