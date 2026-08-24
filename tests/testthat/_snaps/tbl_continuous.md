# add_p() swapped tests error with a by variable, keeping the test name

    Code
      y <- add_p(x, test = ~"t.test")
    Message
      The following errors were returned during `add_p()`:
      * For variable "cat": The "t.test" test cannot be used when the `by` argument is specified.

# add_p() has no default with `group`

    Code
      add_p(x, group = flag)
    Condition
      Error:
      ! There is no default test for variable "cat". Set a value in the `test` argument or exclude it with `include = -cat`.

# tbl_continuous() table bodies are stable

    Code
      snap_body(tbl_continuous(df_small, variable = num, include = c(cat, flag)))
    Output
       variable var_type    var_label row_type label stat_0          
       cat      categorical cat       label    cat   <NA>            
       cat      categorical cat       level    x     2.0 (1.0, 3.0)  
       cat      categorical cat       level    y     10.0 (2.0, 20.0)
       flag     categorical flag      label    flag  <NA>            
       flag     categorical flag      level    FALSE 2.0 (2.0, 2.0)  
       flag     categorical flag      level    TRUE  3.0 (1.0, 10.0) 

---

    Code
      snap_body(tbl_continuous(df_small, variable = num, by = grp, include = cat))
    Output
       variable var_type    var_label row_type label stat_1         stat_2           
       cat      categorical cat       label    cat   <NA>           <NA>             
       cat      categorical cat       level    x     2.0 (1.0, 3.0) NA (NA, NA)      
       cat      categorical cat       level    y     2.0 (2.0, 2.0) 15.0 (10.0, 20.0)

---

    Code
      snap_body(tbl_continuous(df_small, variable = num, by = grp, include = c(cat,
        flag), value = list(flag = "TRUE"), statistic = list(cat = "{mean} ({sd})")))
    Output
       variable var_type    var_label row_type label stat_1         stat_2           
       cat      categorical cat       label    cat   <NA>           <NA>             
       cat      categorical cat       level    x     2.0 (1.4)      NA (NA)          
       cat      categorical cat       level    y     2.0 (NA)       15.0 (7.1)       
       flag     dichotomous flag      label    flag  2.0 (1.0, 3.0) 10.0 (10.0, 10.0)

---

    Code
      snap_body(add_p(tbl_continuous(df_small, variable = num, by = grp, include = cat)))
    Output
       variable test_name  var_type    var_label row_type label stat_1         stat_2            statistic p.value
       cat      anova_2way categorical cat       label    cat   <NA>           <NA>              3.9       0.2041 
       cat      anova_2way categorical cat       level    x     2.0 (1.0, 3.0) NA (NA, NA)        NA           NA 
       cat      anova_2way categorical cat       level    y     2.0 (2.0, 2.0) 15.0 (10.0, 20.0)  NA           NA 

---

    Code
      snap_body(add_overall(tbl_continuous(df_small, variable = num, by = grp,
        include = cat)))
    Output
       variable var_type    var_label row_type label stat_0           stat_1         stat_2           
       cat      categorical cat       label    cat   <NA>             <NA>           <NA>             
       cat      categorical cat       level    x     2.0 (1.0, 3.0)   2.0 (1.0, 3.0) NA (NA, NA)      
       cat      categorical cat       level    y     10.0 (2.0, 20.0) 2.0 (2.0, 2.0) 15.0 (10.0, 20.0)

# tbl_continuous() lt specs are stable

    Code
      snap_lt(add_p(tbl_continuous(df_small, variable = num, by = grp, include = cat)))
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["cat", "x", "y"],
          "stat_1": ["", "2.0 (1.0, 3.0)", "2.0 (2.0, 2.0)"],
          "stat_2": ["", "NA (NA, NA)", "15.0 (10.0, 20.0)"],
          "p.value": ["0.2", "", ""]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "stat_1": ["<strong>a</strong><br>N = 3"],
              "stat_2": ["<strong>b</strong><br>N = 3"],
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
            "rows": [2, 3],
            "level": 1
          }
        ],
        "auto_format": false,
        "auto_label": false,
        "footnotes": [
          {
            "text": ["A number: Median (Q1, Q3)"],
            "location": {
              "type": "column_labels",
              "columns": ["stat_1", "stat_2"]
            }
          },
          {
            "text": ["Two-way ANOVA"],
            "location": {
              "type": "column_labels",
              "columns": ["p.value"]
            }
          }
        ]
      }
      })</script>

# tbl_continuous() rejects malformed arguments

    Code
      tbl_continuous(df_small)
    Condition
      Error:
      ! The `variable` argument must be length 1.

---

    Code
      tbl_continuous(df_small, variable = c(num, cat))
    Condition
      Error:
      ! The `variable` argument must be length 1.

---

    Code
      tbl_continuous(df_small, variable = num, by = c(grp, cat), include = flag)
    Condition
      Error:
      ! The `by` argument must be length 1 or empty. Use `tbl_strata()` for more than one `by` variable.

---

    Code
      tbl_continuous(df_small[c("num", "grp")], variable = num, by = grp)
    Condition
      Error:
      ! The `include` argument must select at least one variable.

---

    Code
      tbl_continuous(df_small, variable = num, include = cat, statistic = ~ c(
        "{mean}", "{sd}"))
    Condition
      Error:
      ! The value passed in the `statistic` argument for variable "cat" must be a string.

---

    Code
      tbl_continuous(df_small, variable = num, include = cat, statistic = ~
        "{n} ({p}%)")
    Condition
      Error:
      ! Statistic "n" is not available for variable "cat". Select among "mean", "sd", "var", "median", "min", "max", "sum", percentiles "p0" to "p100", "N_obs", "N_miss", "N_nonmiss", "p_miss", "p_nonmiss", or the name of a function.

---

    Code
      tbl_continuous(df_small, variable = num, include = cat, value = list(cat = "zzz"))
    Condition
      Error:
      ! The value "zzz" passed in the `value` argument for variable "cat" is not one of its levels or observed values: "x", "y".

---

    Code
      tbl_continuous(df_small, variable = num, include = cat, label = list(cat = 1))
    Condition
      Error:
      ! The value passed in the `label` argument for variable "cat" must be a string.

