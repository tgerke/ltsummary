# tidy_model() keeps rank-deficient terms and accepts tidy_fun

    Code
      tidy_model(lm(age ~ marker, trial), tidy_fun = function(x, ...) data.frame(a = 1))
    Condition
      Error:
      ! The `tidy_fun` function must return a data frame with `term` and `estimate` columns.

# tidy_terms() applies include, intercept, show_single_row and labels

    Code
      tidy_terms(m, tidy, show_single_row = "grade")
    Condition
      Error:
      ! Variable "grade" was incorrectly requested to be printed on a single row with `show_single_row`; it has 2 coefficients.

