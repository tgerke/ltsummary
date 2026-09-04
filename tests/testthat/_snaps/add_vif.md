# add_vif() reports the VIFs of single-coefficient terms

    Code
      snap_body(x)
    Output
       variable var_label              var_type   reference_row row_type header_row N_obs N   coefficients_type coefficients_label label                  term    var_class var_nlevels contrasts
       marker   Marker Level (ng/mL)   continuous NA            label    NA         179   179 generic           Beta               Marker Level (ng/mL)   marker  numeric   NA          <NA>     
       ttdeath  Months to Death/Censor continuous NA            label    NA         179   179 generic           Beta               Months to Death/Censor ttdeath numeric   NA          <NA>     
       contrasts_type n_obs estimate std.error statistic conf.low conf.high p.value VIF
       <NA>           179   -0.17210 0.8763    -0.19640  -1.9020  1.5570    0.8445  1  
       <NA>           179   -0.01354 0.1443    -0.09387  -0.2983  0.2712    0.9253  1  

# add_vif() reports the generalized factors of multi-coefficient terms

    Code
      snap_body(x)
    Output
       variable var_label            var_type    reference_row row_type header_row N_obs N   coefficients_type coefficients_label label                term     var_class var_nlevels contrasts      
       grade    Grade                categorical    NA         label     TRUE      179   179 generic           Beta               Grade                <NA>     factor     3          contr.treatment
       grade    Grade                categorical  TRUE         level    FALSE      179   179 generic           Beta               I                    gradeI   factor     3          contr.treatment
       grade    Grade                categorical FALSE         level    FALSE      179   179 generic           Beta               II                   gradeII  factor     3          contr.treatment
       grade    Grade                categorical FALSE         level    FALSE      179   179 generic           Beta               III                  gradeIII factor     3          contr.treatment
       marker   Marker Level (ng/mL) continuous     NA         label       NA      179   179 generic           Beta               Marker Level (ng/mL) marker   numeric   NA          <NA>           
       contrasts_type n_obs estimate std.error statistic conf.low conf.high p.value GVIF  aGVIF
       treatment       NA        NA      NA         NA       NA      NA         NA  1.004 1.001
       treatment       57        NA      NA         NA       NA      NA         NA     NA    NA
       treatment       76   -0.5800  2.0430    -0.2839   -4.612   3.452     0.7768     NA    NA
       treatment       46   -1.5890  2.3150    -0.6863   -6.158   2.980     0.4934     NA    NA
       <NA>           179   -0.1327  0.8795    -0.1509   -1.869   1.603     0.8802  1.004 1.002

# add_vif() errors are clean

    Code
      add_vif(tbl_summary(trial, include = age))
    Condition
      Error:
      ! The `x` argument must be a `tbl_regression` table, not <tbl_summary>.

---

    Code
      add_vif(tbl_uvregression(trial, y = age, include = c(marker, grade), method = lm))
    Condition
      Error:
      ! The `x` argument must be a `tbl_regression` table, not <tbl_uvregression>.

---

    Code
      add_vif(tbl_regression(fit_gvif), "VIF")
    Condition
      Error:
      ! The `statistic` argument must be one of "GVIF", "df", "aGVIF", not "VIF".

---

    Code
      add_vif(tbl_regression(fit_vif), "GVIF")
    Condition
      Error:
      ! The `statistic` argument must be one of "VIF", not "GVIF".

---

    Code
      add_vif(tbl_regression(lm(age ~ marker, trial)))
    Condition
      Error:
      ! `add_vif()` needs a model with at least two terms.

---

    Code
      add_vif(tbl_regression(fit_vif), estimate_fun = 1)
    Condition
      Error:
      ! The `estimate_fun` argument must be a function.

