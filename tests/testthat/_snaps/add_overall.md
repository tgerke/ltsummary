# add_overall() leaves an unstratified table alone and validates input

    Code
      y <- add_overall(x)
    Message
      Cannot add an overall column with `add_overall()` when the original table is not stratified with `tbl_summary(by)`. Returning table unaltered.

---

    Code
      add_overall(tbl, last = "yes")
    Condition
      Error:
      ! The `last` argument must be `TRUE` or `FALSE`.

---

    Code
      add_overall(mtcars)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

