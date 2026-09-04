# add_difference() subtracts the rates of the two by levels

    Code
      snap_body(x)
    Output
       row_type group1                       group1_level var_label variable                     label                         stat_1  stat_2  estimate
       level    ..ard_hierarchical_overall.. <NA>         <NA>      ..ard_hierarchical_overall.. Number of patients with event 3 (75%) 2 (50%) <NA>    
       level    soc                          GI           <NA>      soc                          GI                            3 (75%) 2 (50%) 25.0%   
       level    soc                          GI           <NA>      term                         Naus                          2 (50%) 2 (50%) 0.0%    
       level    soc                          GI           <NA>      term                         Vomi                          1 (25%) 0 (0%)  25.0%   
       level    soc                          Nerv         <NA>      soc                          Nerv                          2 (50%) 1 (25%) 25.0%   
       level    soc                          Nerv         <NA>      term                         Dizz                          1 (25%) 0 (0%)  25.0%   
       level    soc                          Nerv         <NA>      term                         Head                          1 (25%) 1 (25%) 0.0%    

# levels chooses the pair and its direction, and the pattern the display

    Code
      add_difference(three)
    Condition
      Error:
      ! The `by` variable "trt" must have exactly two levels to calculate a rate difference without specifying `levels`. "trt" has 3 levels: "A", "B", "C". Specify `levels` to choose two.

# add_difference() on hierarchical tables errors cleanly

    Code
      add_difference(add_difference(tbl))
    Condition
      Error:
      ! The `add_difference()` function has already been called and cannot be called again.

---

    Code
      add_difference(no_by)
    Condition
      Error:
      ! Cannot run `add_difference()` when the table is not stratified by a `by` variable. Rebuild the table with `tbl_hierarchical(by)`.

---

    Code
      add_difference(tbl, levels = "A")
    Condition
      Error:
      ! The `levels` argument must be a length-two vector; it has length 1.

---

    Code
      add_difference(tbl, levels = c("A", "A"))
    Condition
      Error:
      ! The `levels` argument must contain two distinct, non-missing values.

---

    Code
      add_difference(tbl, levels = c("A", "Z"))
    Condition
      Error:
      ! The `levels` value "Z" for "trt" is not a valid level. Valid levels: "A", "B".

---

    Code
      add_difference(tbl, statistic = 1)
    Condition
      Error:
      ! The `statistic` argument must be a string.

---

    Code
      add_difference(cnt)
    Condition
      Error:
      ! `add_difference()` is available for `tbl_summary` and `tbl_hierarchical` tables, not <tbl_hierarchical_count>.

---

    Code
      add_difference(tbl_regression(lm(age ~ marker, trial)))
    Condition
      Error:
      ! `add_difference()` is available for `tbl_summary` and `tbl_hierarchical` tables, not <tbl_regression>.

