# resolve_formula_list() rejects malformed input

    Code
      resolve_formula_list("Age", nms, arg = "label")
    Condition
      Error:
      ! The `label` argument must be a formula, a list of formulas, or a named list, not <character>.

---

    Code
      resolve_formula_list(list("Age"), nms, arg = "label")
    Condition
      Error:
      ! Elements of the `label` argument must be formulas or named, e.g. `list(age ~ "Age")` or `list(age = "Age")`.

---

    Code
      resolve_formula_list(list(~"Age"), nms, arg = "label")
    Condition
      Error:
      ! Formulas in the `label` argument must be two-sided, with the variables on the left and the value on the right, e.g. `age ~ "Age"`.

---

    Code
      resolve_formula_list(list(nope ~ "Age"), nms, arg = "label")
    Condition
      Error:
      ! Column "nope" selected in the `label` argument does not exist. Select among "age", "marker", "grade".

# check_formula_list_values() and fill_formula_defaults() work

    Code
      check_formula_list_values(x, "label", is.character, "a string")
    Condition
      Error:
      ! The value passed in the `label` argument for variable "grade" must be a string.

