# tbl_likert() counts within each variable's non-missing denominator

    Code
      snap_body(x)
    Output
       variable row_type var_label  label      stat_1  stat_2  stat_3 
       q1       label    Question 1 Question 1 2 (50%) 1 (25%) 1 (25%)
       q2       label    q2         q2         2 (33%) 1 (17%) 3 (50%)

---

    Code
      snap_lt(x)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Question 1", "q2"],
          "stat_1": ["2 (50%)", "2 (33%)"],
          "stat_2": ["1 (25%)", "1 (17%)"],
          "stat_3": ["1 (25%)", "3 (50%)"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "stat_1": ["<strong>Low</strong>"],
              "stat_2": ["<strong>Mid</strong>"],
              "stat_3": ["<strong>High</strong>"]
            }
          },
          {
            "type": "align",
            "columns": ["label"],
            "align": "left"
          },
          {
            "type": "align",
            "columns": ["stat_1", "stat_2", "stat_3"],
            "align": "center"
          }
        ],
        "auto_format": false,
        "auto_label": false
      }
      })</script>

# tbl_likert() validates its input

    Code
      tbl_likert(data.frame(a = 1:3))
    Condition
      Error:
      ! All variables in the `include` argument must be factors. Variable "a" is not.

---

    Code
      tbl_likert(df_mix)
    Condition
      Error:
      ! All variables in the `include` argument must have the same factor levels. Variable "q1" has levels "a" and variable "q2" has levels "a", "b". Give the variables identical levels with `factor(x, levels = )`.

---

    Code
      tbl_likert(df_lik, sort = "up")
    Condition
      Error:
      ! The `sort` argument must be one of "ascending", "descending".

---

    Code
      tbl_likert(df_lik, statistic = ~"mean")
    Condition
      Error:
      ! The `statistic` argument string for variable "q1" does not contain any glue element, e.g. "{n} ({p}%)".

---

    Code
      tbl_likert(df_lik, statistic = ~"{mean}")
    Condition
      Error:
      ! Statistic "mean" is not valid for variable "q1". Select one or more of "n", "N", and "p".

---

    Code
      tbl_likert(df_lik, statistic = ~ c("{n}", "{p}"))
    Condition
      Error:
      ! The value passed in the `statistic` argument for variable "q1" must be a string.

