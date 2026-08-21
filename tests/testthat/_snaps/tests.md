# paired tests reshape on the group column

    Code
      paired_wide(long[-1, ], "score", "time", "id", "paired.t.test")
    Condition
      Warning:
      Some values of `group` do not appear in both `by` levels; unpaired observations were dropped.
    Output
      $x1
      [1] 15  9 16 11
      
      $x2
      [1] 12  9 14 NA
      

# the registry functions validate the design

    Code
      test_t_test(trial, "age", "grade")
    Condition
      Error:
      ! The "t.test" test requires a `by` variable with exactly two levels.

---

    Code
      test_prop_test(trial, "grade", "trt")
    Condition
      Error:
      ! The "prop.test" test can only be used with dichotomous variables.

---

    Code
      test_paired_t_test(trial, "age", "trt")
    Condition
      Error:
      ! The "paired.t.test" test requires the `group` argument to identify the pairs.

---

    Code
      paired_wide(doubled, "score", "time", "id", "paired.t.test")
    Condition
      Error:
      ! Each value of `group` may appear at most once per `by` level for the "paired.t.test" test.

---

    Code
      resolve_test(1, "age", environment())
    Condition
      Error:
      ! The value passed in the `test` argument for variable "age" must be a string or a function.

