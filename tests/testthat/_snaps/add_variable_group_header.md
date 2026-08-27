# add_variable_group_header() inserts the header row above the group

    Code
      snap_body(x)
    Output
       variable var_type    var_label            row_type       label                stat_0           
       <NA>     <NA>        <NA>                 variable_group the header           <NA>             
       age      continuous  Age                  label          Age                  60 (53, 68)      
       marker   continuous  Marker Level (ng/mL) label          Marker Level (ng/mL) 0.68 (0.36, 1.19)
       grade    categorical Grade                label          Grade                <NA>             
       grade    categorical Grade                level          I                    62 (31%)         
       grade    categorical Grade                level          II                   83 (42%)         
       grade    categorical Grade                level          III                  55 (28%)         

# a mid-table group and stacked headers compose

    Code
      snap_lt(x)
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Measures", "Age", "Marker Level (ng/mL)", "Tumor Facts", "T Stage", "T1", "T2", "T3", "T4", "Grade", "I", "II", "III"],
          "stat_0": ["", "60 (53, 68)", "0.68 (0.36, 1.19)", "", "", "51 (26%)", "54 (27%)", "45 (23%)", "50 (25%)", "", "62 (31%)", "83 (42%)", "55 (28%)"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "stat_0": ["<strong>N = 200</strong>"]
            }
          },
          {
            "type": "align",
            "columns": ["label"],
            "align": "left"
          },
          {
            "type": "align",
            "columns": ["stat_0"],
            "align": "center"
          },
          {
            "type": "indent",
            "rows": [2, 3],
            "level": 1
          },
          {
            "type": "indent",
            "rows": [5, 6, 7, 8, 9, 10, 11, 12, 13],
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
              "columns": ["stat_0"]
            }
          }
        ]
      }
      })</script>

# add_variable_group_header() validates its input

    Code
      add_variable_group_header(tbl, header = 1, variables = age)
    Condition
      Error:
      ! The `header` argument must be a string.

---

    Code
      add_variable_group_header(tbl, header = "H")
    Condition
      Error:
      ! The `variables` argument cannot be missing.

---

    Code
      add_variable_group_header(modify_column_hide(tbl, label), header = "H",
      variables = age)
    Condition
      Error:
      ! The table must include columns "variable", "row_type", and "label" in `x$table_body`, and the "label" column must be the first column shown.

