# footnote functions validate their input

    Code
      modify_footnote_header(tbl, 1, columns = stat_1)
    Condition
      Error:
      ! The `footnote` argument must be a string.

---

    Code
      modify_footnote_header(tbl, "x", columns = nope)
    Condition
      Error:
      ! Column "nope" selected in the `columns` argument does not exist. Select among "variable", "var_type", "var_label", "row_type", "label", "stat_1", "stat_2".

---

    Code
      modify_footnote_body(tbl, "x", columns = stat_1)
    Condition
      Error:
      ! The `rows` argument is required; use `rows = TRUE` for every row.

---

    Code
      modify_footnote_spanning_header(tbl, "x", columns = stat_1, level = 0)
    Condition
      Error:
      ! The `level` argument must be a whole number of at least 1.

---

    Code
      modify_footnote_header(tbl, "{nope}", columns = stat_1)
    Condition
      Error:
      ! There was an error processing the header text for column "stat_1": object 'nope' not found. Run `show_header_names()` to see the values available for each column.

---

    Code
      modify_footnote_header(mtcars, "x", columns = mpg)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

