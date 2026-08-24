# tbl_strata() builds one table per stratum and merges them

    Code
      snap_body(x)
    Output
       variable row_type var_label label    var_type_1 stat_0_1          var_type_2 stat_0_2            
       num      label    A number  A number continuous 2.00 (1.00, 3.00) continuous 15.00 (10.00, 20.00)

# tbl_strata() validates its input

    Code
      tbl_strata(1)
    Condition
      Error:
      ! The `data` argument must be a data frame, not <numeric>.

---

    Code
      tbl_strata(df_small)
    Condition
      Error:
      ! The `strata` argument cannot be missing.

---

    Code
      tbl_strata(df_small, strata = grp)
    Condition
      Error:
      ! The `.tbl_fun` argument cannot be missing.

---

    Code
      tbl_strata(df_small, strata = grp, .tbl_fun = "no")
    Condition
      Error:
      ! The `.tbl_fun` argument must be a function or a one-sided formula, e.g. `~ tbl_summary(.x)`.

---

    Code
      tbl_strata(df_small, strata = grp, .tbl_fun = ~ tbl_summary(.x), .header = 1)
    Condition
      Error:
      ! The `.header` argument must be a string.

---

    Code
      tbl_strata(df_small, strata = grp, .tbl_fun = ~ tbl_summary(.x), .combine_with = "nope")
    Condition
      Error:
      ! The `.combine_with` argument must be one of "tbl_merge", "tbl_stack".

---

    Code
      tbl_strata(df_small, strata = grp, .tbl_fun = ~ tbl_summary(.x), .combine_args = list(
        1))
    Condition
      Error:
      ! The `.combine_args` argument must be a named list.

---

    Code
      tbl_strata(df_small, strata = starts_with("zzz"), .tbl_fun = ~ tbl_summary(.x))
    Condition
      Error:
      ! At least one column must be selected in the `strata` argument.

