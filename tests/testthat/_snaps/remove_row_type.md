# remove_row_type() removes the requested rows

    Code
      snap_body(x)
    Output
       variable var_type    var_label      row_type label          stat_0     
       age      continuous  Age            label    Age            60 (53, 68)
       grade    categorical Grade          label    Grade          <NA>       
       grade    categorical Grade          level    I              62 (31%)   
       grade    categorical Grade          level    II             83 (42%)   
       grade    categorical Grade          level    III            55 (28%)   
       response categorical Tumor Response label    Tumor Response <NA>       
       response categorical Tumor Response level    0              147 (76%)  
       response categorical Tumor Response level    1              46 (24%)   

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

