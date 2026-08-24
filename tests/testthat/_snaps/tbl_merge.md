# tbl_merge() joins tables side by side and renames their columns

    Code
      snap_body(m)
    Output
       variable row_type var_label label    var_type_1  stat_1_1       stat_2_1          var_type_2  n_2  stat_1_2       stat_2_2         
       num      label    A number  A number continuous  2.0 (1.0, 3.0) 15.0 (10.0, 20.0) continuous  5    2.0 (1.0, 3.0) 15.0 (10.0, 20.0)
       cat      label    cat       cat      categorical <NA>           <NA>              categorical 6    <NA>           <NA>             
       cat      level    cat       x        categorical 2 (67%)        1 (33%)           categorical <NA> 2 (67%)        1 (33%)          
       cat      level    cat       y        categorical 1 (33%)        2 (67%)           categorical <NA> 1 (33%)        2 (67%)          

# styling follows the renamed columns of a regression merge

    Code
      snap_styling(m, "fmt_missing")
    Output
       column      rows                       symbol
       estimate_2  ~reference_row_2 %in% TRUE —     
       conf.low_2  ~reference_row_2 %in% TRUE —     
       std.error_2 ~reference_row_2 %in% TRUE —     
       statistic_2 ~reference_row_2 %in% TRUE —     
       estimate_1  ~reference_row_1 %in% TRUE —     
       conf.low_1  ~reference_row_1 %in% TRUE —     
       std.error_1 ~reference_row_1 %in% TRUE —     
       statistic_1 ~reference_row_1 %in% TRUE —     

# rows found only in a later table are appended

    Code
      m <- tbl_merge(list(t1, t2))
    Message
      The number rows in the tables to be merged do not match, which may result in rows appearing out of order.
      ℹ See `tbl_merge()` help file for details. Use `quiet=TRUE` to silence message.

# duplicate merge keys warn and expand to every match

    Code
      m <- tbl_merge(list(tt, t1))
    Message
      The number rows in the tables to be merged do not match, which may result in rows appearing out of order.
      ℹ See `tbl_merge()` help file for details. Use `quiet=TRUE` to silence message.

# inline_text() reads cells from a merged table

    Code
      inline_text(m, variable = num)
    Condition
      Error:
      ! Arguments `column` and `pattern` cannot both be empty.

# a merged table renders with one spanner run per table

    Code
      snap_lt(m, include = c(lt_label, starts_with("lt_spanner")))
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["A number", "Unknown"],
          "stat_1_1": ["2.0 (1.0, 3.0)", "0"],
          "stat_2_1": ["15.0 (10.0, 20.0)", "1"],
          "stat_1_2": ["2.0 (1.0, 3.0)", "0"],
          "stat_2_2": ["15.0 (10.0, 20.0)", "1"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "stat_1_1": ["<strong>a</strong><br>N = 3"],
              "stat_2_1": ["<strong>b</strong><br>N = 3"],
              "stat_1_2": ["<strong>a</strong><br>N = 3"],
              "stat_2_2": ["<strong>b</strong><br>N = 3"]
            }
          }
        ],
        "auto_format": false,
        "auto_label": false,
        "spanners": [
          {
            "label": ["<strong>Table 2</strong>"],
            "columns": ["stat_1_2", "stat_2_2"]
          },
          {
            "label": ["<strong>Table 1</strong>"],
            "columns": ["stat_1_1", "stat_2_1"]
          }
        ]
      }
      })</script>

# tbl_merge() validates its input

    Code
      tbl_merge(t1)
    Condition
      Error:
      ! Expecting argument `tbls` to be class <list>, e.g. `tbl_merge(tbls = list(tbl1, tbl2))`.

---

    Code
      tbl_merge(list(t1, "a"))
    Condition
      Error:
      ! All objects in `tbls` list must be class <ltsummary>.

---

    Code
      tbl_merge(list())
    Condition
      Error:
      ! The `tbls` argument cannot be an empty list.

---

    Code
      tbl_merge(list(t1, t1), tab_spanner = TRUE)
    Condition
      Error:
      ! The `tab_spanner` argument must be `NULL`, FALSE, or class <character>.

---

    Code
      tbl_merge(list(t1, t1), tab_spanner = "one")
    Condition
      Error:
      ! The lengths of arguments `tbls` and `tab_spanner` must be the same.

---

    Code
      tbl_merge(list(t1, t1), tbl_ids = "a")
    Condition
      Error:
      ! Arguments `tbls` and `tbl_ids` must be the same length.

---

    Code
      tbl_merge(list(t1, t1), tbl_ids = 1:2)
    Condition
      Error:
      ! The `tbl_ids` argument must be class <character> or empty, not a <integer> object.

---

    Code
      tbl_merge(list(t1, t1), merge_vars = "nonexistent")
    Condition
      Error:
      ! The tables in the `tbls` argument do not share any columns specified in `merge_vars` argument and merge cannot be performed.

