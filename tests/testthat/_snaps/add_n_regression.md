# add_n() on a regression table reports observations on label and level rows

    Code
      snap_body(both)
    Output
       variable var_label var_type    reference_row row_type header_row N_obs N   coefficients_type coefficients_label label  stat_n term     var_class var_nlevels contrasts       contrasts_type n_obs
       marker   marker    continuous     NA         label       NA      179   179 generic           Beta               marker 179    marker   numeric   NA          <NA>            <NA>           179  
       grade    grade     categorical    NA         label     TRUE      179   179 generic           Beta               grade  179    <NA>     factor     3          contr.treatment treatment       NA  
       grade    grade     categorical  TRUE         level    FALSE      179   179 generic           Beta               I       57    gradeI   factor     3          contr.treatment treatment       57  
       grade    grade     categorical FALSE         level    FALSE      179   179 generic           Beta               II      76    gradeII  factor     3          contr.treatment treatment       76  
       grade    grade     categorical FALSE         level    FALSE      179   179 generic           Beta               III     46    gradeIII factor     3          contr.treatment treatment       46  
       estimate std.error statistic conf.low conf.high p.value
       -0.1327  0.8795    -0.1509   -1.869   1.603     0.8802 
            NA      NA         NA       NA      NA         NA 
            NA      NA         NA       NA      NA         NA 
       -0.5800  2.0430    -0.2839   -4.612   3.452     0.7768 
       -1.5890  2.3150    -0.6863   -6.158   2.980     0.4934 

---

    Code
      add_n(tbl_regression(m), location = "column")
    Condition
      Error:
      ! The `location` argument must be one or both of "label" and "level".

