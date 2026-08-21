# by levels keep factor order, unused levels, and handle NA

    Code
      y <- tbl_summary(d, by = grp, include = num, missing = "no", type = num ~
        "continuous")
    Message
      1 missing row in the "grp" column has been removed.

# variables of unusual classes are handled

    Code
      x <- tbl_summary(d, type = list(k ~ "continuous", dt ~ "continuous"))
    Message
      The following errors were returned during `tbl_summary()`:
      * For variable "dt" and "p25" statistic: * not defined for "Date" objects
      * For variable "dt" and "p75" statistic: * not defined for "Date" objects

---

    Code
      w <- tbl_summary(data.frame(x = NA_real_), statistic = x ~ "{min}")
    Message
      The following warnings were returned during `tbl_summary()`:
      * For variable "x" and "min" statistic: no non-missing arguments to min; returning Inf

# a by variable with a single level gives one column and no test

    Code
      y <- add_p(x)
    Message
      The following errors were returned during `add_p()`:
      * For variable "v": all observations are in the same group
      * For variable "f": 'x' and 'y' must have at least 2 levels

# tbl_summary() styling defaults match gtsummary

    Code
      snap_body(x)
    Output
       variable var_type    var_label row_type label   stat_1      stat_2     
       age      continuous  Age       label    Age     59 (51, 66) 62 (54, 71)
       age      continuous  Age       missing  Unknown 4           7          
       grade    categorical Grade     label    Grade   <NA>        <NA>       
       grade    categorical Grade     level    I       25 (26%)    37 (35%)   
       grade    categorical Grade     level    II      40 (42%)    43 (41%)   
       grade    categorical Grade     level    III     30 (32%)    25 (24%)   

---

    Code
      snap_body(tbl_summary(trial, by = grade, include = c(marker, response, ttdeath),
      missing = "no"))
    Output
       variable var_type    var_label              row_type label                  stat_1            stat_2            stat_3           
       marker   continuous  Marker Level (ng/mL)   label    Marker Level (ng/mL)   0.63 (0.30, 1.14) 0.72 (0.31, 1.35) 0.75 (0.41, 1.12)
       response dichotomous Tumor Response         label    Tumor Response         9 (15%)           19 (24%)          18 (33%)         
       ttdeath  continuous  Months to Death/Censor label    Months to Death/Censor 24.0 (16.0, 24.0) 24.0 (18.3, 24.0) 21.8 (13.5, 24.0)

# tbl_summary() validates its arguments

    Code
      tbl_summary(1)
    Condition
      Error:
      ! The `data` argument must be a data frame, not <numeric>.

---

    Code
      tbl_summary(trial[0, ])
    Condition
      Error:
      ! The `data` argument must have at least one row and one column.

---

    Code
      tbl_summary(trial, by = c(trt, grade))
    Condition
      Error:
      ! The `by` argument must be length 1 or empty. Use `tbl_strata()` for more than one `by` variable.

---

    Code
      tbl_summary(trial, include = nope)
    Condition
      Error:
      ! Column "nope" selected in the `include` argument does not exist. Select among "trt", "age", "marker", "stage", "grade", "response", "death", "ttdeath".

---

    Code
      tbl_summary(trial, by = trt, include = trt)
    Condition
      Error:
      ! The `include` argument must select at least one variable.

---

    Code
      tbl_summary(trial, include = age, statistic = age ~ "{N} ({mean})")
    Condition
      Error:
      ! Statistic "N" is not available for variable "age". Select among "mean", "sd", "var", "median", "min", "max", "sum", percentiles "p0" to "p100", "N_obs", "N_miss", "N_nonmiss", "p_miss", "p_nonmiss", or the name of a function.

---

    Code
      tbl_summary(trial, include = grade, statistic = grade ~ "{mean}")
    Condition
      Error:
      ! Statistic "mean" is not available for variable "grade". Select among "n", "N", "p", "N_obs", "N_miss", "N_nonmiss", "p_miss", "p_nonmiss".

---

    Code
      tbl_summary(trial, include = age, statistic = age ~ c("{mean}", "{sd}"))
    Condition
      Error:
      ! The value passed in the `statistic` argument for variable "age" must be a string.

---

    Code
      tbl_summary(trial, include = age, type = age ~ "count")
    Condition
      Error:
      ! The value passed in the `type` argument for variable "age" must be one of "continuous", "continuous2", "categorical", "dichotomous".

---

    Code
      tbl_summary(trial, include = grade, type = grade ~ "continuous")
    Condition
      Error:
      ! Variable "grade" is class <factor> and cannot be summarized as continuous. Use `type = list(grade ~ "categorical")` or convert it to numeric.

---

    Code
      tbl_summary(trial, include = age, label = age ~ 1)
    Condition
      Error:
      ! The value passed in the `label` argument for variable "age" must be a string.

---

    Code
      tbl_summary(trial, include = grade, sort = grade ~ "descending")
    Condition
      Error:
      ! The value passed in the `sort` argument for variable "grade" must be one of "alphanumeric" or "frequency".

---

    Code
      tbl_summary(trial, include = grade, missing = grade ~ "sometimes")
    Condition
      Error:
      ! The value passed in the `missing` argument for variable "grade" must be one of "ifany", "no" or "always".

---

    Code
      tbl_summary(trial, include = grade, missing = "sometimes")
    Condition
      Error:
      ! The `missing` argument must be one of "ifany", "no", "always".

---

    Code
      tbl_summary(trial, include = age, missing_stat = "{n}")
    Condition
      Error:
      ! The `missing_stat` argument may only use {N_obs}, {N_miss}, {N_nonmiss}, {p_miss}, {p_nonmiss}.

---

    Code
      tbl_summary(trial, include = age, percent = "all")
    Condition
      Error:
      ! The `percent` argument must be one of "column", "row", "cell".

---

    Code
      tbl_summary(trial, include = age, percent = data.frame())
    Condition
      Error:
      ! Passing a data frame in the `percent` argument is not supported by ltsummary.

---

    Code
      tbl_summary(trial, include = grade, value = grade ~ "IV")
    Condition
      Error:
      ! The value "IV" passed in the `value` argument for variable "grade" is not one of its levels or observed values: "I", "II", "III".

---

    Code
      tbl_summary(trial, include = age, digits = age ~ "two")
    Condition
      Error:
      ! Error in the `digits` argument for variable "age": values must be whole numbers or functions.

---

    Code
      tbl_summary(d, include = grade)
    Condition
      Error:
      ! Factor "grade" has a missing value as a level, which is not supported.

---

    Code
      tbl_summary(d, include = lst)
    Condition
      Error:
      ! Column "lst" is a list or data frame column, which is not supported.

---

    Code
      tbl_summary(d, include = hv)
    Condition
      Error:
      ! Column "hv" is class <haven_labelled>, which is not supported. Convert it with `haven::as_factor()` or `haven::zap_labels()` first.

