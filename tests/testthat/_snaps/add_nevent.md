# add_nevent() is refused for models without events and invalid locations

    Code
      add_nevent(tbl_regression(lm(age ~ grade, trial)))
    Condition
      Error:
      ! Reporting event N on label rows is not available for this model type.

---

    Code
      add_nevent(tbl_regression(m), location = "total")
    Condition
      Error:
      ! The `location` argument must be one or both of "label" and "level".

---

    Code
      add_nevent(tbl_summary(trial, include = age))
    Condition
      Error:
      ! `add_nevent()` is available for `tbl_regression` and `tbl_uvregression` tables, not <tbl_summary>.

---

    Code
      add_nevent(mtcars)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

