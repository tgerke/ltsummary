# separate_p_footnotes() replaces the combined add_p() footnote

    Code
      snap_styling(x, "footnote_body")
    Output
       column  rows                                           footnote                   text_interpret replace remove
       p.value ~variable %in% "age" & row_type %in% "label"   Wilcoxon rank sum test     md             TRUE    FALSE 
       p.value ~variable %in% "grade" & row_type %in% "label" Pearson's Chi-squared test md             TRUE    FALSE 

---

    Code
      snap_lt(x)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Age", "Unknown", "Grade", "I", "II", "III"],
          "stat_1": ["59 (51, 66)", "4", "", "25 (26%)", "40 (42%)", "30 (32%)"],
          "stat_2": ["62 (54, 71)", "7", "", "37 (35%)", "43 (41%)", "25 (24%)"],
          "p.value": ["0.043", "", "0.3", "", "", ""]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "stat_1": ["<strong>Drug A</strong><br>N = 95"],
              "stat_2": ["<strong>Drug B</strong><br>N = 105"],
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
            "columns": ["stat_1", "stat_2", "p.value"],
            "align": "center"
          },
          {
            "type": "indent",
            "rows": [2, 4, 5, 6],
            "level": 1
          }
        ],
        "auto_format": false,
        "auto_label": false,
        "footnotes": [
          {
            "text": ["Median (Q1, Q3); n (%)"],
            "location": {
              "type": "column_labels",
              "columns": ["stat_1", "stat_2"]
            }
          },
          {
            "text": ["Wilcoxon rank sum test"],
            "location": {
              "type": "body",
              "columns": ["p.value"],
              "rows": [1]
            }
          },
          {
            "text": ["Pearson's Chi-squared test"],
            "location": {
              "type": "body",
              "columns": ["p.value"],
              "rows": [3]
            }
          }
        ]
      }
      })</script>

# separate_p_footnotes() validates its input

    Code
      separate_p_footnotes(tbl)
    Condition
      Error:
      ! One (and only one) of `add_p()` and `add_difference()` needs to be run before `separate_p_footnotes()`.

---

    Code
      separate_p_footnotes(both)
    Condition
      Error:
      ! One (and only one) of `add_p()` and `add_difference()` needs to be run before `separate_p_footnotes()`.

---

    Code
      separate_p_footnotes(tbl_regression(lm(age ~ marker, trial)))
    Condition
      Error:
      ! The `x` argument must be of class <tbl_summary>, not <tbl_regression>.

