# sort_p() and filter_p() validate their input

    Code
      sort_p(tbl_summary(trial, include = age))
    Condition
      Error:
      ! There is no column named "p.value" in `x$table_body`.

---

    Code
      sort_p(tbl, q = TRUE)
    Condition
      Error:
      ! There is no column named "q.value" in `x$table_body`.

---

    Code
      filter_p(tbl, t = "0.05")
    Condition
      Error:
      ! The `t` argument must be a single number.

---

    Code
      filter_p(tbl, q = 1)
    Condition
      Error:
      ! The `q` argument must be `TRUE` or `FALSE`.

---

    Code
      sort_p(mtcars)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

