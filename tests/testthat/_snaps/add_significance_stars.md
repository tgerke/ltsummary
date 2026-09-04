# add_significance_stars() stars the estimates and hides the p-values

    Code
      snap_body(y)
    Output
       variable var_label var_type    reference_row row_type header_row N_obs N   coefficients_type coefficients_label label term     var_class var_nlevels contrasts       contrasts_type n_obs estimate  
       age      Age       continuous     NA         label       NA      179   179 generic           Beta               Age   age      numeric   NA          <NA>            <NA>           179   -0.0009803
       grade    Grade     categorical    NA         label     TRUE      179   179 generic           Beta               Grade <NA>     factor     3          contr.treatment treatment       NA           NA
       grade    Grade     categorical  TRUE         level    FALSE      179   179 generic           Beta               I     gradeI   factor     3          contr.treatment treatment       57           NA
       grade    Grade     categorical FALSE         level    FALSE      179   179 generic           Beta               II    gradeII  factor     3          contr.treatment treatment       76    0.0577300
       grade    Grade     categorical FALSE         level    FALSE      179   179 generic           Beta               III   gradeIII factor     3          contr.treatment treatment       46    0.1705000
       std.error statistic conf.low conf.high p.value stars
       0.006496  -0.1509   -0.0138  0.01184   0.200        
             NA       NA        NA       NA      NA        
             NA       NA        NA       NA      NA        
       0.175600   0.3288   -0.2888  0.40420   0.030   *    
       0.198800   0.8574   -0.2219  0.56290   0.004   **   

# add_significance_stars() errors and messages are clean

    Code
      add_significance_stars(tbl_summary(trial, include = age))
    Condition
      Error:
      ! There is no p-value column in the table and significance stars cannot be placed.

---

    Code
      add_significance_stars(tbl, pattern = "no glue")
    Condition
      Error:
      ! The `pattern` argument must be a string using glue syntax to select columns.

---

    Code
      add_significance_stars(tbl, thresholds = c(0.05, 2))
    Condition
      Error:
      ! The `thresholds` argument must be a numeric vector of values between 0 and 1.

---

    Code
      add_significance_stars(tbl, hide_ci = NA)
    Condition
      Error:
      ! The `hide_ci` argument must be `TRUE` or `FALSE`.

---

    Code
      x <- add_significance_stars(tbl, pattern = "{estimate}")
    Message
      The `pattern` argument does not contain "{stars}" column, and no stars will be added.

