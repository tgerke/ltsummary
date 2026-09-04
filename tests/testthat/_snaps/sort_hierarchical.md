# descending sort orders sections and rows by their summed counts

    Code
      snap_body(x)
    Output
       row_type group1                       group1_level var_label variable                     label                         stat_1  stat_2 
       level    ..ard_hierarchical_overall.. <NA>         <NA>      ..ard_hierarchical_overall.. Number of patients with event 3 (75%) 2 (50%)
       level    soc                          GI           <NA>      soc                          GI                            3 (75%) 2 (50%)
       level    soc                          GI           <NA>      term                         Naus                          2 (50%) 2 (50%)
       level    soc                          GI           <NA>      term                         Vomi                          1 (25%) 0 (0%) 
       level    soc                          Nerv         <NA>      soc                          Nerv                          2 (50%) 1 (25%)
       level    soc                          Nerv         <NA>      term                         Head                          1 (25%) 1 (25%)
       level    soc                          Nerv         <NA>      term                         Dizz                          1 (25%) 0 (0%) 

# sorting a variable outside include sums its children, with a message

    Code
      x <- sort_hierarchical(t2)
    Message
      The rates for "soc" have been estimated by summing the "term" rates. Due to unique counting of values within "id", "soc", and "term", the summed rates may not reflect the true rates. See the `Details` section of `sort_hierarchical()` for an alternative method that uses true rates.

# styling survives the permutation because selectors are predicates

    Code
      snap_lt(x)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Number of patients with event", "GI", "Naus", "Vomi", "Nerv", "Head", "Dizz"],
          "stat_1": ["3 (75%)", "3 (75%)", "2 (50%)", "1 (25%)", "2 (50%)", "1 (25%)", "1 (25%)"],
          "stat_2": ["2 (50%)", "2 (50%)", "2 (50%)", "0 (0%)", "1 (25%)", "1 (25%)", "0 (0%)"]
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

# sort_hierarchical() validates its input

    Code
      sort_hierarchical(tbl, sort = ~"upwards")
    Condition
      Error:
      ! Sorting type must be either "descending" or "alphanumeric" for all variables.

---

    Code
      sort_hierarchical(tbl_summary(trial, include = age))
    Condition
      Error:
      ! `sort_hierarchical()` is available for `tbl_hierarchical` and `tbl_hierarchical_count` tables, not <tbl_summary>.

---

    Code
      sort_hierarchical(trial)
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

# by_level ranks the rows by one arm's counts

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
      sort_hierarchical(tbl, by_level = "C")
    Condition
      Error:
      ! The `by_level` argument must be one of "A", "B", not "C".

---

    Code
      sort_hierarchical(tbl, by_level = c("A", "B"))
    Condition
      Error:
      ! The `by_level` argument must be a single level of the `by` variable.

---

    Code
      sort_hierarchical(no_by, by_level = "A")
    Condition
      Error:
      ! The `by_level` argument cannot be used because `x` has no `by` variable.

