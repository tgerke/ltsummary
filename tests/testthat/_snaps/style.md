# style_number() validates prefix and suffix

    Code
      style_number(1, prefix = 1)
    Condition
      Error:
      ! The `prefix` argument must be a string.

---

    Code
      style_number(1, suffix = c("a", "b"))
    Condition
      Error:
      ! The `suffix` argument must be a string.

# style_pvalue() handles missing and out-of-range values

    Code
      style_pvalue(0.5, digits = 4)
    Condition
      Error:
      ! The `digits` argument must be 1, 2, or 3.

# style_sigfig() rounds to significant figures without scientific notation

    Code
      style_sigfig(1, digits = 0)
    Condition
      Error:
      ! The `digits` argument must be a whole number of at least 1.

