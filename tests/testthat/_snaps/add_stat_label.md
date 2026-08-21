# add_stat_label() is applied once and validates labels

    Code
      y <- add_stat_label(x)
    Message
      `add_stat_label()` has previously been applied. Returning table unaltered.

---

    Code
      add_stat_label(tbl, label = list(age ~ 1))
    Condition
      Error:
      ! The element of the `label` argument for variable "age" must be a string.

---

    Code
      add_stat_label(tbl, location = "footnote")
    Condition
      Error:
      ! The `location` argument must be one of "row", "column".

---

    Code
      add_stat_label(cont2, label = list(age ~ "one label"))
    Condition
      Error:
      ! The element of the `label` argument for variable "age" must be a character vector of length 2, one label per statistic line.

