# add_p() adds p-values with the default tests

    Code
      snap_body(modify_table_body(x, function(b) b[setdiff(names(b), c("estimate",
        "conf.low", "conf.high"))]))
    Output
       variable test_name             var_type    var_label      row_type label          stat_1      stat_2      parameter statistic p.value
       age      wilcox.test           continuous  Age            label    Age            59 (51, 66) 62 (54, 71) NA        3.699e+03 0.04316
       age      wilcox.test           continuous  Age            missing  Unknown        4           7           NA               NA      NA
       grade    chisq.test.no.correct categorical Grade          label    Grade          <NA>        <NA>         2        2.392e+00 0.30250
       grade    chisq.test.no.correct categorical Grade          level    I              25 (26%)    37 (35%)    NA               NA      NA
       grade    chisq.test.no.correct categorical Grade          level    II             40 (42%)    43 (41%)    NA               NA      NA
       grade    chisq.test.no.correct categorical Grade          level    III            30 (32%)    25 (24%)    NA               NA      NA
       response chisq.test.no.correct dichotomous Tumor Response label    Tumor Response 22 (24%)    24 (24%)     1        3.143e-03 0.95530
       response chisq.test.no.correct dichotomous Tumor Response missing  Unknown        2           5           NA               NA      NA

# paired tests use the group argument

    Code
      w <- add_p(tbl_summary(paired, by = time, include = score), test = score ~
        "paired.t.test")
    Message
      The following errors were returned during `add_p()`:
      * For variable "score": The "paired.t.test" test requires the `group` argument to identify the pairs.

---

    Code
      z <- add_p(tbl_summary(unbalanced, by = time, include = score), group = id,
      test = score ~ "paired.t.test")
    Message
      The following warnings were returned during `add_p()`:
      * For variable "score": Some values of `group` do not appear in both `by` levels; unpaired observations were dropped.

# warnings and errors from tests are reported and leave NA p-values

    Code
      x <- add_p(tbl_summary(sparse, by = g), test = x ~ "chisq.test")
    Message
      The following warnings were returned during `add_p()`:
      * For variable "x": Chi-squared approximation may be incorrect

---

    Code
      y <- add_p(tbl, include = age, test = age ~ failing)
    Message
      The following errors were returned during `add_p()`:
      * For variable "age": boom

---

    Code
      z <- add_p(tbl, include = age, test = age ~ bad_shape)
    Message
      The following errors were returned during `add_p()`:
      * For variable "age": The test function must return exactly one row.

---

    Code
      v <- add_p(tbl, include = age, test = age ~ no_p)
    Message
      The following errors were returned during `add_p()`:
      * For variable "age": nothing to report

# add_p() validates its input

    Code
      add_p(tbl_summary(trial, include = age))
    Condition
      Error:
      ! Cannot run `add_p()` when the `tbl_summary(by)` argument was not included.

---

    Code
      add_p(tbl, adj.vars = "age")
    Condition
      Error:
      ! There is no default test for variable "grade". Set a value in the `test` argument or exclude it with `include = -grade`.

---

    Code
      add_p(tbl, test = age ~ "nope.test")
    Condition
      Error:
      ! Could not process the `test` argument for variable "age": "nope.test" is neither a built-in test nor the name of a function. See `?tests` for the built-in tests.

---

    Code
      add_p(tbl, test = age ~ 1)
    Condition
      Error:
      ! The value passed in the `test` argument for variable "age" must be a string or a function.

---

    Code
      add_p(tbl, test.args = age ~ list(1))
    Condition
      Error:
      ! The value passed in the `test.args` argument for variable "age" must be a named list.

---

    Code
      add_p(tbl, pvalue_fun = "style_pvalue")
    Condition
      Error:
      ! The `pvalue_fun` argument must be a function.

---

    Code
      add_p(tbl, group = c(age, marker))
    Condition
      Error:
      ! The `group` argument must select a single column.

---

    Code
      three <- add_p(tbl_summary(trial, by = grade, include = age), test = age ~
        "t.test")
    Message
      The following errors were returned during `add_p()`:
      * For variable "age": The "t.test" test requires a `by` variable with exactly two levels.

---

    Code
      add_p(tbl, group = death)
    Condition
      Error:
      ! There is no default test for variable "age". Set a value in the `test` argument or exclude it with `include = -age`.

---

    Code
      add_p(add_p(tbl))
    Condition
      Error:
      ! Columns "estimate", "parameter", "statistic", "conf.low", "conf.high", "p.value" are already present in the table (some may be hidden), and no new columns were added. Remove them with `modify_table_body()` before calling `add_p()` again.

---

    Code
      add_p(mtcars)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

