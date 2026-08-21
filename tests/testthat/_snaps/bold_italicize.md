# bold_p() bolds p-values at or below the threshold

    Code
      bold_p(tbl, t = 2)
    Condition
      Error:
      ! The `t` argument must be a number between 0 and 1.

---

    Code
      bold_p(tbl, q = TRUE)
    Condition
      Error:
      ! There is no column named "q.value" in `x$table_body`.

---

    Code
      bold_p(tbl_summary(trial, include = age))
    Condition
      Error:
      ! There is no column named "p.value" in `x$table_body`.

# modify_bold(), modify_italic(), and the remove_* helpers work on any cells

    Code
      modify_bold(tbl, columns = label)
    Condition
      Error:
      ! The `rows` argument is required; use `rows = TRUE` for every row.

---

    Code
      modify_italic(tbl, columns = label)
    Condition
      Error:
      ! The `rows` argument is required; use `rows = TRUE` for every row.

---

    Code
      modify_italic(tbl, columns = nope, rows = TRUE)
    Condition
      Error:
      ! Column "nope" selected in the `columns` argument does not exist. Select among "variable", "test_name", "var_type", "var_label", "row_type", "label", "stat_1", "stat_2", "estimate", "parameter", "statistic", "conf.low", "...".

# the row-type helpers leave tables without row types alone

    Code
      y <- bold_labels(x)
    Message
      `bold_labels()` cannot be used in this context.

