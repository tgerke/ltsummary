# Formula-list arguments (`label = list(age ~ "Age", all_categorical() ~ "x")`)
# resolve to a named list keyed by variable. Accepts NULL, a single formula,
# a list of formulas and/or named elements. Later entries override earlier
# ones; names that are not among `names` are ignored, as in gtsummary.
resolve_formula_list <- function(x, names, env = parent.frame(), arg = "label",
                                 meta = NULL, data = NULL) {
  if (is.null(x)) {
    return(list())
  }
  if (inherits(x, "formula")) {
    x <- list(x)
  }
  if (!is.list(x)) {
    abort(
      "The `", arg, "` argument must be a formula, a list of formulas, or a named ",
      "list, not ", class_label(x), "."
    )
  }
  out <- list()
  nms <- names(x) %||% rep("", length(x))
  for (i in seq_along(x)) {
    el <- x[[i]]
    if (inherits(el, "formula")) {
      if (length(el) != 3L) {
        abort(
          "Formulas in the `", arg, "` argument must be two-sided, with the ",
          "variables on the left and the value on the right, e.g. `age ~ \"Age\"`."
        )
      }
      selected <- eval_select(el[[2]], names, env = environment(el) %||% env,
                              meta = meta, data = data, arg = arg)
      value <- eval(el[[3]], envir = environment(el) %||% env)
      for (nm in selected) out[nm] <- list(value)
    } else if (nzchar(nms[[i]])) {
      if (nms[[i]] %in% names) out[nms[[i]]] <- list(el)
    } else {
      abort(
        "Elements of the `", arg, "` argument must be formulas or named, ",
        "e.g. `list(age ~ \"Age\")` or `list(age = \"Age\")`."
      )
    }
  }
  out
}

# Formula lists whose values must each satisfy a predicate, with a shared
# error message naming the argument and the offending variable.
check_formula_list_values <- function(x, arg, predicate, expected) {
  for (nm in names(x)) {
    if (!isTRUE(predicate(x[[nm]]))) {
      abort(
        "The value passed in the `", arg, "` argument for variable \"", nm,
        "\" must be ", expected, "."
      )
    }
  }
  invisible(x)
}

# Fill in defaults for variables the user did not mention.
fill_formula_defaults <- function(x, names, default) {
  for (nm in names) {
    if (is.null(x[[nm]])) {
      x[nm] <- list(if (is.function(default)) default(nm) else default)
    }
  }
  x[names]
}
