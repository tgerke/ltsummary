#' Select helper functions
#'
#' @description
#' Selectors that supplement the tidyselect-style selection language for
#' choosing variables of a summary table (and columns of its body).
#' - `all_continuous()` selects continuous variables
#' - `all_continuous2()` selects only type `"continuous2"`
#' - `all_categorical()` selects categorical (including `"dichotomous"`)
#'   variables
#' - `all_dichotomous()` selects only type `"dichotomous"`
#' - `all_tests()` selects variables by the name of the test performed in
#'   [add_p()]
#' - `all_stat_cols()` selects the columns of a `tbl_summary` table that hold
#'   summary statistics (`"stat_0"`, `"stat_1"`, `"stat_2"`, ...)
#' - `all_interaction()` selects the interaction terms of a regression table
#' - `all_intercepts()` selects the intercept of a regression table
#' - `all_contrasts()` selects the categorical variables of a regression
#'   table by the type of contrast they were coded with
#'
#' They are resolved against the table's variables, so they only work inside
#' ltsummary functions. Alongside them, the common tidyselect forms are
#' accepted: bare names, strings, `c()`, `-` for exclusion, ranges such as
#' `age:grade`, and the helpers `everything()`, `all_of()`, `any_of()`,
#' `starts_with()`, `ends_with()`, `contains()`, `matches()`, `where()` and
#' `last_col()`. See [syntax] for details.
#'
#' @param continuous2 (`scalar logical`)\cr Whether `all_continuous()` also
#'   selects `"continuous2"` variables. Default is `TRUE`.
#' @param dichotomous (`scalar logical`)\cr Whether `all_categorical()` also
#'   selects dichotomous variables. Default is `TRUE`.
#' @param stat_0 (`scalar logical`)\cr Whether `all_stat_cols()` selects the
#'   overall column `"stat_0"`. Default is `TRUE`.
#' @param tests (`character`)\cr Names of tests, e.g. `"t.test"`; selects the
#'   variables compared with one of those tests in [add_p()].
#' @param contrasts_type (`character`)\cr One or more of `"treatment"`,
#'   `"sum"`, `"poly"`, `"helmert"`, `"sdif"` and `"other"`. Default selects
#'   every type.
#'
#' @return A selector object, resolved to column names by the function it is
#'   passed to.
#' @family selectors
#' @seealso [Formula-list and selector syntax][syntax], used throughout the
#'   package.
#' @name select_helpers
#' @examples
#' # Example 1 ----------------------------------
#' # statistics by summary type
#' trial |>
#'   tbl_summary(
#'     include = c(age, marker, grade, response),
#'     statistic = list(
#'       all_continuous() ~ "{mean} ({sd})",
#'       all_categorical(dichotomous = FALSE) ~ "{n} / {N}",
#'       all_dichotomous() ~ "{p}%"
#'     )
#'   )
#'
#' # Example 2 ----------------------------------
#' # `all_stat_cols()` selects the statistic columns of a table
#' trial |>
#'   tbl_summary(by = trt, include = c(age, grade)) |>
#'   add_overall() |>
#'   modify_header(all_stat_cols(stat_0 = FALSE) ~ "**{level}**") |>
#'   modify_spanning_header(all_stat_cols(stat_0 = FALSE) ~ "**Treatment**")
#'
#' # Example 3 ----------------------------------
#' # `all_tests()` passes arguments to every variable compared with a test
#' trial |>
#'   tbl_summary(by = trt, include = c(age, marker, grade)) |>
#'   add_p(
#'     test = all_continuous() ~ "t.test",
#'     test.args = all_tests("t.test") ~ list(var.equal = TRUE)
#'   )
NULL

#' @rdname select_helpers
#' @export
all_continuous <- function(continuous2 = TRUE) {
  check_scalar_logical(continuous2)
  types <- if (continuous2) c("continuous", "continuous2") else "continuous"
  new_selector("all_continuous", function(meta, names) type_names(meta, types, "all_continuous"))
}

#' @rdname select_helpers
#' @export
all_continuous2 <- function() {
  new_selector("all_continuous2", function(meta, names) type_names(meta, "continuous2", "all_continuous2"))
}

#' @rdname select_helpers
#' @export
all_categorical <- function(dichotomous = TRUE) {
  check_scalar_logical(dichotomous)
  types <- if (dichotomous) c("categorical", "dichotomous") else "categorical"
  new_selector("all_categorical", function(meta, names) type_names(meta, types, "all_categorical"))
}

#' @rdname select_helpers
#' @export
all_dichotomous <- function() {
  new_selector("all_dichotomous", function(meta, names) type_names(meta, "dichotomous", "all_dichotomous"))
}

#' @rdname select_helpers
#' @export
all_stat_cols <- function(stat_0 = TRUE) {
  check_scalar_logical(stat_0)
  pattern <- if (stat_0) "^stat_\\d+(_.*)?$" else "^stat_\\d*[1-9]\\d*(_.*)?$"
  new_selector("all_stat_cols", function(meta, names) grep(pattern, names, value = TRUE))
}

#' @rdname select_helpers
#' @export
all_tests <- function(tests) {
  check_character(tests)
  new_selector("all_tests", function(meta, names) {
    if (is.null(meta) || is.null(meta$test_name)) {
      abort("`all_tests()` can only be used after `add_p()` or `add_difference()`.")
    }
    meta$name[meta$test_name %in% tests]
  })
}

#' @rdname select_helpers
#' @export
all_interaction <- function() {
  new_selector("all_interaction", function(meta, names) type_names(meta, "interaction", "all_interaction"))
}

#' @rdname select_helpers
#' @export
all_intercepts <- function() {
  new_selector("all_intercepts", function(meta, names) type_names(meta, "intercept", "all_intercepts"))
}

#' @rdname select_helpers
#' @export
all_contrasts <- function(contrasts_type = c("treatment", "sum", "poly", "helmert", "sdif", "other")) {
  choices <- c("treatment", "sum", "poly", "helmert", "sdif", "other")
  check_character(contrasts_type)
  if (!all(contrasts_type %in% choices)) {
    abort(
      "The `contrasts_type` argument must be one of ",
      paste0("\"", choices, "\"", collapse = ", "), "."
    )
  }
  new_selector("all_contrasts", function(meta, names) {
    if (is.null(meta) || is.null(meta$contrasts_type)) {
      abort("`all_contrasts()` can only be used to select variables of a regression table.")
    }
    meta$name[meta$contrasts_type %in% contrasts_type]
  })
}

new_selector <- function(name, fn) {
  structure(list(name = name, fn = fn), class = "ltsummary_selector")
}

type_names <- function(meta, types, selector) {
  if (is.null(meta) || is.null(meta$var_type)) {
    abort("`", selector, "()` can only be used to select the variables of a table.")
  }
  meta$name[meta$var_type %in% types]
}

#' @export
print.ltsummary_selector <- function(x, ...) {
  cat("<ltsummary selector> ", x$name, "()\n", sep = "")
  invisible(x)
}

# Base-R stand-in for tidyselect::eval_select(). `expr` is an unevaluated
# expression (from substitute()) or an already-evaluated value. Column names
# are bound to their positions in a child environment of a helper environment,
# so `c(age, grade)`, `-trt`, `age:grade`, strings, external character vectors
# and the helpers below all work, and function lookup still finds `c()` even
# when a column is named `c`. Returns the selected names in selection order.
eval_select <- function(expr, names, env = parent.frame(), meta = NULL, data = NULL,
                        arg = "columns") {
  resolve_pos <- function(x) {
    if (is.null(x)) {
      return(integer())
    }
    if (inherits(x, "ltsummary_selector")) {
      return(which(names %in% x$fn(meta, names)))
    }
    if (is.numeric(x)) {
      if (anyNA(x)) abort("Positions in the `", arg, "` argument cannot be missing.")
      return(as.integer(x))
    }
    if (is.character(x)) {
      pos <- match(x, names)
      if (anyNA(pos)) abort_missing_columns(x[is.na(pos)], names, arg)
      return(pos)
    }
    if (is.logical(x)) {
      if (length(x) != length(names)) {
        abort(
          "A logical selection in the `", arg, "` argument must have length ",
          length(names), ", not ", length(x), "."
        )
      }
      return(which(x))
    }
    if (is.list(x)) {
      return(unlist(lapply(x, resolve_pos), use.names = FALSE))
    }
    abort(
      "The `", arg, "` argument must select columns by name, position, or with a ",
      "selector function, not with an object of class ", class_label(x), "."
    )
  }
  # Helper arguments (`any_of(c("a", "b"))`, `starts_with("x")`) are ordinary
  # R, so they are evaluated in the caller's environment rather than in the
  # selection environment where `c()` means "combine selections".
  in_user_env <- function(impl) {
    function(...) do.call(impl, eval(substitute(list(...)), envir = env))
  }
  shadow <- function(f) in_user_env(function(...) resolve_pos(f(...)))
  text_helper <- function(fn) {
    in_user_env(function(match, ignore.case = TRUE, ...) {
      check_character(match, arg = "match")
      haystack <- if (ignore.case) tolower(names) else names
      needles <- if (ignore.case) tolower(match) else match
      unique(unlist(lapply(needles, function(m) which(fn(haystack, m, ...))), use.names = FALSE))
    })
  }
  unsupported <- function(op) {
    function(...) abort("`", op, "` is not supported when selecting columns; use `-` to exclude columns.")
  }

  helpers <- new.env(parent = env)
  # tidyselect semantics: elements are applied left to right, a leading
  # negative element starts from everything, so `c(age:grade, -marker)` works
  helpers$c <- function(...) {
    dots <- list(...)
    if (length(dots) && all(vapply(dots, is.logical, logical(1)))) {
      return(resolve_pos(unlist(dots)))
    }
    parts <- lapply(dots, resolve_pos)
    sel <- integer()
    for (i in seq_along(parts)) {
      p <- parts[[i]][parts[[i]] != 0L]
      if (length(p) && all(p < 0L)) {
        if (i == 1L) sel <- seq_along(names)
        sel <- setdiff(sel, -p)
      } else if (any(p < 0L)) {
        abort("The `", arg, "` argument cannot mix positive and negative selections.")
      } else {
        sel <- c(sel, setdiff(p, sel))
      }
    }
    sel
  }
  helpers$`-` <- function(e1, e2) if (missing(e2)) -resolve_pos(e1) else base::`-`(e1, e2)
  helpers$`!` <- unsupported("!")
  helpers$`&` <- unsupported("&")
  helpers$`|` <- unsupported("|")
  helpers$everything <- function() seq_along(names)
  helpers$last_col <- in_user_env(function(offset = 0L) length(names) - offset)
  helpers$all_of <- in_user_env(function(x) {
    pos <- resolve_pos(x)
    if (any(pos > length(names))) abort("Positions in `all_of()` are out of range.")
    pos
  })
  helpers$any_of <- in_user_env(function(x) {
    check_character(x, arg = "any_of(x)")
    pos <- match(x, names)
    pos[!is.na(pos)]
  })
  helpers$starts_with <- text_helper(startsWith)
  helpers$ends_with <- text_helper(endsWith)
  helpers$contains <- text_helper(function(h, m) grepl(m, h, fixed = TRUE))
  helpers$matches <- text_helper(function(h, m, perl = FALSE) grepl(m, h, perl = perl))
  helpers$where <- in_user_env(function(fn) {
    if (is.null(data)) abort("`where()` cannot be used in the `", arg, "` argument.")
    check_function(fn, arg = "where(fn)")
    which(vapply(names, function(nm) isTRUE(fn(data[[nm]])), logical(1)))
  })
  helpers$all_continuous <- shadow(all_continuous)
  helpers$all_continuous2 <- shadow(all_continuous2)
  helpers$all_categorical <- shadow(all_categorical)
  helpers$all_dichotomous <- shadow(all_dichotomous)
  helpers$all_stat_cols <- shadow(all_stat_cols)
  helpers$all_tests <- shadow(all_tests)
  helpers$all_interaction <- shadow(all_interaction)
  helpers$all_intercepts <- shadow(all_intercepts)
  helpers$all_contrasts <- shadow(all_contrasts)

  positions <- new.env(parent = helpers)
  for (i in seq_along(names)) {
    assign(names[[i]], i, envir = positions)
  }

  res <- tryCatch(
    eval(expr, envir = positions),
    error = function(e) {
      if (inherits(e, "ltsummary_error")) stop(e)
      msg <- conditionMessage(e)
      m <- regmatches(msg, regexec("^object '(.+)' not found$", msg))[[1]]
      if (length(m) == 2L) abort_missing_columns(m[[2]], names, arg)
      abort("Error processing the `", arg, "` argument. ", msg)
    }
  )
  pos <- resolve_pos(res)
  pos <- pos[pos != 0L]
  if (length(pos) && all(pos < 0L)) {
    pos <- setdiff(seq_along(names), -pos)
  } else if (any(pos < 0L)) {
    abort("The `", arg, "` argument cannot mix positive and negative selections.")
  }
  if (any(pos > length(names))) {
    abort("Positions in the `", arg, "` argument are out of range; there are only ", length(names), " columns.")
  }
  names[unique(pos)]
}

abort_missing_columns <- function(missing, names, arg) {
  shown <- names
  if (length(shown) > 12L) shown <- c(shown[1:12], "...")
  abort(
    "Column", if (length(missing) > 1L) "s" else "", " ",
    paste0("\"", missing, "\"", collapse = ", "),
    " selected in the `", arg, "` argument ",
    if (length(missing) > 1L) "do" else "does", " not exist. Select among ",
    paste0("\"", shown, "\"", collapse = ", "), "."
  )
}

# Defaults such as `include = everything()` are captured unevaluated and
# resolved inside eval_select(); this stub exists so the default is a real
# function for R CMD check and gives a useful error if called directly.
everything <- function() {
  abort("`everything()` must be used inside an argument that selects columns.")
}

# Same purpose for the internal uses of `all_of()` in selection arguments.
all_of <- function(x) {
  abort("`all_of()` must be used inside an argument that selects columns.")
}

# Same purpose for the internal uses of `any_of()` in selection arguments.
any_of <- function(x) {
  abort("`any_of()` must be used inside an argument that selects columns.")
}
