# as_lt() returns an lt table built from named calls

    Code
      cat(format(tbl, assets = FALSE))
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Age", "Unknown", "Grade", "I", "II", "III"],
          "stat_1": ["59 (51, 66)", "4", "", "25 (26%)", "40 (42%)", "30 (32%)"],
          "stat_2": ["62 (54, 71)", "7", "", "37 (35%)", "43 (41%)", "25 (24%)"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "stat_1": ["<strong>Drug A</strong><br>N = 95"],
              "stat_2": ["<strong>Drug B</strong><br>N = 105"]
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
            "rows": [2, 4, 5, 6],
            "level": 1
          },
          {
            "type": "style",
            "columns": ["label"],
            "rows": [1, 3],
            "css": "font-weight:bold"
          },
          {
            "type": "style",
            "columns": ["label"],
            "rows": [4, 5, 6],
            "css": "font-style:italic"
          }
        ],
        "auto_format": false,
        "auto_label": false,
        "spanners": [
          {
            "label": ["<strong>Treatment</strong>"],
            "columns": ["stat_1", "stat_2"]
          }
        ],
        "header": {
          "title": ["Table 1"]
        },
        "footnotes": [
          {
            "text": ["Median (Q1, Q3); n (%)"],
            "location": {
              "type": "column_labels",
              "columns": ["stat_1", "stat_2"]
            }
          },
          {
            "text": ["Cell note"],
            "location": {
              "type": "body",
              "columns": ["stat_1"],
              "rows": [2]
            }
          }
        ],
        "notes": [
          ["Abbreviations: CI = confidence interval, IQR = interquartile range"],
          ["Source: <em>trial</em>"]
        ]
      }
      })</script>

# as_lt() include= subsets the calls and css= adds a stylesheet

    Code
      as_lt(mtcars)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

# as.data.frame() mirrors gtsummary's as_tibble()

    Code
      as.data.frame(x, col_labels = "yes")
    Condition
      Error:
      ! The `col_labels` argument must be `TRUE` or `FALSE`.

