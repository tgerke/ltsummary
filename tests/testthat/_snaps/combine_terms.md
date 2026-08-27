# combine_terms() collapses terms with the LRT p-value

    Code
      snap_body(x)
    Output
       variable var_label var_type    reference_row row_type header_row N_obs N_event N   nevent coefficients_type coefficients_label label                     term     var_class var_nlevels
       marker   marker    continuous     NA         label       NA      183   44      183 44     logistic          OR                 Marker (non-linear terms) marker   numeric   NA         
       grade    grade     categorical    NA         label     TRUE      183   44      183 44     logistic          OR                 grade                     <NA>     factor     3         
       grade    grade     categorical  TRUE         level    FALSE      183   44      183 44     logistic          OR                 I                         gradeI   factor     3         
       grade    grade     categorical FALSE         level    FALSE      183   44      183 44     logistic          OR                 II                        gradeII  factor     3         
       grade    grade     categorical FALSE         level    FALSE      183   44      183 44     logistic          OR                 III                       gradeIII factor     3         
       contrasts       contrasts_type n_obs n_event estimate std.error statistic conf.low conf.high p.value
       <NA>            <NA>           183   44         NA    0.5656    0.5672        NA      NA     0.19980
       contr.treatment treatment       NA   NA         NA        NA        NA        NA      NA          NA
       contr.treatment treatment       56    8         NA        NA        NA        NA      NA          NA
       contr.treatment treatment       77   19      1.969    0.4683    1.4460    0.8088   5.175     0.14800
       contr.treatment treatment       50   17      3.086    0.4895    2.3020    1.2130   8.424     0.02133

# combine_terms() validates and reports errors

    Code
      combine_terms(x)
    Condition
      Error:
      ! The `formula_update` argument cannot be missing.

---

    Code
      combine_terms(x, "nope")
    Condition
      Error:
      ! The `formula_update` argument must be of class <formula>, not <character>.

---

    Code
      combine_terms(trial, . ~ . - marker)
    Condition
      Error:
      ! The `x` argument must be of class <tbl_regression>, not <data.frame>.

---

    Code
      combine_terms(x, . ~ . - marker)
    Condition
      Error:
      ! There was an error calculating the combined terms p-value. There are two common causes: the model type is not supported by `stats::anova()`, or the full and reduced models were estimated on different numbers of observations. The error was: models were not all fitted to the same size of dataset

---

    Code
      combine_terms(xg, . ~ . - marker, test = "Cp")
    Condition
      Error:
      ! The output from `stats::anova()` did not contain a p-value. This may happen when there is no default method; use the `test` argument to specify one, e.g. `test = "LRT"`.

