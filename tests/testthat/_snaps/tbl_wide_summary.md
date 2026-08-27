# continuous statistics go wide, one column per element

    Code
      snap_body(x)
    Output
       variable var_type   var_label            row_type label                stat_1 stat_2    
       age      continuous Age                  label    Age                  60     53, 68    
       marker   continuous Marker Level (ng/mL) label    Marker Level (ng/mL) 0.68   0.36, 1.19

---

    Code
      snap_lt(x)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Age", "Marker Level (ng/mL)"],
          "stat_1": ["60", "0.68"],
          "stat_2": ["53, 68", "0.36, 1.19"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "stat_1": ["<strong>Median</strong>"],
              "stat_2": ["<strong>Q1, Q3</strong>"]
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
          }
        ],
        "auto_format": false,
        "auto_label": false
      }
      })</script>

# tbl_wide_summary() validates its input

    Code
      tbl_wide_summary(trial, include = c(age, grade))
    Condition
      Error:
      ! The summary types must all be "continuous" or all be "categorical" and "dichotomous".

---

    Code
      tbl_wide_summary(trial, include = age, type = age ~ "continuous2")
    Condition
      Error:
      ! The summary types must all be "continuous" or all be "categorical" and "dichotomous".

---

    Code
      tbl_wide_summary(trial, include = age, statistic = ~"{median}")
    Condition
      Error:
      ! The `statistic` argument must be a character vector without missing values.

---

    Code
      tbl_wide_summary(trial, include = age, statistic = character())
    Condition
      Error:
      ! The `statistic` argument must be a character vector without missing values.

