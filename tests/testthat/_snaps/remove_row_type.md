# remove_row_type() validates its input

    Code
      remove_row_type(tbl, type = "reference")
    Condition
      Error:
      ! Column "reference_row" not present in `x$table_body`, so rows of type "reference" cannot be removed.

---

    Code
      remove_row_type(tbl, type = "footer")
    Condition
      Error:
      ! The `type` argument must be one of "header", "reference", "missing", "level", "all".

---

    Code
      x <- remove_row_type(tbl, type = "missing", level_value = "a")
    Message
      The `level_value` argument is ignored when `type != "level"`.

---

    Code
      remove_row_type(tbl, nope, type = "missing")
    Condition
      Error:
      ! Column "nope" selected in the `variables` argument does not exist. Select among "age", "grade", "response".

