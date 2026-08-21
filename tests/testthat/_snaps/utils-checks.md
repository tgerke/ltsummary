# validators name the argument in their messages

    Code
      check_data_frame(my_arg)
    Condition
      Error:
      ! The `my_arg` argument must be a data frame, not <list>.

---

    Code
      check_class(my_arg, "character")
    Condition
      Error:
      ! The `my_arg` argument must be of class <character>, not <list>.

---

    Code
      check_class(NULL, c("character", "factor"), arg = "x")
    Condition
      Error:
      ! The `x` argument must be of class <character> or <factor>, not `NULL`.

---

    Code
      check_string(my_arg)
    Condition
      Error:
      ! The `my_arg` argument must be a string.

---

    Code
      check_string(c("a", "b"), arg = "label")
    Condition
      Error:
      ! The `label` argument must be a string.

---

    Code
      check_string("", arg = "label", allow_empty = FALSE)
    Condition
      Error:
      ! The `label` argument must be a non-empty string.

---

    Code
      check_character(c("a", NA), arg = "include")
    Condition
      Error:
      ! The `include` argument must be a character vector without missing values.

---

    Code
      check_scalar_logical(NA, arg = "last")
    Condition
      Error:
      ! The `last` argument must be `TRUE` or `FALSE`.

---

    Code
      check_scalar_integerish(1.5, arg = "digits")
    Condition
      Error:
      ! The `digits` argument must be a whole number.

---

    Code
      check_scalar_integerish(0, arg = "digits", min = 1)
    Condition
      Error:
      ! The `digits` argument must be a whole number of at least 1.

---

    Code
      check_function("mean", arg = "pvalue_fun")
    Condition
      Error:
      ! The `pvalue_fun` argument must be a function.

---

    Code
      check_ltsummary(mtcars, arg = "x")
    Condition
      Error:
      ! The `x` argument must be an object created by a table function such as `tbl_summary()`, not <data.frame>.

# arg_match() behaves like match.arg() with a clearer message

    Code
      arg_match("c", c("a", "b"), arg = "percent")
    Condition
      Error:
      ! The `percent` argument must be one of "a", "b".

---

    Code
      arg_match(c("a", "b"), c("a", "b", "c"), arg = "percent")
    Condition
      Error:
      ! The `percent` argument must be one of "a", "b", "c".

