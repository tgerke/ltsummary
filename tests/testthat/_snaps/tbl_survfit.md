# tbl_survfit() reports survival probabilities at times

    Code
      snap_body(x)
    Output
       variable var_label row_type label stat_1            stat_2         
       grp      Group     label    Group <NA>              <NA>           
       grp      Group     level    a     50% (19%, 100%)   0% (—, —)      
       grp      Group     level    b     100% (100%, 100%) 75% (43%, 100%)

# tbl_survfit() reports survival quantiles with probs

    Code
      snap_body(x)
    Output
       variable var_label row_type label stat_1      
       grp      Group     label    Group <NA>        
       grp      Group     level    a     3.0 (1.0, —)
       grp      Group     level    b     7.0 (5.0, —)

# add_p() compares survival curves with the survdiff and coxph tests

    Code
      snap_body(x)
    Output
       variable      test_name var_label row_type label   stat_1            statistic p.value
       ..overall_1.. <NA>      Overall   label    Overall 75% (50%, 100%)      NA          NA
       grp           logrank   Group     label    Group   <NA>              5.348     0.02075
       grp           logrank   Group     level    a       50% (19%, 100%)      NA          NA
       grp           logrank   Group     level    b       100% (100%, 100%)    NA          NA

# add_n() and add_nevent() count observations and events

    Code
      snap_body(x)
    Output
       variable      var_label row_type label   N  nevent stat_1           
       ..overall_1.. Overall   label    Overall  8  5     75% (50%, 100%)  
       grp           Group     label    Group    8  5     <NA>             
       grp           Group     level    a       NA NA     50% (19%, 100%)  
       grp           Group     level    b       NA NA     100% (100%, 100%)

# the header stats and the modifier functions work on survival tables

    Code
      show_header_names(x)
    Output
       Column Name Header               time*
       label       "**Characteristic**"      
       N           "**N**"                   
       stat_1      "**Time 2**"         2    
       stat_2      "**Time 6**"         6    
       p.value     "**p-value**"             
      
      * These values may be placed into headers with `modify_header()`, e.g. "**{level}**, N = {n}".

---

    Code
      snap_lt(y)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Group", "a", "b"],
          "N": ["8", "", ""],
          "stat_1": ["", "50% (19%, 100%)", "100% (100%, 100%)"],
          "stat_2": ["", "0% (—, —)", "75% (43%, 100%)"],
          "p.value": ["0.021", "", ""]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "N": ["<strong>N</strong>"],
              "stat_1": ["<strong>Day 2</strong>"],
              "stat_2": ["<strong>Day 6</strong>"],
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
            "columns": ["N", "stat_1", "stat_2", "p.value"],
            "align": "center"
          },
          {
            "type": "indent",
            "rows": [2, 3],
            "level": 1
          },
          {
            "type": "style",
            "columns": ["label"],
            "rows": [1],
            "css": "font-weight:bold"
          },
          {
            "type": "style",
            "columns": ["p.value"],
            "rows": [1],
            "css": "font-weight:bold"
          }
        ],
        "auto_format": false,
        "auto_label": false,
        "header": {
          "title": ["Survival"]
        },
        "footnotes": [
          {
            "text": ["Log-rank test"],
            "location": {
              "type": "column_labels",
              "columns": ["p.value"]
            }
          }
        ]
      }
      })</script>

