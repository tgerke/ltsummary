# modify_caption() sets the title and substitutes {N}

    Code
      modify_caption(tbl, c("a", "b"))
    Condition
      Error:
      ! The `caption` argument must be a string.

# source notes can be added and removed

    Code
      remove_source_note(x, 5)
    Condition
      Error:
      ! The `source_note_id` argument must be one or more of 1, 2, or `NULL` to remove all source notes.

---

    Code
      modify_source_note(tbl, NA)
    Condition
      Error:
      ! The `source_note` argument must be a string.

