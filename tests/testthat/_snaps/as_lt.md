# as_lt() returns an lt table built from named calls

    Code
      snap_lt(x)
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

# each styling feature reaches the lt spec

    Code
      snap_lt(modify_column_hide(modify_footnote_spanning_header(
        modify_spanning_header(x, all_stat_cols() ~ "**Arm**"), "Randomized",
        columns = stat_1), stat_2), include = c(lt_spanner, starts_with("lt_footnote")))
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Age", "Grade", "I", "II", "III"],
          "stat_1": ["59 (51, 66)", "", "25 (26%)", "40 (42%)", "30 (32%)"]
        },
        "auto_format": false,
        "auto_label": false,
        "spanners": [
          {
            "label": ["<strong>Arm</strong><span hidden> [</span><sup class=\"lt-fnref\">1</sup><span hidden>]</span>"],
            "columns": ["stat_1"]
          }
        ],
        "footnotes": [
          {
            "text": ["Randomized"],
            "location": {
              "type": "column_spanners",
              "spanners": ["<strong>Arm</strong>"]
            }
          },
          {
            "text": ["Median (Q1, Q3); n (%)"],
            "location": {
              "type": "column_labels",
              "columns": ["stat_1"]
            }
          }
        ]
      }
      })</script>

---

    Code
      snap_lt(merged, include = lt_label)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Age", "Grade", "I", "II", "III"],
          "stat_1": ["59 (51, 66)", "", "25 (26%)", "40 (42%)", "30 (32%)"],
          "stat_2": ["62 (54, 71)", "", "37 (35%)", "43 (41%)", "25 (24%)"],
          "statistic": ["3,699 (0.043)", "2.39 (0.3)", "—", "—", "—"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "stat_1": ["<strong>Drug A</strong><br>N = 95"],
              "stat_2": ["<strong>Drug B</strong><br>N = 105"],
              "statistic": ["<strong>Statistic</strong>"]
            }
          }
        ],
        "auto_format": false,
        "auto_label": false
      }
      })</script>

---

    Code
      snap_lt(modify_abbreviation(modify_source_note(modify_footnote_header(
        modify_header(x, label = "<em>Variable</em>", text_interpret = "html"),
        "**not markdown**", columns = stat_1, text_interpret = "none"), "<b>raw</b>",
      text_interpret = "html"), "N = number", text_interpret = "none"), include = c(
        lt_label, starts_with("lt_footnote"), starts_with("lt_note"), lt_css), css = "https://example.com/tables.css")
    Output
      <link rel="stylesheet" href="https://example.com/tables.css">
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Age", "Grade", "I", "II", "III"],
          "stat_1": ["59 (51, 66)", "", "25 (26%)", "40 (42%)", "30 (32%)"],
          "stat_2": ["62 (54, 71)", "", "37 (35%)", "43 (41%)", "25 (24%)"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<em>Variable</em>"],
              "stat_1": ["<strong>Drug A</strong><br>N = 95"],
              "stat_2": ["<strong>Drug B</strong><br>N = 105"]
            }
          }
        ],
        "auto_format": false,
        "auto_label": false,
        "footnotes": [
          {
            "text": "**not markdown**",
            "location": {
              "type": "column_labels",
              "columns": ["stat_1"]
            }
          },
          {
            "text": ["Median (Q1, Q3); n (%)"],
            "location": {
              "type": "column_labels",
              "columns": ["stat_2"]
            }
          }
        ],
        "notes": [
          "Abbreviation: N = number",
          ["<b>raw</b>"]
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

