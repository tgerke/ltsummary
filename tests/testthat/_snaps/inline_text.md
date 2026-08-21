# inline_text() validates its input

    Code
      inline_text(two_col, variable = age)
    Condition
      Error:
      ! Arguments `column` and `pattern` cannot both be empty.

---

    Code
      inline_text(tbl, variable = grade, level = "IV", column = "Drug A")
    Condition
      Error:
      ! The `level` argument must be one of "I", "II", "III".

---

    Code
      inline_text(tbl, variable = age, column = "Drug A", pattern = "{nope}")
    Condition
      Error:
      ! Statistic "nope" not available for this cell. Available: "N_obs", "N_miss", "N_nonmiss", "p_miss", "p_nonmiss", "median", "p25", "p75", "estimate", "statistic", "conf.low", "conf.high", "p.value", "method".

---

    Code
      inline_text(tbl, variable = nope, column = "Drug A")
    Condition
      Error:
      ! Column "nope" selected in the `variable` argument does not exist. Select among "age", "grade", "response".

---

    Code
      inline_text(tbl, variable = c(age, grade), column = "Drug A")
    Condition
      Error:
      ! The `variable` argument must select a single variable.

---

    Code
      inline_text(tbl, variable = age, column = c(stat_1, stat_2))
    Condition
      Error:
      ! The `column` argument must select a single column.

---

    Code
      inline_text(tbl, column = "Drug A")
    Condition
      Error:
      ! The `variable` argument cannot be missing.

---

    Code
      inline_text(tbl, variable = age, column = "Drug C")
    Condition
      Error:
      ! Column "Drug C" selected in the `column` argument does not exist. Select among "variable", "test_name", "var_type", "var_label", "row_type", "label", "stat_0", "stat_1", "stat_2", "estimate", "parameter", "statistic", "...".

---

    Code
      inline_text(tbl, variable = grade, level = "II", column = "p.value", pattern = "{n}")
    Condition
      Error:
      ! Column "p.value" has no levels for variable "grade"; drop the `level` argument.

---

    Code
      inline_text(tbl, variable = grade, level = "IV", column = "Drug A", pattern = "{n}")
    Condition
      Error:
      ! The `level` argument must be one of "I", "II", "III".

---

    Code
      inline_text(tbl, variable = grade, level = "II", column = "label", pattern = "{n}")
    Condition
      Error:
      ! The structure of this table does not support the `pattern` and `column` arguments both being specified for column "label".

---

    Code
      inline_text(tbl, variable = age, level = "II", column = "Drug A", pattern = "{median}")
    Condition
      Error:
      ! Column "stat_1" has no levels for variable "age"; drop the `level` argument.

---

    Code
      inline_text(mtcars, variable = mpg)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

---

    Code
      out <- inline_text(doubled, variable = age, column = "Drug A")
    Message
      Variable "age" is not unique in the table, so the cell you wish to display may not be accessible.

---

    Code
      inline_text(duplicated_level, variable = grade, level = "II", column = "Drug A")
    Condition
      Error:
      ! Criteria must select exactly one row.

