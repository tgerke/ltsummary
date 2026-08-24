# abort() and inform() produce plain conditions without a call

    Code
      abort("Something ", "went wrong.")
    Condition
      Error:
      ! Something went wrong.

# formula_to_function() implements the lambda arguments

    Code
      formula_to_function("no")
    Condition
      Error:
      ! The `.tbl_fun` argument must be a function or a one-sided formula, e.g. `~ tbl_summary(.x)`.

