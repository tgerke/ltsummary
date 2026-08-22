# tbl_cross() counts cells and margins

    Code
      snap_body(x)
    Output
       variable  var_type    var_label row_type label stat_1 stat_2 stat_0
       cat       categorical cat       label    cat   <NA>   <NA>   <NA>  
       cat       categorical cat       level    x     2      1      3     
       cat       categorical cat       level    y     1      2      3     
       ..total.. dichotomous Total     label    Total 3      3      6     

# add_p() compares the two variables of a cross table

    Code
      snap_body(x)
    Output
       variable  test_name             var_type    var_label row_type label   stat_1 stat_2 stat_0 parameter statistic p.value
       stage     chisq.test.no.correct categorical T Stage   label    T Stage <NA>   <NA>   <NA>    3        4.459     0.2159 
       stage     chisq.test.no.correct categorical T Stage   level    T1      27     24     51     NA           NA         NA 
       stage     chisq.test.no.correct categorical T Stage   level    T2      25     29     54     NA           NA         NA 
       stage     chisq.test.no.correct categorical T Stage   level    T3      25     20     45     NA           NA         NA 
       stage     chisq.test.no.correct categorical T Stage   level    T4      18     32     50     NA           NA         NA 
       ..total.. <NA>                  dichotomous Total     label    Total   95     105    200    NA           NA         NA 

# add_p(source_note = TRUE) moves the p-value below the table

    Code
      snap_lt(x)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["T Stage", "T1", "T2", "T3", "T4", "Total"],
          "stat_1": ["", "27", "25", "25", "18", "95"],
          "stat_2": ["", "24", "29", "20", "32", "105"],
          "stat_0": ["", "51", "54", "45", "50", "200"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": [""],
              "stat_1": ["Drug A"],
              "stat_2": ["Drug B"],
              "stat_0": ["Total"]
            }
          },
          {
            "type": "align",
            "columns": ["label"],
            "align": "left"
          },
          {
            "type": "align",
            "columns": ["stat_1", "stat_2", "stat_0"],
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
        "spanners": [
          {
            "label": ["Chemotherapy Treatment"],
            "columns": ["stat_1", "stat_2"]
          }
        ],
        "notes": [
          ["Pearson's Chi-squared test, p=0.2"]
        ]
      }
      })</script>

# the modifier functions work on a cross table

    Code
      snap_lt(x)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["cat", "x", "y", "Total"],
          "stat_1": ["", "2", "1", "3"],
          "stat_2": ["", "1", "2", "3"],
          "stat_0": ["", "3", "3", "6"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": [""],
              "stat_1": ["a"],
              "stat_2": ["b"],
              "stat_0": ["<strong>All</strong>"]
            }
          },
          {
            "type": "align",
            "columns": ["label"],
            "align": "left"
          },
          {
            "type": "align",
            "columns": ["stat_1", "stat_2", "stat_0"],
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
            "rows": [1, 4],
            "css": "font-weight:bold"
          }
        ],
        "auto_format": false,
        "auto_label": false,
        "spanners": [
          {
            "label": ["<strong>Group</strong>"],
            "columns": ["stat_1", "stat_2"]
          }
        ],
        "header": {
          "title": ["Cross table"]
        }
      }
      })</script>

