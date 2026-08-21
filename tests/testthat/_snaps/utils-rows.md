# resolve_rows() rejects invalid selections

    Code
      resolve_rows(~label, body)
    Condition
      Error:
      ! The `rows` argument must evaluate to a logical vector, not <character>.

---

    Code
      resolve_rows(c(TRUE, FALSE), body)
    Condition
      Error:
      ! The `rows` argument must evaluate to a logical vector of length 4 (the number of rows in `x$table_body`), not 2.

---

    Code
      resolve_rows(10L, body)
    Condition
      Error:
      ! Row positions in the `rows` argument must be between 1 and 4.

---

    Code
      resolve_rows(y ~ x, body)
    Condition
      Error:
      ! The `rows` argument must be a one-sided formula, e.g. `~ row_type == "label"`.

