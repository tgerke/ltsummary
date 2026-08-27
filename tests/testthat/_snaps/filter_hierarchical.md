# rows are kept when any column satisfies the expression

    Code
      snap_body(x)
    Output
       row_type group1                       group1_level var_label variable                     label                         stat_1  stat_2 
       level    ..ard_hierarchical_overall.. <NA>         <NA>      ..ard_hierarchical_overall.. Number of patients with event 3 (75%) 2 (50%)
       level    soc                          GI           <NA>      soc                          GI                            3 (75%) 2 (50%)
       level    soc                          GI           <NA>      term                         Naus                          2 (50%) 2 (50%)

# indexed statistics address one column and say which

    Code
      x <- filter_hierarchical(tbl, n_2 > 1)
    Message
      When applying filters on specific levels of `by` variable "trt" xx_1 = "A" and xx_2 = "B".

# filter_hierarchical() validates its input

    Code
      filter_hierarchical(tbl)
    Condition
      Error:
      ! The `filter` argument cannot be missing.

---

    Code
      filter_hierarchical(tbl, "n > 1")
    Condition
      Error:
      ! The `filter` argument must be an expression.

---

    Code
      filter_hierarchical(tbl, n > 1, var = c(soc, term))
    Condition
      Error:
      ! Only one variable can be selected as `var`.

---

    Code
      filter_hierarchical(t2, n > 1, var = soc)
    Condition
      Error:
      ! No statistics available for variable "soc". In order to filter on "soc" it must be specified in the `include` argument of `tbl_hierarchical()`.

---

    Code
      filter_hierarchical(cnt, p > 0.5)
    Condition
      Error:
      ! The expression provided as `filter` includes condition for statistic "p" which is not present in the table and does not correspond to any of the `by` variable levels.

---

    Code
      filter_hierarchical(trial, n > 1)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

