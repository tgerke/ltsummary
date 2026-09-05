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

---

    Code
      test_cohens_d(df_small, "cat", "grp")
    Condition
      Error:
      ! The "cohens_d" test requires a numeric variable; `cat` is factor.

---

    Code
      test_cohens_d(df_small, "num", "grp", group = "flag")
    Condition
      Error:
      ! The `group` argument is not used for the "cohens_d" test.

---

    Code
      test_paired_cohens_d(df_small, "num", "grp", group = "flag", adj.vars = "cat")
    Condition
      Error:
      ! The `adj.vars` argument is not used for the "paired_cohens_d" test.

---

    Code
      test_cohens_d(df_small, "num", "grp", test.args = list(reference = "a"))
    Condition
      Error:
      ! The `reference` argument is not used for the "cohens_d" test; `test.args` accepts `mu`, `alternative`, `pooled_sd`, `var.equal`.

---

    Code
      test_paired_hedges_g(df_small, "num", "grp", group = "flag", test.args = list(
        pooled_sd = FALSE))
    Condition
      Error:
      ! The `pooled_sd` argument is not used for the "paired_hedges_g" test; `test.args` accepts `mu`, `alternative`.

---

    Code
      test_cohens_d(df_small, "num", "grp", test.args = list(TRUE))
    Condition
      Error:
      ! Every element of `test.args` for the "cohens_d" test must be named.

---

    Code
      test_cohens_d(df_small, "num", "grp", test.args = list(pooled_sd = NA))
    Condition
      Error:
      ! The `pooled_sd` argument for the "cohens_d" test must be TRUE or FALSE.

---

    Code
      test_cohens_d(df_small, "num", "grp", test.args = list(mu = "0"))
    Condition
      Error:
      ! The `mu` argument for the "cohens_d" test must be a single number.

---

    Code
      test_cohens_d(df_small, "num", "grp", test.args = list(alternative = "both"))
    Condition
      Error:
      ! The `alternative` argument for the "cohens_d" test must be one of "two.sided", "less" or "greater".

---

    Code
      test_cohens_d(one_sided, "v", "g")
    Condition
      Error:
      ! The "cohens_d" test requires observations of `v` in both `by` levels.

---

    Code
      resolve_test("cohens_d", "age", environment(), "add_p")
    Condition
      Error:
      ! Could not process the `test` argument for variable "age": "cohens_d" is neither a built-in test nor the name of a function. See `?tests` for the built-in tests.

