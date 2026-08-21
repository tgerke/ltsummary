# Argument validators. Each one names the offending argument and says what was
# expected, then stops without a call (the user-facing function is the context
# that matters, not the helper that noticed).

arg_name <- function(arg, default) {
  if (is.null(arg)) default else arg
}

check_data_frame <- function(x, arg = NULL) {
  arg <- arg_name(arg, deparse1(substitute(x)))
  if (!is.data.frame(x)) {
    abort("The `", arg, "` argument must be a data frame, not ", class_label(x), ".")
  }
  invisible(x)
}

check_class <- function(x, class, arg = NULL, allow_null = FALSE) {
  arg <- arg_name(arg, deparse1(substitute(x)))
  if (allow_null && is.null(x)) {
    return(invisible(x))
  }
  if (!inherits(x, class)) {
    abort(
      "The `", arg, "` argument must be of class ",
      paste0("<", class, ">", collapse = " or "), ", not ", class_label(x), "."
    )
  }
  invisible(x)
}

check_string <- function(x, arg = NULL, allow_empty = TRUE, allow_null = FALSE) {
  arg <- arg_name(arg, deparse1(substitute(x)))
  if (allow_null && is.null(x)) {
    return(invisible(x))
  }
  if (!is.character(x) || length(x) != 1L || is.na(x)) {
    abort("The `", arg, "` argument must be a string.")
  }
  if (!allow_empty && !nzchar(x)) {
    abort("The `", arg, "` argument must be a non-empty string.")
  }
  invisible(x)
}

check_character <- function(x, arg = NULL, allow_null = FALSE) {
  arg <- arg_name(arg, deparse1(substitute(x)))
  if (allow_null && is.null(x)) {
    return(invisible(x))
  }
  if (!is.character(x) || anyNA(x)) {
    abort("The `", arg, "` argument must be a character vector without missing values.")
  }
  invisible(x)
}

check_scalar_logical <- function(x, arg = NULL) {
  arg <- arg_name(arg, deparse1(substitute(x)))
  if (!is.logical(x) || length(x) != 1L || is.na(x)) {
    abort("The `", arg, "` argument must be `TRUE` or `FALSE`.")
  }
  invisible(x)
}

check_scalar_integerish <- function(x, arg = NULL, min = -Inf, allow_null = FALSE) {
  arg <- arg_name(arg, deparse1(substitute(x)))
  if (allow_null && is.null(x)) {
    return(invisible(x))
  }
  if (!is.numeric(x) || length(x) != 1L || is.na(x) || x != trunc(x) || x < min) {
    what <- if (is.finite(min)) paste0("a whole number of at least ", min) else "a whole number"
    abort("The `", arg, "` argument must be ", what, ".")
  }
  invisible(x)
}

# match.arg() with a message that names the argument. As with match.arg(),
# the full vector of choices (the usual default) selects the first choice.
arg_match <- function(x, choices, arg = NULL) {
  arg <- arg_name(arg, deparse1(substitute(x)))
  if (identical(x, choices)) {
    return(choices[1])
  }
  if (!is.character(x) || length(x) != 1L || is.na(x) || !x %in% choices) {
    abort(
      "The `", arg, "` argument must be one of ",
      paste0("\"", choices, "\"", collapse = ", "), "."
    )
  }
  x
}

check_function <- function(x, arg = NULL, allow_null = FALSE) {
  arg <- arg_name(arg, deparse1(substitute(x)))
  if (allow_null && is.null(x)) {
    return(invisible(x))
  }
  if (!is.function(x)) {
    abort("The `", arg, "` argument must be a function.")
  }
  invisible(x)
}

check_not_missing <- function(x, arg = NULL) {
  arg <- arg_name(arg, deparse1(substitute(x)))
  if (missing(x)) {
    abort("The `", arg, "` argument cannot be missing.")
  }
  invisible(NULL)
}

check_ltsummary <- function(x, arg = NULL) {
  arg <- arg_name(arg, deparse1(substitute(x)))
  if (!inherits(x, "ltsummary")) {
    abort(
      "The `", arg, "` argument must be an object created by a table function ",
      "such as `tbl_summary()`, not ", class_label(x), "."
    )
  }
  invisible(x)
}

class_label <- function(x) {
  if (is.null(x)) {
    return("`NULL`")
  }
  paste0("<", class(x)[1], ">")
}
