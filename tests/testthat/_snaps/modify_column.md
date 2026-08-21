# columns can be hidden, shown, and aligned

    Code
      modify_column_alignment(tbl, stat_1, "middle")
    Condition
      Error:
      ! The `align` argument must be one of "left", "right", "center".

---

    Code
      modify_column_hide(tbl, nope)
    Condition
      Error:
      ! Column "nope" selected in the `columns` argument does not exist. Select among "variable", "test_name", "var_type", "var_label", "row_type", "label", "stat_1", "stat_2", "estimate", "parameter", "statistic", "conf.low", "...".

# modify_indent() sets and removes indentation

    Code
      modify_indent(tbl, label, indent = -1)
    Condition
      Error:
      ! The `indent` argument must be a whole number of at least 0.

---

    Code
      print(flatten_table_body(x, indent = TRUE)[, c("label", "stat_1")], right = FALSE,
      row.names = FALSE)
    Output
       label   stat_1     
       Age     59 (51, 66)
       Unknown 4          
       Grade              
       I       25 (26%)   
       II      40 (42%)   
       III     30 (32%)   

# modify_column_merge() merges columns and hides the sources

    Code
      modify_column_merge(tbl, "no braces")
    Condition
      Error:
      ! No column names found in the `pattern` argument. Wrap column names in curly braces, e.g. `modify_column_merge(pattern = "{conf.low}, {conf.high}")`.

---

    Code
      modify_column_merge(tbl, "{nope} {p.value}")
    Condition
      Error:
      ! Column "nope" selected in the `pattern` argument does not exist. Select among "variable", "test_name", "var_type", "var_label", "row_type", "label", "stat_1", "stat_2", "estimate", "parameter", "statistic", "conf.low", "...".

---

    Code
      print(as.data.frame(x, col_labels = FALSE), right = FALSE, row.names = FALSE)
    Output
       label   stat_1      stat_2      statistic        
       Age     59 (51, 66) 62 (54, 71) 3,699 (p = 0.043)
       Unknown 4           7           <NA>             
       Grade   <NA>        <NA>        2.39 (p = 0.3)   
       I       25 (26%)    37 (35%)    <NA>             
       II      40 (42%)    43 (41%)    <NA>             
       III     30 (32%)    25 (24%)    <NA>             

# modify_fmt_fun(), modify_post_fmt_fun(), and modify_missing_symbol() change cell text

    Code
      modify_fmt_fun(tbl, p.value = "style_pvalue")
    Condition
      Error:
      ! The value passed in the `...` argument for variable "p.value" must be a function.

---

    Code
      modify_post_fmt_fun(tbl, "toupper", columns = label)
    Condition
      Error:
      ! The `fmt_fun` argument must be a function.

---

    Code
      modify_missing_symbol(tbl, "---", columns = stat_1)
    Condition
      Error:
      ! The `rows` argument is required; use `rows = TRUE` for every row.

---

    Code
      modify_missing_symbol(tbl, 1, columns = stat_1, rows = TRUE)
    Condition
      Error:
      ! The `symbol` argument must be a string.

