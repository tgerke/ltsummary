# tbl_strata_nested_stack() nests the strata as row headers

    Code
      snap_body(x)
    Output
       tbl_id1 tbl_indent_id1 label    variable var_type   var_label row_type stat_0              
       1       1              a        <NA>     <NA>       <NA>      <NA>     <NA>                
       1       0              A number num      continuous A number  label    2.00 (1.00, 3.00)   
       2       1              b        <NA>     <NA>       <NA>      <NA>     <NA>                
       2       0              A number num      continuous A number  label    15.00 (10.00, 20.00)

# row_header substitutes the level and its counts at each depth

    Code
      snap_styling(x, "indent")
    Output
       column rows                                                   n_spaces
       label  ~tbl_id1 == 4L & (.data$tbl_indent_id1 == 0L)           8      
       label  ~tbl_id1 == 4L & (row_type %in% c("level", "missing")) 12      
       label  ~tbl_id1 == 3L & (.data$tbl_indent_id1 == 0L)           8      
       label  ~tbl_id1 == 3L & (row_type %in% c("level", "missing")) 12      
       label  ~tbl_id1 == 2L & (.data$tbl_indent_id1 == 0L)           8      
       label  ~tbl_id1 == 2L & (row_type %in% c("level", "missing")) 12      
       label  ~tbl_id1 == 1L & (.data$tbl_indent_id1 == 0L)           8      
       label  ~tbl_id1 == 1L & (row_type %in% c("level", "missing")) 12      
       label  ~.data$tbl_indent_id1 == 1L                             0      
       label  ~.data$tbl_indent_id1 == 2L                             4      

# rows with missing strata are dropped with a message

    Code
      x <- tbl_strata_nested_stack(d, strata = grp, .tbl_fun = ~ tbl_summary(.x,
        include = cat), row_header = "{strata}, n={n}", quiet = TRUE)
    Message
      1 missing observation in the "grp" column has been removed.

# tbl_strata_nested_stack() validates its input

    Code
      tbl_strata_nested_stack()
    Condition
      Error:
      ! The `data` argument cannot be missing.

---

    Code
      tbl_strata_nested_stack(df_small)
    Condition
      Error:
      ! The `strata` argument cannot be missing.

---

    Code
      tbl_strata_nested_stack(df_small, strata = grp)
    Condition
      Error:
      ! The `.tbl_fun` argument cannot be missing.

---

    Code
      tbl_strata_nested_stack(d, strata = stat, .tbl_fun = ~ tbl_summary(.x))
    Condition
      Error:
      ! At least one column must be selected in the `strata` argument, and columns cannot be named "stat", "stat_name", "n", "N", "p", and "strata".

---

    Code
      tbl_strata_nested_stack(df_small, strata = grp, .tbl_fun = ~ tbl_summary(.x),
      row_header = 1)
    Condition
      Error:
      ! The `row_header` argument must be a string.

---

    Code
      tbl_strata_nested_stack(df_small, strata = grp, .tbl_fun = ~ stop("boom"))
    Condition
      Error:
      ! There was an error building the table for stratum "a". boom

---

    Code
      tbl_strata_nested_stack(df_small, strata = grp, .tbl_fun = ~x, quiet = TRUE)
    Condition
      Error:
      ! The `tbl_strata_nested_stack()` function can only be run once on a table. One of the tables already contains a column named "tbl_indent_id1" indicating the function was previously executed.

