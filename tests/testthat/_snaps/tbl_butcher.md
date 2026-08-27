# tbl_butcher() validates its input

    Code
      tbl_butcher(tbl, include = "nope")
    Condition
      Error:
      ! The `include` argument must be one of "table_body", "table_styling", "stats", "df_by", "inputs", "call_list", not "nope".

---

    Code
      tbl_butcher(trial)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

