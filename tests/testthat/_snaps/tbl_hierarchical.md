# tbl_hierarchical() counts distinct subjects against the denominator

    Code
      snap_body(x)
    Output
       row_type group1                       group1_level var_label variable                     label                         stat_1  stat_2 
       level    ..ard_hierarchical_overall.. <NA>         <NA>      ..ard_hierarchical_overall.. Number of patients with event 3 (75%) 2 (50%)
       level    soc                          GI           <NA>      soc                          GI                            3 (75%) 2 (50%)
       level    soc                          GI           <NA>      term                         Naus                          2 (50%) 2 (50%)
       level    soc                          GI           <NA>      term                         Vomi                          1 (25%) 0 (0%) 
       level    soc                          Nerv         <NA>      soc                          Nerv                          2 (50%) 1 (25%)
       level    soc                          Nerv         <NA>      term                         Dizz                          1 (25%) 0 (0%) 
       level    soc                          Nerv         <NA>      term                         Head                          1 (25%) 1 (25%)

---

    Code
      snap_lt(x)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Number of patients with event", "GI", "Naus", "Vomi", "Nerv", "Dizz", "Head"],
          "stat_1": ["3 (75%)", "3 (75%)", "2 (50%)", "1 (25%)", "2 (50%)", "1 (25%)", "1 (25%)"],
          "stat_2": ["2 (50%)", "2 (50%)", "2 (50%)", "0 (0%)", "1 (25%)", "0 (0%)", "1 (25%)"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>soc</strong><br>    <strong>term</strong>"],
              "stat_1": ["<strong>A</strong><br>N = 4"],
              "stat_2": ["<strong>B</strong><br>N = 4"]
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
            "rows": [3, 4, 6, 7],
            "level": 1
          }
        ],
        "auto_format": false,
        "auto_label": false,
        "footnotes": [
          {
            "text": ["n (%)"],
            "location": {
              "type": "column_labels",
              "columns": ["stat_1", "stat_2"]
            }
          }
        ]
      }
      })</script>

# tbl_hierarchical_count() counts rows and needs no denominator

    Code
      snap_body(x)
    Output
       row_type group1 group1_level var_label variable label stat_1 stat_2
       level    soc    GI           <NA>      soc      GI    3      2     
       level    soc    GI           <NA>      term     Naus  2      2     
       level    soc    GI           <NA>      term     Vomi  1      0     
       level    soc    Nerv         <NA>      soc      Nerv  3      1     
       level    soc    Nerv         <NA>      term     Dizz  1      0     
       level    soc    Nerv         <NA>      term     Head  2      1     

# rows with missing hierarchy or by values are dropped with a message

    Code
      x <- tbl_hierarchical(ae_na, variables = c(soc, term), by = trt, denominator = adsl_small,
      id = id)
    Message
      Removing 1 row from `data` with NA or NaN values in "trt", "soc", and "term" columns.

# tbl_hierarchical() and tbl_hierarchical_count() validate their input

    Code
      tbl_hierarchical(ae_small, variables = c(soc, term))
    Condition
      Error:
      ! The `id` argument cannot be missing.

---

    Code
      tbl_hierarchical(ae_small, variables = c(soc, term), id = id)
    Condition
      Error:
      ! The `denominator` argument cannot be missing.

---

    Code
      tbl_hierarchical(ae_small, variables = c(soc, term), id = id, denominator = "nope")
    Condition
      Error:
      ! The `denominator` argument must be a data frame or an integer.

---

    Code
      tbl_hierarchical(ae_small, variables = c(soc, term), by = trt, id = id,
      denominator = data.frame(id = 1:8))
    Condition
      Error:
      ! The class of the "trt" column in the `data` data frame (<character>) must match the class in the `denominator` data frame (<NULL>).

---

    Code
      tbl_hierarchical(ae_small, variables = c(soc, term), id = id, denominator = adsl_small,
      statistic = ~"{mean}")
    Condition
      Error:
      ! Values passed in the `statistic` argument must be strings with glue elements containing one or more of "n", "N", "p".

---

    Code
      tbl_hierarchical_count(ae_small, variables = c(soc, term), statistic = ~
      "{n} ({p}%)")
    Condition
      Error:
      ! Values passed in the `statistic` argument must be strings with glue elements containing one or more of "n".

