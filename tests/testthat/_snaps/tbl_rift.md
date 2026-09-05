# tbl_rift() builds one row per design row and one column per exposure level

    Code
      snap_body(x)
    Output
       variable                 var_label                row_type label                    type                  stat_1        stat_2            
       Response                 Response                 label    Response                                       <NA>          <NA>              
       Responders/N (risk)      Responders/N (risk)      level    Responders/N (risk)      outcomes/total (risk) 22/93 (0.24)  24/100 (0.24)     
       Risk ratio (95% CI)      Risk ratio (95% CI)      level    Risk ratio (95% CI)      rr                    1 (reference) 1.01 (0.61, 1.68) 
       Risk difference (95% CI) Risk difference (95% CI) level    Risk difference (95% CI) rd                    0 (reference) 0.00 (-0.12, 0.12)
       row_5                                             label                                                   <NA>          <NA>              
       Age, mean (SD)           Age, mean (SD)           label    Age, mean (SD)           mean (sd)             58.93 (10.75) 62.38 (12.26)     

---

    Code
      snap_lt(x)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Response", "Responders/N (risk)", "Risk ratio (95% CI)", "Risk difference (95% CI)", "", "Age, mean (SD)"],
          "stat_1": ["", "22/93 (0.24)", "1 (reference)", "0 (reference)", "", "58.93 (10.75)"],
          "stat_2": ["", "24/100 (0.24)", "1.01 (0.61, 1.68)", "0.00 (-0.12, 0.12)", "", "62.38 (12.26)"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Chemotherapy Treatment</strong>"],
              "stat_1": ["<strong>Drug A</strong>"],
              "stat_2": ["<strong>Drug B</strong>"]
            }
          },
          {
            "type": "align",
            "columns": ["label"],
            "align": "left"
          },
          {
            "type": "align",
            "columns": ["stat_1", "stat_2"],
            "align": "center"
          },
          {
            "type": "indent",
            "rows": [2, 3, 4],
            "level": 1
          },
          {
            "type": "style",
            "columns": ["label"],
            "rows": [1],
            "css": "font-weight:bold"
          }
        ],
        "auto_format": false,
        "auto_label": false
      }
      })</script>

# the survival rows, strata, joint models and the trend column

    Code
      snap_body(x)
    Output
       variable                     var_label                    row_type label                        type         stat_0            stat_1            stat_2             trend            
       Deaths/N                     Deaths/N                     label    Deaths/N                     events/total 93/200            54/95             39/105             <NA>             
       Rate per 100 months (95% CI) Rate per 100 months (95% CI) label    Rate per 100 months (95% CI) rate (ci)    2.4 (1.9, 2.9)    3.0 (2.3, 4.0)    1.8 (1.3, 2.5)     <NA>             
       Hazard ratio (95% CI)        Hazard ratio (95% CI)        label    Hazard ratio (95% CI)        hr           <NA>              1 (reference)     0.61 (0.40, 0.93)  0.99 (0.98, 1.01)
       12-month survival (95% CI)   12-month survival (95% CI)   label    12-month survival (95% CI)   surv (ci)    0.84 (0.79, 0.89) 0.79 (0.71, 0.88) 0.89 (0.83, 0.95)  <NA>             
       Survival difference          Survival difference          label    Survival difference          survdiff     <NA>              0 (reference)     0.10 (-0.01, 0.20) <NA>             
       Grade I: deaths/N            Grade I: deaths/N            label    Grade I: deaths/N            events/total 23/62             12/25             11/37              <NA>             
       Grade I: HR                  Grade I: HR                  label    Grade I: HR                  hr           <NA>              1 (reference)     0.53 (0.23, 1.20)  <NA>             
       Joint, grade I               Joint, grade I               label    Joint, grade I               hr_joint     <NA>              1 (reference)     0.52 (0.22, 1.23)  <NA>             
       Joint, grade II              Joint, grade II              label    Joint, grade II              hr_joint     <NA>              1.03 (0.50, 2.16) 0.92 (0.44, 1.96)  <NA>             

