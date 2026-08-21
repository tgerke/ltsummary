# eval_select() supports negative selections

    Code
      sel(c(age, -trt))
    Condition
      Error:
      ! The `columns` argument cannot mix positive and negative selections.

# selectors print and validate their arguments

    Code
      print(all_continuous())
    Output
      <ltsummary selector> all_continuous()

---

    Code
      all_continuous(continuous2 = NA)
    Condition
      Error:
      ! The `continuous2` argument must be `TRUE` or `FALSE`.

---

    Code
      all_tests(1)
    Condition
      Error:
      ! The `tests` argument must be a character vector without missing values.

# eval_select() errors are informative

    Code
      sel(nope)
    Condition
      Error:
      ! Column "nope" selected in the `columns` argument does not exist. Select among "trt", "age", "marker", "stage", "grade", "response", "death", "ttdeath".

---

    Code
      sel(c(age, "nope", "also"))
    Condition
      Error:
      ! Column "nope" selected in the `columns` argument does not exist. Select among "trt", "age", "marker", "stage", "grade", "response", "death", "ttdeath".

---

    Code
      sel(all_continuous())
    Condition
      Error:
      ! `all_continuous()` can only be used to select variables of a summary table.

---

    Code
      eval_select(quote(all_tests("t.test")), nms, meta = meta)
    Condition
      Error:
      ! `all_tests()` can only be used after `add_p()` or `add_difference()`.

---

    Code
      sel(!age)
    Condition
      Error:
      ! `!` is not supported when selecting columns; use `-` to exclude columns.

---

    Code
      sel(age & grade)
    Condition
      Error:
      ! `&` is not supported when selecting columns; use `-` to exclude columns.

---

    Code
      sel(where(is.numeric))
    Condition
      Error:
      ! `where()` cannot be used in the `columns` argument.

---

    Code
      sel(20)
    Condition
      Error:
      ! Positions in the `columns` argument are out of range; there are only 8 columns.

---

    Code
      sel(mean)
    Condition
      Error:
      ! The `columns` argument must select columns by name, position, or with a selector function, not with an object of class <function>.

---

    Code
      sel(c(TRUE, FALSE))
    Condition
      Error:
      ! A logical selection in the `columns` argument must have length 8, not 1.

---

    Code
      eval_select(quote(all_of(c("age", "nope"))), nms)
    Condition
      Error:
      ! Column "nope" selected in the `columns` argument does not exist. Select among "trt", "age", "marker", "stage", "grade", "response", "death", "ttdeath".

---

    Code
      eval_select(quote(stop("boom")), nms, arg = "include")
    Condition
      Error:
      ! Error processing the `include` argument. boom

