# as_ltsummary() builds the object with default styling

    Code
      as_ltsummary(1)
    Condition
      Error:
      ! The `table_body` argument must be a data frame, not <numeric>.

# update_table_styling() follows table_body changes

    Code
      modify_table_body(x, function(b) 1)
    Condition
      Error:
      ! The `fun(x$table_body)` argument must be a data frame, not <numeric>.

# modify_table_styling() records every kind of instruction

    Code
      snap_styling(x, "text_format")
    Output
       column   rows                 format_type undo_text_format
       estimate ~row_type == "label" bold        FALSE           

# modify_table_styling() validates its arguments

    Code
      modify_table_styling(x, columns = nope, hide = FALSE)
    Condition
      Error:
      ! Column "nope" selected in the `columns` argument does not exist. Select among "variable", "row_type", "label", "estimate", "p.value".

---

    Code
      modify_table_styling(x, columns = estimate, text_format = "underline")
    Condition
      Error in `match.arg()`:
      ! 'arg' should be one of "bold", "italic"

---

    Code
      modify_table_styling(x, columns = estimate, align = "middle")
    Condition
      Error in `match.arg()`:
      ! 'arg' should be one of "left", "right", "center"

---

    Code
      modify_table_styling(x, columns = estimate, cols_merge_pattern = "{p.value} ({estimate})")
    Condition
      Error:
      ! The first column referenced in `cols_merge_pattern` must be the column passed in `columns` ("estimate").

---

    Code
      modify_table_styling(x, columns = estimate, cols_merge_pattern = "{estimate} ({nope})")
    Condition
      Error:
      ! Column "nope" selected in the `cols_merge_pattern` argument does not exist. Select among "variable", "row_type", "label", "estimate", "p.value".

---

    Code
      modify_table_styling(x, columns = estimate, text_interpret = "latex")
    Condition
      Error in `match.arg()`:
      ! 'arg' should be one of "md", "html", "none"

---

    Code
      modify_table_styling(mtcars, columns = mpg)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

# finalize_styling() checks spanning header levels

    Code
      finalize_styling(x)
    Condition
      Error:
      ! Each spanning header level must be defined; level 1 is missing.

