# tbl_stack() stacks bodies and scopes styling to each table

    Code
      snap_body(x)
    Output
       groupname_col tbl_id1 variable var_type    var_label row_type label    stat_1         stat_2           
       A             1       num      continuous  A number  label    A number 2.0 (1.0, 3.0) 15.0 (10.0, 20.0)
       A             1       num      continuous  A number  missing  Unknown  0              1                
       B             2       cat      categorical cat       label    cat      <NA>           <NA>             
       B             2       cat      categorical cat       level    x        2 (67%)        1 (33%)          
       B             2       cat      categorical cat       level    y        1 (33%)        2 (67%)          

# stacking stacked tables nests with tbl_id2

    Code
      snap_styling(x, "indent")
    Output
       column rows                                                                     n_spaces
       label  ~tbl_id2 == 2L & (tbl_id1 == 2L & (row_type %in% c("level", "missing"))) 4       
       label  ~tbl_id2 == 2L & (tbl_id1 == 1L & (row_type %in% c("level", "missing"))) 4       
       label  ~tbl_id2 == 1L & (tbl_id1 == 2L & (row_type %in% c("level", "missing"))) 4       
       label  ~tbl_id2 == 1L & (tbl_id1 == 1L & (row_type %in% c("level", "missing"))) 4       

# a grouped stack renders with lt row groups

    Code
      snap_lt(x, include = c(lt_label, lt_group, lt_indent))
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["A number", "Unknown", "A number", "Unknown"],
          "stat_0": ["3.0 (2.0, 10.0)", "1", "3.0 (2.0, 10.0)", "1"]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "stat_0": ["<strong>N = 6</strong>"]
            }
          },
          {
            "type": "row_group",
            "label": "A",
            "rows": [1, 2]
          },
          {
            "type": "row_group",
            "label": "B",
            "rows": [3, 4]
          },
          {
            "type": "indent",
            "rows": [4],
            "level": 1
          }
        ],
        "auto_format": false,
        "auto_label": false
      }
      })</script>

# differing headers are reported unless quiet

    Code
      x <- tbl_stack(list(tA, tB))
    Message
      Column headers among stacked tables differ.
      ℹ Use `modify_header()` to update or `quiet = TRUE` to suppress this message.
      Table 1 Column Name   Header
      label                 "**Var A**"
      stat_0                "**N = 6**"
      Table 2 Column Name   Header
      label                 "**Var B**"
      stat_0                "**N = 6**"

# tbl_stack() validates its input

    Code
      tbl_stack(t1)
    Condition
      Error:
      ! The `tbls` argument must be class <list>, not a <tbl_summary> object.

---

    Code
      tbl_stack(list(t1, "a"))
    Condition
      Error:
      ! Each element of the list `tbls` must be class <ltsummary>.

---

    Code
      tbl_stack(list())
    Condition
      Error:
      ! The `tbls` argument cannot be an empty list.

---

    Code
      tbl_stack(list(t1, t1), group_header = "only one")
    Condition
      Error:
      ! The `group_header` argument must be length 2 or empty.

---

    Code
      tbl_stack(list(t1, t1), group_header = 1:2)
    Condition
      Error:
      ! The `group_header` argument must be class <character> or empty, not a <integer> object.

---

    Code
      tbl_stack(list(t1, t1), quiet = "yes")
    Condition
      Error:
      ! The `quiet` argument must be `TRUE` or `FALSE`.

---

    Code
      tbl_stack(list(t1, t1), attr_order = 3)
    Condition
      Error:
      ! The `attr_order` argument must be in the interval `[1, 2]`.

---

    Code
      tbl_stack(list(t1, t1), attr_order = 1.5)
    Condition
      Error:
      ! The `attr_order` argument must be an integer vector.

---

    Code
      tbl_stack(list(t1, t1), tbl_ids = "a")
    Condition
      Error:
      ! Arguments `tbls` and `tbl_ids` must be the same length.

---

    Code
      tbl_stack(list(t1, t1), tbl_ids = 1:2)
    Condition
      Error:
      ! The `tbl_ids` argument must be class <character> or empty, not a <integer> object.

---

    Code
      tbl_stack(list(t1, t1), tbl_id_lbls = "a")
    Condition
      Error:
      ! Arguments `tbls` and `tbl_id_lbls` must be the same length.

