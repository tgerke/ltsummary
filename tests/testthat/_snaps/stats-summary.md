# assign_default_values() fills and validates dichotomous values

    Code
      assign_default_values(d, "x", list(), list(x = "dichotomous"))
    Condition
      Error:
      ! Variable "x" is summarized as dichotomous but no `value` could be determined. Specify the level to show, e.g. `value = list(x ~ "1")`.

---

    Code
      assign_default_values(d, "grade", list(grade = "IV"), list(grade = "dichotomous"))
    Condition
      Error:
      ! The value "IV" passed in the `value` argument for variable "grade" is not one of its levels or observed values: "I", "II", "III".

# assign_summary_digits() builds formatting functions per statistic

    Code
      assign_summary_digits(trial, statistic["age"], type["age"], digits = list(age = 1.5))
    Condition
      Error:
      ! Error in the `digits` argument for variable "age": values must be whole numbers or functions.

# continuous_stat_fun() resolves built-ins, percentiles, and user functions

    Code
      continuous_stat_fun("nope", environment())
    Condition
      Error:
      ! Statistic "nope" is not a built-in summary statistic and no function with that name was found.

# check_statistic_available() rejects unknown statistics

    Code
      check_statistic_available("{N} ({mean})", "continuous", "age", environment())
    Condition
      Error:
      ! Statistic "N" is not available for variable "age". Select among "mean", "sd", "var", "median", "min", "max", "sum", percentiles "p0" to "p100", "N_obs", "N_miss", "N_nonmiss", "p_miss", "p_nonmiss", or the name of a function.

---

    Code
      check_statistic_available("{mean}", "categorical", "grade", environment())
    Condition
      Error:
      ! Statistic "mean" is not available for variable "grade". Select among "n", "N", "p", "N_obs", "N_miss", "N_nonmiss", "p_miss", "p_nonmiss".

---

    Code
      check_statistic_available("no braces", "continuous", "age", environment())
    Condition
      Error:
      ! The statistic for variable "age" must reference at least one statistic in curly braces, e.g. "{mean} ({sd})".

