#' Select variables by summary type
#'
#' Selectors for use in the formula-list arguments of table functions (for
#' example `statistic = list(all_continuous() ~ "{mean} ({sd})")`) and in
#' arguments that select columns of a table (`all_stat_cols()`). They are
#' resolved against the table's variable metadata, so they only work inside
#' ltsummary functions.
#'
#' @param continuous2 (`scalar logical`)\cr Whether `all_continuous()` also
#'   selects variables summarised on multiple lines (`"continuous2"`).
#' @param dichotomous (`scalar logical`)\cr Whether `all_categorical()` also
#'   selects dichotomous variables.
#' @param stat_0 (`scalar logical`)\cr Whether `all_stat_cols()` includes the
#'   overall column `stat_0`.
#' @param tests (`character`)\cr Names of tests, e.g. `"t.test"`, to select
#'   variables by the test used in `add_p()`.
#'
#' @return A selector object understood by the ltsummary selection functions.
#' @family selectors
#' @name selectors
#' @examples
#' tbl_summary(
#'   trial,
#'   include = c(age, grade),
#'   statistic = list(all_continuous() ~ "{mean} ({sd})", all_categorical() ~ "{n}")
#' )
NULL

#' @rdname selectors
#' @export
all_continuous <- function(continuous2 = TRUE) {
  check_scalar_logical(continuous2)
  types <- if (continuous2) c("continuous", "continuous2") else "continuous"
  new_selector("all_continuous", function(meta, names) type_names(meta, types, "all_continuous"))
}

#' @rdname selectors
#' @export
all_continuous2 <- function() {
  new_selector("all_continuous2", function(meta, names) type_names(meta, "continuous2", "all_continuous2"))
}

#' @rdname selectors
#' @export
all_categorical <- function(dichotomous = TRUE) {
  check_scalar_logical(dichotomous)
  types <- if (dichotomous) c("categorical", "dichotomous") else "categorical"
  new_selector("all_categorical", function(meta, names) type_names(meta, types, "all_categorical"))
}

#' @rdname selectors
#' @export
all_dichotomous <- function() {
  new_selector("all_dichotomous", function(meta, names) type_names(meta, "dichotomous", "all_dichotomous"))
}

#' @rdname selectors
#' @export
all_stat_cols <- function(stat_0 = TRUE) {
  check_scalar_logical(stat_0)
  pattern <- if (stat_0) "^stat_\\d+(_.*)?$" else "^stat_\\d*[1-9]\\d*(_.*)?$"
  new_selector("all_stat_cols", function(meta, names) grep(pattern, names, value = TRUE))
}

#' @rdname selectors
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

new_selector <- function(name, fn) {
  structure(list(name = name, fn = fn), class = "ltsummary_selector")
}

type_names <- function(meta, types, selector) {
  if (is.null(meta) || is.null(meta$var_type)) {
    abort("`", selector, "()` can only be used to select variables of a summary table.")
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
  helpers$c <- function(...) unlist(lapply(list(...), resolve_pos), use.names = FALSE)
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
