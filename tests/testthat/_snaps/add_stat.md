# add_stat() adds custom columns on label or level rows

    Code
      snap_body(y)
    Output
       variable var_type    var_label row_type label    stat_1    stat_2     p.value n_obs
       num      continuous  A number  label    A number 2.0 (1.0) 15.0 (7.1) 4e-04    5   
       cat      categorical cat       label    cat      <NA>      <NA>       4e-04    6   
       cat      categorical cat       level    x        2 (67%)   1 (33%)       NA   NA   
       cat      categorical cat       level    y        1 (33%)   2 (67%)       NA   NA   
       flag     dichotomous flag      label    flag     2 (67%)   1 (50%)    4e-04    5   

# add_stat() reports conditions and validates its input

    Code
      x <- add_stat(tbl, fns = num ~ boom)
    Message
      There was an error for variable "num": boom

---

    Code
      y <- add_stat(tbl, fns = num ~ noisy)
    Message
      There was a warning for variable "num": careful

