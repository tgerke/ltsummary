# modify_header() validates its input

    Code
      modify_header(tbl, label = 1)
    Condition
      Error:
      ! The value passed in the `...` argument for variable "label" must be a string.

---

    Code
      modify_header(tbl, label = "{nope}")
    Condition
      Error:
      ! There was an error processing the header text for column "label": object 'nope' not found. Run `show_header_names()` to see the values available for each column.

---

    Code
      modify_header(tbl, label = "x", text_interpret = "latex")
    Condition
      Error:
      ! The `text_interpret` argument must be one of "md", "html", "none".

---

    Code
      modify_header(mtcars, label = "x")
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

# modify_spanning_header() and remove_spanning_header() record spanners

    Code
      modify_spanning_header(tbl, stat_1 ~ "x", level = 0)
    Condition
      Error:
      ! The `level` argument must be a whole number of at least 1.

---

    Code
      remove_spanning_header(tbl, level = 1.5)
    Condition
      Error:
      ! The `level` argument must be a whole number of at least 1.

# show_header_names() lists columns and their stats

    Code
      show_header_names(tbl)
    Output
       Column Name Header                   level* N*  n*  p*   
       label       "**Characteristic**"            200          
       stat_1      "**Drug A**  \\nN = 95"  Drug A 200 95  0.475
       stat_2      "**Drug B**  \\nN = 105" Drug B 200 105 0.525
      
      * These values may be placed into headers with `modify_header()`, e.g. "**{level}**, N = {n}".

---

    Code
      show_header_names(tbl, show_hidden = TRUE)
    Output
       Column Name Header                   level* N*  n*  p*   
       variable†   "variable"                      200          
       var_type†   "var_type"                      200          
       var_label†  "var_label"                     200          
       row_type†   "row_type"                      200          
       label       "**Characteristic**"            200          
       stat_1      "**Drug A**  \\nN = 95"  Drug A 200 95  0.475
       stat_2      "**Drug B**  \\nN = 105" Drug B 200 105 0.525
      
      * These values may be placed into headers with `modify_header()`, e.g. "**{level}**, N = {n}".
      † Hidden columns

