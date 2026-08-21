# add_n() adds the number of non-missing observations

    Code
      snap_body(x)
    Output
       variable var_type    var_label      row_type label          n    stat_1      stat_2     
       age      continuous  Age            label    Age            189  59 (51, 66) 62 (54, 71)
       age      continuous  Age            missing  Unknown        <NA> 4           7          
       grade    categorical Grade          label    Grade          200  <NA>        <NA>       
       grade    categorical Grade          level    I              <NA> 25 (26%)    37 (35%)   
       grade    categorical Grade          level    II             <NA> 40 (42%)    43 (41%)   
       grade    categorical Grade          level    III            <NA> 30 (32%)    25 (24%)   
       response dichotomous Tumor Response label    Tumor Response 193  22 (24%)    24 (24%)   
       response dichotomous Tumor Response missing  Unknown        <NA> 2           5          

# add_n() validates its input

    Code
      add_n(tbl, statistic = "N_nonmiss")
    Condition
      Error:
      ! No statistics found in the `statistic` argument ("N_nonmiss"). Wrap the statistic name in curly braces, e.g. "{N_nonmiss}".

---

    Code
      add_n(tbl, statistic = "{mean}")
    Condition
      Error:
      ! The following statistics are not valid for the `statistic` argument: "mean". Select from "N_obs", "N_miss", "N_nonmiss", "p_miss", "p_nonmiss".

---

    Code
      add_n(tbl, footnote = NA)
    Condition
      Error:
      ! The `footnote` argument must be `TRUE` or `FALSE`.

---

    Code
      add_n(mtcars)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

