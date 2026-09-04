# remove_abbreviation() removes some or all abbreviations

    Code
      remove_abbreviation(x, "C = c")
    Condition
      Error:
      ! The `abbreviation` argument must be one of "A = a", "B = b".

---

    Code
      remove_abbreviation(tbl, "A = a")
    Condition
      Error:
      ! There are no abbreviations to remove.

---

    Code
      modify_abbreviation(tbl, 1)
    Condition
      Error:
      ! The `abbreviation` argument must be a character vector without missing values.

---

    Code
      modify_abbreviation(tbl, "A = a", sep2 = c(",", ";"))
    Condition
      Error:
      ! The `sep2` argument must be a string.

---

    Code
      modify_abbreviation(tbl, "A = a", prefix = "Key")
    Condition
      Error:
      ! The `prefix` argument must be a character vector of length 2.

