# add_stat_label() appends labels to the variable label by default

    Code
      snap_body(x)
    Output
       variable var_type    var_label      row_type label          stat_label      stat_1      stat_2     
       age      continuous  Age            label    Age            Median (Q1, Q3) 59 (51, 66) 62 (54, 71)
       age      continuous  Age            missing  Unknown        <NA>            4           7          
       grade    categorical Grade          label    Grade          n (%)           <NA>        <NA>       
       grade    categorical Grade          level    I              <NA>            25 (26%)    37 (35%)   
       grade    categorical Grade          level    II             <NA>            40 (42%)    43 (41%)   
       grade    categorical Grade          level    III            <NA>            30 (32%)    25 (24%)   
       response dichotomous Tumor Response label    Tumor Response n (%)           22 (24%)    24 (24%)   
       response dichotomous Tumor Response missing  Unknown        <NA>            2           5          

# a named label updates single lines of a continuous2 variable

    Code
      add_stat_label(cont2, label = age ~ c(Range = "Min - Max"))
    Condition
      Error:
      ! The names of the `label` argument for variable "age" must be labels shown in the table ("Median (Q1, Q3)", "Min - Max", "Mean (SD)") or statistic strings ("{median} ({p25}, {p75})", "{min} - {max}", "{mean} ({sd})"), not "Range". Pass an unnamed vector to replace the labels in order.

---

    Code
      add_stat_label(cont2, label = age ~ c(a = "IQR", b = "Range", c = "Mean"))
    Condition
      Error:
      ! The names of the `label` argument for variable "age" must be labels shown in the table ("Median (Q1, Q3)", "Min - Max", "Mean (SD)") or statistic strings ("{median} ({p25}, {p75})", "{min} - {max}", "{mean} ({sd})"), not "a", "b", "c". Pass an unnamed vector to replace the labels in order.

# add_stat_label() is applied once and validates labels

    Code
      y <- add_stat_label(x)
    Message
      `add_stat_label()` has previously been applied. Returning table unaltered.

---

    Code
      add_stat_label(tbl, label = list(age ~ 1))
    Condition
      Error:
      ! The element of the `label` argument for variable "age" must be a string.

---

    Code
      add_stat_label(tbl, location = "footnote")
    Condition
      Error:
      ! The `location` argument must be one of "row", "column".

---

    Code
      add_stat_label(cont2, label = list(age ~ "one label"))
    Condition
      Error:
      ! The element of the `label` argument for variable "age" must be a character vector of length 2, one label per statistic line.

