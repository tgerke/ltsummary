# add_n() validates its input

    Code
      add_n(tbl, statistic = "N_nonmiss")
    Condition
      Error:
      ! No statistics found in the `statistic` argument ("N_nonmiss"). Wrap the statistic name in curly braces, e.g. "{N_nonmiss}".

---

    Code
      add_n(tbl, statistic = "{mean}")
    Condition
      Error:
      ! The following statistics are not valid for the `statistic` argument: "mean". Select from "N_obs", "N_miss", "N_nonmiss", "p_miss", "p_nonmiss".

---

    Code
      add_n(tbl, footnote = NA)
    Condition
      Error:
      ! The `footnote` argument must be `TRUE` or `FALSE`.

---

    Code
      add_n(mtcars)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

