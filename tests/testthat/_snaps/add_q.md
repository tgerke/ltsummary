# add_q() works on regression tables and validates its input

    Code
      add_q(tbl_summary(trial, include = age))
    Condition
      Error:
      ! There is no p-value column. `x$table_body` must have a column called "p.value".

---

    Code
      add_q(tbl, method = "fancy")
    Condition
      Error:
      ! The `method` argument must be one of "holm", "hochberg", "hommel", "bonferroni", "BH", "BY", "fdr", "none".

---

    Code
      add_q(tbl, pvalue_fun = "style_pvalue")
    Condition
      Error:
      ! The `pvalue_fun` argument must be a function.

---

    Code
      add_q(mtcars)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

