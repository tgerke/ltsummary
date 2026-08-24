# add_difference_row() adds reference-minus-compared rows below each variable

    Code
      snap_body(x)
    Output
       variable            test_name var_type    var_label row_type       label                        stat_1         stat_2           
       num                 t.test    continuous  A number  label          A number                     2.0 (1.0, 3.0) 15.0 (10.0, 20.0)
       num-row_difference  t.test    <NA>        <NA>      difference_row Mean Difference              <NA>           -13              
       cat                 smd       categorical cat       label          cat                          <NA>           <NA>             
       cat                 smd       categorical cat       level          x                            2 (67%)        1 (33%)          
       cat                 smd       categorical cat       level          y                            1 (33%)        2 (67%)          
       cat-row_difference  smd       <NA>        <NA>      difference_row Standardized Mean Difference <NA>           0.71             
       flag                prop.test dichotomous flag      label          flag                         2 (67%)        1 (50%)          
       flag-row_difference prop.test <NA>        <NA>      difference_row Rate Difference              <NA>           17%              

# every comparison lands in its own column with more than two groups

    Code
      snap_body(x)
    Output
       variable           test_name var_type   var_label row_type       label            stat_1   stat_2     stat_3     
       num                t.test    continuous num       label          num              2 (1, 3) 6 (4, 8)   20 (10, 30)
       num-row_difference <NA>      <NA>       <NA>      label          Difference vs. a <NA>     <NA>       <NA>       
       num-row_difference t.test    <NA>       <NA>      difference_row Mean Difference  <NA>     -4.0       -18        
       num-row_difference t.test    <NA>       <NA>      difference_row 95% CI           <NA>     -8.2, 0.16 -43, 6.5   
       num-row_difference t.test    <NA>       <NA>      difference_row p-value          <NA>     0.055      0.088      

---

    Code
      snap_lt(x)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["num", "Difference vs. a", "Mean Difference", "95% CI", "p-value"],
          "stat_1": ["2 (1, 3)", "", "—", "—", "—"],
          "stat_2": ["6 (4, 8)", "", "-4.0", "-8.2, 0.16", "0.055"],
          "stat_3": ["20 (10, 30)", "", "-18", "-43, 6.5", "0.088"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "stat_1": ["<strong>a</strong><br>N = 3"],
              "stat_2": ["<strong>b</strong><br>N = 3"],
              "stat_3": ["<strong>c</strong><br>N = 3"]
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
          },
          {
            "type": "indent",
            "rows": [3, 4, 5],
            "level": 1
          }
        ],
        "auto_format": false,
        "auto_label": false,
        "footnotes": [
          {
            "text": ["Median (Q1, Q3)"],
            "location": {
              "type": "column_labels",
              "columns": ["stat_1", "stat_2", "stat_3"]
            }
          }
        ]
      }
      })</script>

# add_difference_row() composes with the other add_* functions

    Code
      add_overall(add_diff_row(tbl, reference = "a"))
    Condition
      Error:
      ! An error occurred in `add_overall()`, and the overall statistic cannot be added. Have variable labels changed since the original call to `tbl_summary()`?

# add_difference_row() validates its input

    Code
      add_difference_row(tbl)
    Condition
      Error:
      ! The `reference` argument cannot be missing.

---

    Code
      add_difference_row(tbl, reference = c("a", "b"))
    Condition
      Error:
      ! The `reference` argument must be length 1.

---

    Code
      add_difference_row(tbl, reference = factor("a"))
    Condition
      Error:
      ! The scalar in the `reference` argument cannot be a <factor>. Use the <character> level instead.

---

    Code
      add_difference_row(tbl, reference = "nope")
    Condition
      Error:
      ! The `reference` argument must be one of "a" and "b".

---

    Code
      add_difference_row(tbl_summary(df_three, by = g3, include = num, type = num ~
        "continuous"), reference = "d")
    Condition
      Error:
      ! The `reference` argument must be one of "a", "b", and "c".

---

    Code
      add_difference_row(tbl_summary(df_small, include = num, type = num ~
        "continuous"), reference = "a")
    Condition
      Error:
      ! Cannot run `add_difference_row()` when `tbl_summary()` does not include a `by` argument.

---

    Code
      add_difference_row(tbl, reference = "a", estimate_fun = style_sigfig)
    Condition
      Error:
      ! The `estimate_fun` argument must be a list of formulas, e.g. `estimate_fun = everything() ~ label_style_sigfig()`.

---

    Code
      add_difference_row(tbl, reference = "a", statistic = ~"estimate")
    Condition
      Error:
      ! The value passed in the `statistic` argument for variable "num" must be a character vector of "{...}" templates.

---

    Code
      add_difference_row(tbl, reference = "a", include = cat, statistic = ~
        "{p.value}")
    Condition
      Error:
      ! The "p.value" statistic in the `statistic` argument is not returned by the "smd" method for variable "cat".

