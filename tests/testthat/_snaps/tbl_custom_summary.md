# cells hold the stat_fns results, hand-computed

    Code
      snap_body(x)
    Output
       variable var_type    var_label row_type label   stat_1 stat_2
       grade    categorical grade     label    grade   <NA>   <NA>  
       grade    categorical grade     level    I       15.0   50.0  
       grade    categorical grade     level    II      30.0   70.0  
       grade    categorical grade     level    III     NA     NA    
       grade    categorical grade     missing  Unknown 1      0     

---

    Code
      snap_lt(x)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["grade", "I", "II", "III", "Unknown"],
          "stat_1": ["", "15.0", "30.0", "NA", "1"],
          "stat_2": ["", "50.0", "70.0", "NA", "0"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "stat_1": ["<strong>A</strong><br>N = 4"],
              "stat_2": ["<strong>B</strong><br>N = 4"]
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
            "rows": [2, 3, 4, 5],
            "level": 1
          }
        ],
        "auto_format": false,
        "auto_label": false,
        "footnotes": [
          {
            "text": ["m"],
            "location": {
              "type": "column_labels",
              "columns": ["stat_1", "stat_2"]
            }
          }
        ]
      }
      })</script>

# tbl_custom_summary() validates and reports

    Code
      tbl_custom_summary(trial, include = age, statistic = ~"{m}")
    Condition
      Error:
      ! The `stat_fns` argument cannot be missing.

---

    Code
      tbl_custom_summary(trial, include = age, stat_fns = ~fn)
    Condition
      Error:
      ! The `statistic` argument cannot be missing.

---

    Code
      tbl_custom_summary(trial, include = age, stat_fns = ~"nope", statistic = ~"{m}")
    Condition
      Error:
      ! Each value passed in the `stat_fns` argument must be a function.

---

    Code
      tbl_custom_summary(trial, include = age, stat_fns = ~fn, statistic = ~"{nope}")
    Condition
      Error:
      ! Statistic "nope" is not available for variable "age". Select among "N_obs", "N_miss", "N_nonmiss", "p_miss", "p_nonmiss", "m".

---

    Code
      x <- tbl_custom_summary(trial, include = age, stat_fns = ~bad, statistic = ~
        "{m}")
    Message
      The following errors were returned during `tbl_custom_summary()`:
      * For variable "age" and "m" statistic: the `stat_fns` function must return a one-row data frame

# tbl_custom_summary() validates its arguments and reports stat_fns conditions

    Code
      x <- tbl_custom_summary(df_small, include = num, stat_fns = ~boom, statistic = ~
        "{m}", type = num ~ "continuous")
    Message
      The following errors were returned during `tbl_custom_summary()`:
      * For variable "num" and "m" statistic: boom

---

    Code
      y <- tbl_custom_summary(df_small, include = num, stat_fns = ~noisy, statistic = ~
        "{m}", type = num ~ "continuous")
    Message
      The following warnings were returned during `tbl_custom_summary()`:
      * For variable "num" and "m" statistic: careful

