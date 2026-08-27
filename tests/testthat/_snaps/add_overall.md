# add_overall() adds a stat_0 column matching an unstratified table

    Code
      snap_body(x)
    Output
       variable var_type    var_label      row_type label          stat_0      stat_1      stat_2     
       age      continuous  Age            label    Age            60 (53, 68) 59 (51, 66) 62 (54, 71)
       age      continuous  Age            missing  Unknown        11          4           7          
       grade    categorical Grade          label    Grade          <NA>        <NA>        <NA>       
       grade    categorical Grade          level    I              62 (31%)    25 (26%)    37 (35%)   
       grade    categorical Grade          level    II             83 (42%)    40 (42%)    43 (41%)   
       grade    categorical Grade          level    III            55 (28%)    30 (32%)    25 (24%)   
       response dichotomous Tumor Response label    Tumor Response 46 (24%)    22 (24%)    24 (24%)   
       response dichotomous Tumor Response missing  Unknown        7           2           5          

# add_overall() leaves an unstratified table alone and validates input

    Code
      y <- add_overall(x)
    Message
      Cannot add an overall column with `add_overall()` when the original table is not stratified with `tbl_summary(by)`. Returning table unaltered.

---

    Code
      add_overall(tbl, last = "yes")
    Condition
      Error:
      ! The `last` argument must be `TRUE` or `FALSE`.

---

    Code
      add_overall(mtcars)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

---

    Code
      add_overall(relabelled)
    Condition
      Error:
      ! An error occurred in `add_overall()`, and the overall statistic cannot be added. Have variable labels changed since the original call to `tbl_summary()`?

# add_overall() works on hierarchical tables

    Code
      snap_body(x)
    Output
       row_type group1                       group1_level var_label variable                     label                         stat_0  stat_1  stat_2 
       level    ..ard_hierarchical_overall.. <NA>         <NA>      ..ard_hierarchical_overall.. Number of patients with event 5 (63%) 3 (75%) 2 (50%)
       level    soc                          GI           <NA>      soc                          GI                            5 (63%) 3 (75%) 2 (50%)
       level    soc                          GI           <NA>      term                         Naus                          4 (50%) 2 (50%) 2 (50%)
       level    soc                          GI           <NA>      term                         Vomi                          1 (13%) 1 (25%) 0 (0%) 
       level    soc                          Nerv         <NA>      soc                          Nerv                          3 (38%) 2 (50%) 1 (25%)
       level    soc                          Nerv         <NA>      term                         Dizz                          1 (13%) 1 (25%) 0 (0%) 
       level    soc                          Nerv         <NA>      term                         Head                          2 (25%) 1 (25%) 1 (25%)

---

    Code
      add_overall(sort_hierarchical(tbl))
    Condition
      Error:
      ! An error occurred in `add_overall()`, and the overall statistic cannot be added. Have variable labels changed since the original call to `tbl_summary()`?

