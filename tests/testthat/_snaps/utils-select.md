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
      ! `all_continuous()` can only be used to select the variables of a table.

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
      ! A logical selection in the `columns` argument must have length 8, not 2.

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

---

    Code
      sel(age | grade)
    Condition
      Error:
      ! `|` is not supported when selecting columns; use `-` to exclude columns.

---

    Code
      sel(mixed)
    Condition
      Error:
      ! The `columns` argument cannot mix positive and negative selections.

---

    Code
      sel(c(mixed))
    Condition
      Error:
      ! The `columns` argument cannot mix positive and negative selections.

---

    Code
      sel(with_na)
    Condition
      Error:
      ! Positions in the `columns` argument cannot be missing.

---

    Code
      sel(all_of(20))
    Condition
      Error:
      ! Positions in `all_of()` are out of range.

---

    Code
      sel(any_of(1))
    Condition
      Error:
      ! The `any_of(x)` argument must be a character vector without missing values.

---

    Code
      everything()
    Condition
      Error:
      ! `everything()` must be used inside an argument that selects columns.

# the regression selectors pick terms by type and contrast

    Code
      all_contrasts("fancy")
    Condition
      Error:
      ! The `contrasts_type` argument must be one of "treatment", "sum", "poly", "helmert", "sdif", "other".

---

    Code
      eval_select(quote(all_contrasts()), nms, meta = data.frame(name = nms))
    Condition
      Error:
      ! `all_contrasts()` can only be used to select variables of a regression table.

---

    Code
      eval_select(quote(all_interaction()), nms)
    Condition
      Error:
      ! `all_interaction()` can only be used to select the variables of a table.

