# add_difference() reports the difference in means and proportions, and the SMD

    Code
      snap_body(modify_table_body(x, function(b) b[setdiff(names(b), c("conf.low",
        "conf.high", "statistic"))]))
    Output
       variable test_name var_type    var_label row_type label    stat_1         stat_2            estimate std.error parameter p.value
       num      t.test    continuous  A number  label    A number 2.0 (1.0, 3.0) 15.0 (10.0, 20.0) -13.0000     NA    1.027     0.2299 
       cat      smd       categorical cat       label    cat      <NA>           <NA>                0.7071 0.8416       NA         NA 
       cat      smd       categorical cat       level    x        2 (67%)        1 (33%)                 NA     NA       NA         NA 
       cat      smd       categorical cat       level    y        1 (33%)        2 (67%)                 NA     NA       NA         NA 
       flag     prop.test dichotomous flag      label    flag     2 (67%)        1 (50%)             0.1667     NA    1.000     1.0000 

# methods can be chosen, with arguments, and the SMD follows the variable class

    Code
      z <- add_difference(tbl_summary(d, by = grp, include = two, type = two ~
        "categorical", missing = "no"), test = two ~ "smd")
    Message
      The following warnings were returned during `add_difference()`:
      * For variable "two": x has two levels, but they are not code as 0/1. SMD is being computed based on the values 1,2.

# the effect sizes add the standardized difference without a p-value

    Code
      snap_body(y)
    Output
       variable test_name var_type    var_label row_type label    stat_1         stat_2            estimate conf.low conf.high
       num      hedges_g  continuous  A number  label    A number 2.0 (1.0, 3.0) 15.0 (10.0, 20.0) -2.259   -4.362   -0.06821 
       cat      <NA>      categorical cat       label    cat      <NA>           <NA>                  NA       NA         NA 
       cat      <NA>      categorical cat       level    x        2 (67%)        1 (33%)               NA       NA         NA 
       cat      <NA>      categorical cat       level    y        1 (33%)        2 (67%)               NA       NA         NA 
       flag     <NA>      dichotomous flag      label    flag     2 (67%)        1 (50%)               NA       NA         NA 

# paired methods use group, and unused arguments are reported

    Code
      y <- add_difference(tbl, include = cat, test = cat ~ "smd", adj.vars = flag)
    Message
      The following errors were returned during `add_difference()`:
      * For variable "cat": The `adj.vars` argument is not used for the "smd" test.

---

    Code
      z <- add_difference(tbl, include = num, test = num ~ "ancova", test.args = num ~
        list(a = 1))
    Message
      The following errors were returned during `add_difference()`:
      * For variable "num": The `test.args` argument is not used for the "ancova" test.

# add_difference() validates its input

    Code
      x <- add_difference(tbl, include = num, test = num ~ "kruskal.test")
    Message
      The following errors were returned during `add_difference()`:
      * For variable "num": argument "x" is missing, with no default

# the difference columns work with the other functions

    Code
      snap_lt(y)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["A number", "cat", "x", "y", "flag"],
          "stat_0": ["3.0 (2.0, 10.0)", "", "3 (50%)", "3 (50%)", "3 (60%)"],
          "stat_1": ["2.0 (1.0, 3.0)", "", "2 (67%)", "1 (33%)", "2 (67%)"],
          "stat_2": ["15.0 (10.0, 20.0)", "", "1 (33%)", "2 (67%)", "1 (50%)"],
          "estimate": ["-13", "0.71", "", "", "17%"],
          "conf.low": ["-73, 47", "-0.94, 2.4", "", "", "-87%, 100%"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "stat_0": ["<strong>Overall</strong><br>N = 6"],
              "stat_1": ["<strong>a</strong><br>N = 3"],
              "stat_2": ["<strong>b</strong><br>N = 3"],
              "estimate": ["<strong>Diff.</strong>"],
              "conf.low": ["<strong>95% CI</strong>"]
            }
          },
          {
            "type": "align",
            "columns": ["label"],
            "align": "left"
          },
          {
            "type": "align",
            "columns": ["stat_0", "stat_1", "stat_2", "estimate", "conf.low"],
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
            "text": ["Median (Q1, Q3); n (%)"],
            "location": {
              "type": "column_labels",
              "columns": ["stat_0", "stat_1", "stat_2"]
            }
          },
          {
            "text": ["Welch Two Sample t-test; Standardized Mean Difference; 2-sample test for equality of proportions with continuity correction"],
            "location": {
              "type": "column_labels",
              "columns": ["estimate", "conf.low"]
            }
          }
        ],
        "notes": [
          ["Abbreviation: CI = Confidence Interval"]
        ]
      }
      })</script>

# levels picks the two groups compared and the direction

    Code
      add_difference(three)
    Condition
      Error:
      ! Cannot run `add_difference()` when the `tbl_summary(by)` column does not have exactly two levels. The `by` variable has 3 levels ("a", "b", "c"). Use the `levels` argument to select the two groups to compare, e.g. `levels = c("a", "b")`.

---

    Code
      add_difference(three, levels = "a")
    Condition
      Error:
      ! The `levels` argument must be a length-two vector; it has length 1.

---

    Code
      add_difference(three, levels = c("a", "a"))
    Condition
      Error:
      ! The `levels` argument must contain two distinct, non-missing values.

---

    Code
      add_difference(three, levels = c("a", "z"))
    Condition
      Error:
      ! Each value in the `levels` argument must be one of the `tbl_summary(by)` levels: "z" is not present. Valid levels are "a", "b", "c".

---

    Code
      snap_body(modify_table_body(x, function(b) b[setdiff(names(b), c("conf.low",
        "conf.high", "statistic"))]))
    Output
       variable test_name var_type   var_label row_type label    stat_1         stat_2            stat_3         estimate parameter p.value
       num      t.test    continuous A number  label    A number 2.0 (1.0, 3.0) 15.0 (10.0, 20.0) 5.0 (4.0, 6.0) -3       1.684     0.1444 

