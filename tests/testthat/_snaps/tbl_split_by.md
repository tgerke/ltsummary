# a list of tables splits again by row number and by level

    Code
      tbl_split_by_rows(s, row_numbers = 6)
    Condition
      Error:
      ! The `row_numbers` argument is out of bounds. Must be between 1 and 5.

---

    Code
      tbl_split_by_rows(s)
    Condition
      Error:
      ! One and only one of the following arguments may be specified: `variables`, `row_numbers`, and `variable_level`.

---

    Code
      tbl_split_by_rows(s, variables = grade, row_numbers = 1)
    Condition
      Error:
      ! One and only one of the following arguments may be specified: `variables`, `row_numbers`, and `variable_level`.

# the split object prints each table under its header

    Code
      print(s, print_engine = "data.frame")
    Message
      
      ── Printing 2 Tables ──
      
      ── Table 1 of 2 
    Output
       **Characteristic** **Drug A**  \nN = 95 **Drug B**  \nN = 105
                      Age          59 (51, 66)           62 (54, 71)
    Message
      
      ── Table 2 of 2 
    Output
       **Characteristic** **Drug A**  \nN = 95 **Drug B**  \nN = 105
                    Grade                 <NA>                  <NA>
                        I             25 (26%)              37 (35%)
                       II             40 (42%)              43 (41%)
                      III             30 (32%)              25 (24%)
                  T Stage                 <NA>                  <NA>
                       T1             27 (28%)              24 (23%)
                       T2             25 (26%)              29 (28%)
                       T3             25 (26%)              20 (19%)
                       T4             18 (19%)              32 (30%)

---

    Code
      print(tbl_split_by_rows(tbl, variables = stage), print_engine = "data.frame")
    Message
      
      ── Printing 1 Table ──
      
      ── Table 1 of 1 
    Output
       **Characteristic** **Drug A**  \nN = 95 **Drug B**  \nN = 105
                      Age          59 (51, 66)           62 (54, 71)
                    Grade                 <NA>                  <NA>
                        I             25 (26%)              37 (35%)
                       II             40 (42%)              43 (41%)
                      III             30 (32%)              25 (24%)
                  T Stage                 <NA>                  <NA>
                       T1             27 (28%)              24 (23%)
                       T2             25 (26%)              29 (28%)
                       T3             25 (26%)              20 (19%)
                       T4             18 (19%)              32 (30%)

---

    Code
      print(tbl_split_by_rows(tbl, variable_level = var_label), print_engine = "data.frame")
    Message
      
      ── Printing 3 Tables ──
      
      ── Table 1 of 3: Age 
    Output
       **Characteristic** **Drug A**  \nN = 95 **Drug B**  \nN = 105
                      Age          59 (51, 66)           62 (54, 71)
    Message
      
      ── Table 2 of 3: Grade 
    Output
       **Characteristic** **Drug A**  \nN = 95 **Drug B**  \nN = 105
                    Grade                 <NA>                  <NA>
                        I             25 (26%)              37 (35%)
                       II             40 (42%)              43 (41%)
                      III             30 (32%)              25 (24%)
    Message
      
      ── Table 3 of 3: T Stage 
    Output
       **Characteristic** **Drug A**  \nN = 95 **Drug B**  \nN = 105
                  T Stage                 <NA>                  <NA>
                       T1             27 (28%)              24 (23%)
                       T2             25 (26%)              29 (28%)
                       T3             25 (26%)              20 (19%)
                       T4             18 (19%)              32 (30%)

---

    Code
      snap_lt(s[[1]])
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Age"],
          "stat_1": ["59 (51, 66)"],
          "stat_2": ["62 (54, 71)"]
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
          }
        ]
      }
      })</script>

# tbl_split_by_rows() and tbl_split_by_columns() validate their input

    Code
      tbl_split_by_rows(tbl)
    Condition
      Error:
      ! One and only one of the following arguments may be specified: `variables`, `row_numbers`, and `variable_level`.

---

    Code
      tbl_split_by_rows(tbl, variables = age, row_numbers = 1)
    Condition
      Error:
      ! One and only one of the following arguments may be specified: `variables`, `row_numbers`, and `variable_level`.

---

    Code
      tbl_split_by_rows(tbl, row_numbers = 99)
    Condition
      Error:
      ! The `row_numbers` argument is out of bounds. Must be between 1 and 10.

---

    Code
      tbl_split_by_rows(tbl, row_numbers = 1.5)
    Condition
      Error:
      ! The `row_numbers` argument must be integers.

---

    Code
      tbl_split_by_rows(tbl, variable_level = c(variable, label))
    Condition
      Error:
      ! The `variable_level` argument may only select a single column when specified.

---

    Code
      tbl_split_by_rows(no_var, variables = age)
    Condition
      Error:
      ! The `variables` argument cannot be specified when `x$table_body` does not have a column named "variable".

---

    Code
      tbl_split_by_columns(tbl)
    Condition
      Error:
      ! The `groups` argument cannot be missing.

---

    Code
      tbl_split_by_columns(tbl, groups = list(1))
    Condition
      Error:
      ! Each element of the `groups` argument's list must be a character vector.

---

    Code
      tbl_split_by_columns(tbl, groups = list("nope"))
    Condition
      Error:
      ! Column "nope" selected in the `groups` argument does not exist. Select among "variable", "var_type", "var_label", "row_type", "label", "stat_1", "stat_2".

