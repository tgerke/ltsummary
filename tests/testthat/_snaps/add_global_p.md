# global_pvalue_fun() reproduces type III tests from direct refits

    Code
      global_pvalue_fun(m, type = "IV")
    Condition
      Error:
      ! The `type` argument must be one of "III", "II", "3", "2".

# add_global_p() puts the global p-value on the label row

    Code
      snap_body(x)
    Output
       variable var_label            var_type    reference_row row_type header_row N_obs N_event N   nevent coefficients_type coefficients_label label                term     var_class var_nlevels
       age      Age                  continuous     NA         label       NA      172   40      172 40     logistic          log(OR)            Age                  age      numeric   NA         
       grade    Grade                categorical    NA         label     TRUE      172   40      172 40     logistic          log(OR)            Grade                <NA>     factor     3         
       grade    Grade                categorical  TRUE         level    FALSE      172   40      172 40     logistic          log(OR)            I                    gradeI   factor     3         
       grade    Grade                categorical FALSE         level    FALSE      172   40      172 40     logistic          log(OR)            II                   gradeII  factor     3         
       grade    Grade                categorical FALSE         level    FALSE      172   40      172 40     logistic          log(OR)            III                  gradeIII factor     3         
       marker   Marker Level (ng/mL) continuous     NA         label       NA      172   40      172 40     logistic          log(OR)            Marker Level (ng/mL) marker   numeric   NA         
       contrasts       contrasts_type n_obs n_event estimate std.error statistic conf.low conf.high p.value
       <NA>            <NA>           172   40      0.002505 0.0161    0.1556    -0.02918 0.03431   0.87630
       contr.treatment treatment       NA   NA            NA     NA        NA          NA      NA   0.12470
       contr.treatment treatment       54    8            NA     NA        NA          NA      NA        NA
       contr.treatment treatment       72   17      0.573400 0.4774    1.2010    -0.33760 1.55500        NA
       contr.treatment treatment       46   15      1.001000 0.5020    1.9930     0.03748 2.02600        NA
       <NA>            <NA>           172   40      0.295300 0.1676    1.7610    -0.03946 0.62580   0.08275

# add_global_p() accepts another anova_fun and creates the p-value column if needed

    Code
      add_global_p(tbl_regression(m), anova_fun = function(x, ...) stop("no anova"))
    Condition
      Error:
      ! There was an error running `anova_fun`. no anova

---

    Code
      add_global_p(tbl_regression(m), anova_fun = function(x, ...) data.frame(p = 1))
    Condition
      Error:
      ! The result of `anova_fun` must be a data frame with `term` and `p.value` columns.

---

    Code
      add_global_p(tbl_regression(m), keep = "yes")
    Condition
      Error:
      ! The `keep` argument must be `TRUE` or `FALSE`.

---

    Code
      add_global_p(tbl_summary(trial, include = age))
    Condition
      Error:
      ! `add_global_p()` is available for `tbl_regression` and `tbl_uvregression` tables, not <tbl_summary>.

