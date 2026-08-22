# add_ci() adds an interval column after each statistic column

    Code
      snap_body(x)
    Output
       variable var_type    var_label row_type label    stat_1    ci_stat_1  stat_2     ci_stat_2
       num      continuous  A number  label    A number 2.0 (1.0) -0.48, 4.5 15.0 (7.1) -49, 79  
       cat      categorical cat       label    cat      <NA>      <NA>       <NA>       <NA>     
       cat      categorical cat       level    x        2 (67%)   13%, 98%   1 (33%)    1.8%, 87%
       cat      categorical cat       level    y        1 (33%)   1.8%, 87%  2 (67%)    13%, 98% 
       flag     dichotomous flag      label    flag     2 (67%)   13%, 98%   1 (50%)    9.5%, 91%

# pattern merges the interval into the statistic column

    Code
      snap_lt(x)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["A number", "cat", "x", "y", "flag"],
          "stat_1": ["2.0 (1.0) (-0.48, 4.5)", "", "2 (67%) (13%, 98%)", "1 (33%) (1.8%, 87%)", "2 (67%) (13%, 98%)"],
          "stat_2": ["15.0 (7.1) (-49, 79)", "", "1 (33%) (1.8%, 87%)", "2 (67%) (13%, 98%)", "1 (50%) (9.5%, 91%)"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "stat_1": ["<strong>a</strong><br>N = 3 (<strong>95% CI</strong>)"],
              "stat_2": ["<strong>b</strong><br>N = 3 (<strong>95% CI</strong>)"]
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
            "rows": [3, 4],
            "level": 1
          }
        ],
        "auto_format": false,
        "auto_label": false,
        "footnotes": [
          {
            "text": ["Mean (SD); n (%)"],
            "location": {
              "type": "column_labels",
              "columns": ["stat_1", "stat_2"]
            }
          }
        ],
        "notes": [
          ["Abbreviation: CI = Confidence Interval"]
        ]
      }
      })</script>

# add_stat() adds custom columns on label or level rows

    Code
      snap_body(y)
    Output
       variable var_type    var_label row_type label    stat_1    stat_2     p.value n_obs
       num      continuous  A number  label    A number 2.0 (1.0) 15.0 (7.1) 4e-04    5   
       cat      categorical cat       label    cat      <NA>      <NA>       4e-04    6   
       cat      categorical cat       level    x        2 (67%)   1 (33%)       NA   NA   
       cat      categorical cat       level    y        1 (33%)   2 (67%)       NA   NA   
       flag     dichotomous flag      label    flag     2 (67%)   1 (50%)    4e-04    5   

# add_stat() reports conditions and validates its input

    Code
      x <- add_stat(tbl, fns = num ~ boom)
    Message
      There was an error for variable "num": boom

---

    Code
      y <- add_stat(tbl, fns = num ~ noisy)
    Message
      There was a warning for variable "num": careful

