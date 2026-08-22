# tbl_regression() reproduces gtsummary's logistic regression table

    Code
      snap_body(x)
    Output
       variable var_label var_type    reference_row row_type header_row N_obs N_event N   nevent coefficients_type coefficients_label label   term    var_class var_nlevels contrasts       contrasts_type
       age      Age       continuous     NA         label       NA      183   58      183 58     logistic          log(OR)            Age     age     numeric   NA          <NA>            <NA>          
       stage    T Stage   categorical    NA         label     TRUE      183   58      183 58     logistic          log(OR)            T Stage <NA>    factor     4          contr.treatment treatment     
       stage    T Stage   categorical  TRUE         level    FALSE      183   58      183 58     logistic          log(OR)            T1      stageT1 factor     4          contr.treatment treatment     
       stage    T Stage   categorical FALSE         level    FALSE      183   58      183 58     logistic          log(OR)            T2      stageT2 factor     4          contr.treatment treatment     
       stage    T Stage   categorical FALSE         level    FALSE      183   58      183 58     logistic          log(OR)            T3      stageT3 factor     4          contr.treatment treatment     
       stage    T Stage   categorical FALSE         level    FALSE      183   58      183 58     logistic          log(OR)            T4      stageT4 factor     4          contr.treatment treatment     
       n_obs n_event estimate std.error statistic conf.low  conf.high p.value
       183   58       0.01939 0.01147    1.6910   -0.002764 0.0424    0.09086
        NA   NA            NA      NA        NA          NA     NA         NA
        50   18            NA      NA        NA          NA     NA         NA
        51   13      -0.54140 0.44000   -1.2310   -1.420000 0.3145    0.21850
        39   14      -0.05953 0.45040   -0.1322   -0.952700 0.8220    0.89480
        43   13      -0.23110 0.44820   -0.5156   -1.123000 0.6441    0.60620

---

    Code
      show_header_names(x)
    Output
       Column Name Header               N*  N_event*
       label       "**Characteristic**" 183 58      
       estimate    "**log(OR)**"        183 58      
       conf.low    "**95% CI**"         183 58      
       p.value     "**p-value**"        183 58      
      
      * These values may be placed into headers with `modify_header()`, e.g. "**{level}**, N = {n}".

# exponentiate changes the header, abbreviation and formatting

    Code
      snap_lt(x)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Age", "T Stage", "T1", "T2", "T3", "T4"],
          "estimate": ["1.0", "", "—", "0.6", "0.9", "0.8"],
          "conf.low": ["1.0, 1.0", "", "—", "0.2, 1.4", "0.4, 2.3", "0.3, 1.9"],
          "p.value": ["0.091", "", "", "0.2", "0.9", "0.6"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "estimate": ["<strong>OR</strong>"],
              "conf.low": ["<strong>95% CI</strong>"],
              "p.value": ["<strong>p-value</strong>"]
            }
          },
          {
            "type": "align",
            "columns": ["label"],
            "align": "left"
          },
          {
            "type": "align",
            "columns": ["estimate", "conf.low", "p.value"],
            "align": "center"
          },
          {
            "type": "indent",
            "rows": [3, 4, 5, 6],
            "level": 1
          }
        ],
        "auto_format": false,
        "auto_label": false,
        "notes": [
          ["Abbreviations: CI = Confidence Interval, OR = Odds Ratio"]
        ]
      }
      })</script>

# Poisson, linear and Cox models get their own headers

    Code
      snap_body(z)
    Output
       variable var_label var_type    reference_row row_type header_row N_obs N_event N   nevent coefficients_type coefficients_label label term     var_class var_nlevels contrasts       contrasts_type
       age      Age       continuous     NA         label       NA      189   103     189 103    prop_hazard       HR                 Age   age      numeric   NA          <NA>            <NA>          
       grade    Grade     categorical    NA         label     TRUE      189   103     189 103    prop_hazard       HR                 Grade <NA>     factor     3          contr.treatment treatment     
       grade    Grade     categorical  TRUE         level    FALSE      189   103     189 103    prop_hazard       HR                 I     gradeI   factor     3          contr.treatment treatment     
       grade    Grade     categorical FALSE         level    FALSE      189   103     189 103    prop_hazard       HR                 II    gradeII  factor     3          contr.treatment treatment     
       grade    Grade     categorical FALSE         level    FALSE      189   103     189 103    prop_hazard       HR                 III   gradeIII factor     3          contr.treatment treatment     
       n_obs n_event estimate std.error statistic conf.low conf.high p.value
       189   103     1.007    0.007025  0.9364    0.9928   1.021     0.34910
        NA    NA        NA          NA      NA        NA      NA          NA
        66    31        NA          NA      NA        NA      NA          NA
        62    31     1.198    0.254100  0.7105    0.7279   1.971     0.47740
        61    41     1.799    0.238400  2.4620    1.1270   2.870     0.01381

# interactions are labelled by their parts

    Code
      snap_body(x)
    Output
       variable           var_label                   var_type    reference_row row_type header_row N_obs N   coefficients_type coefficients_label label                         term                       
       trt                Tx                          dichotomous    NA         label     TRUE      183   183 generic           Beta               Tx                            <NA>                       
       trt                Tx                          dichotomous  TRUE         level    FALSE      183   183 generic           Beta               Drug A                        trtDrug A                  
       trt                Tx                          dichotomous FALSE         level    FALSE      183   183 generic           Beta               Drug B                        trtDrug B                  
       grade              Grade                       categorical    NA         label     TRUE      183   183 generic           Beta               Grade                         <NA>                       
       grade              Grade                       categorical  TRUE         level    FALSE      183   183 generic           Beta               I                             gradeI                     
       grade              Grade                       categorical FALSE         level    FALSE      183   183 generic           Beta               II                            gradeII                    
       grade              Grade                       categorical FALSE         level    FALSE      183   183 generic           Beta               III                           gradeIII                   
       response           Tumor Response              continuous     NA         label       NA      183   183 generic           Beta               Tumor Response                response                   
       trt:grade          Tx * Grade                  interaction    NA         label     TRUE      183   183 generic           Beta               Tx * Grade                    <NA>                       
       trt:grade          Tx * Grade                  interaction    NA         level    FALSE      183   183 generic           Beta               Drug B * II                   trtDrug B:gradeII          
       trt:grade          Tx * Grade                  interaction    NA         level    FALSE      183   183 generic           Beta               Drug B * III                  trtDrug B:gradeIII         
       trt:response       Tx * Tumor Response         interaction    NA         label     TRUE      183   183 generic           Beta               Tx * Tumor Response           <NA>                       
       trt:response       Tx * Tumor Response         interaction    NA         level    FALSE      183   183 generic           Beta               Drug B * Tumor Response       trtDrug B:response         
       grade:response     Grade * Tumor Response      interaction    NA         label     TRUE      183   183 generic           Beta               Grade * Tumor Response        <NA>                       
       grade:response     Grade * Tumor Response      interaction    NA         level    FALSE      183   183 generic           Beta               II * Tumor Response           gradeII:response           
       grade:response     Grade * Tumor Response      interaction    NA         level    FALSE      183   183 generic           Beta               III * Tumor Response          gradeIII:response          
       trt:grade:response Tx * Grade * Tumor Response interaction    NA         label     TRUE      183   183 generic           Beta               Tx * Grade * Tumor Response   <NA>                       
       trt:grade:response Tx * Grade * Tumor Response interaction    NA         level    FALSE      183   183 generic           Beta               Drug B * II * Tumor Response  trtDrug B:gradeII:response 
       trt:grade:response Tx * Grade * Tumor Response interaction    NA         level    FALSE      183   183 generic           Beta               Drug B * III * Tumor Response trtDrug B:gradeIII:response
       var_class var_nlevels contrasts       contrasts_type n_obs estimate std.error statistic conf.low conf.high p.value
       character  2          contr.treatment treatment       NA        NA      NA          NA       NA      NA        NA 
       character  2          contr.treatment treatment       89        NA      NA          NA       NA      NA        NA 
       character  2          contr.treatment treatment       94   -0.6147   4.441    -0.13840   -9.382   8.152    0.8901 
       factor     3          contr.treatment treatment       NA        NA      NA          NA       NA      NA        NA 
       factor     3          contr.treatment treatment       65        NA      NA          NA       NA      NA        NA 
       factor     3          contr.treatment treatment       58    0.1436   4.266     0.03367   -8.277   8.564    0.9732 
       factor     3          contr.treatment treatment       60    4.4800   4.766     0.94000   -4.928  13.890    0.3486 
       integer   NA          <NA>            <NA>           183    4.7800   5.928     0.80640   -6.921  16.480    0.4211 
       <NA>      NA          <NA>            <NA>            NA        NA      NA          NA       NA      NA        NA 
       <NA>      NA          <NA>            <NA>            29    4.1720   6.373     0.65470   -8.408  16.750    0.5136 
       <NA>      NA          <NA>            <NA>            33   -2.9450   6.515    -0.45210  -15.800   9.914    0.6518 
       <NA>      NA          <NA>            <NA>            NA        NA      NA          NA       NA      NA        NA 
       <NA>      NA          <NA>            <NA>            94    1.2690   7.920     0.16020  -14.370  16.900    0.8729 
       <NA>      NA          <NA>            <NA>            NA        NA      NA          NA       NA      NA        NA 
       <NA>      NA          <NA>            <NA>            58   -4.3580   8.674    -0.50240  -21.480  12.760    0.6160 
       <NA>      NA          <NA>            <NA>            60   -0.5633   8.190    -0.06878  -16.730  15.600    0.9452 
       <NA>      NA          <NA>            <NA>            NA        NA      NA          NA       NA      NA        NA 
       <NA>      NA          <NA>            <NA>            29    1.2880  11.630     0.11070  -21.680  24.250    0.9120 
       <NA>      NA          <NA>            <NA>            33   -5.2500  11.390    -0.46080  -27.740  17.240    0.6455 

# tbl_regression() validates its input

    Code
      tbl_regression()
    Condition
      Error:
      ! The `x` argument cannot be missing.

---

    Code
      tbl_regression(mod_lm, exponentiate = "yes")
    Condition
      Error:
      ! The `exponentiate` argument must be `TRUE` or `FALSE`.

---

    Code
      tbl_regression(mod_lm, conf.level = 95)
    Condition
      Error:
      ! The `conf.level` argument must be a number between 0 and 1.

---

    Code
      tbl_regression(mod_lm, estimate_fun = "style_sigfig")
    Condition
      Error:
      ! The `estimate_fun` argument must be a function.

---

    Code
      tbl_regression(mod_lm, tidy_fun = "broom::tidy")
    Condition
      Error:
      ! The `tidy_fun` argument must be a function.

---

    Code
      tbl_regression(mod_lm, include = nope)
    Condition
      Error:
      ! Column "nope" selected in the `include` argument does not exist. Select among "(Intercept)", "am".

---

    Code
      tbl_regression(mod_lm, label = list(am ~ 1))
    Condition
      Error:
      ! The value passed in the `label` argument for variable "am" must be a string.

---

    Code
      tbl_regression(mod_logistic, show_single_row = stage)
    Condition
      Error:
      ! Variable "stage" was incorrectly requested to be printed on a single row with `show_single_row`; it has 3 coefficients.

---

    Code
      tbl_regression(mod_lm, intercept = NA)
    Condition
      Error:
      ! The `intercept` argument must be `TRUE` or `FALSE`.

