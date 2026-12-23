#' Style numbers
#'
#' Rounds and formats numeric vectors for display. Rounding is half away from
#' zero (`0.5` becomes `1`), the big mark is inserted for absolute values of
#' 1,000 or more, and missing values are returned as `na`. The defaults for
#' `big.mark` and `decimal.mark` can be set globally with
#' `options(ltsummary.big.mark = , ltsummary.decimal.mark = )`; when the
#' decimal mark is a comma the default big mark is a thin space.
#'
#' @param x (`numeric`)\cr Numeric vector.
#' @param digits (`integer`)\cr Number of decimal places. Recycled to the
#'   length of `x`.
#' @param big.mark (`string`)\cr Character used between every three digits to
#'   the left of the decimal mark.
#' @param decimal.mark (`string`)\cr Character used as the decimal mark.
#' @param scale (`scalar numeric`)\cr Values are multiplied by `scale` before
#'   rounding, e.g. `scale = 100` to show a proportion as a percentage.
#' @param prefix,suffix (`string`)\cr Text added before and after each
#'   formatted value.
#' @param na (`string`)\cr Replacement for missing values.
#' @param ... Not used. Accepted so that formatting functions can be called
#'   interchangeably.
#'
#' @return A character vector the same length as `x`. Names and dimensions of
#'   `x` are preserved.
#' @family style helpers
#' @export
#' @examples
#' c(0.111, 12.3, 1234.5678, -0.5, NA) |> style_number(digits = 1)
#' c(0.111, 12.3) |> style_number(digits = c(1, 0))
#'
#' # half away from zero, unlike round()
#' style_number(c(0.5, 1.5, 2.5))
#' round(c(0.5, 1.5, 2.5))
#'
#' style_number(0.123, digits = 1, scale = 100, suffix = "%")
#' style_number(1234.5, decimal.mark = ",")
style_number <- function(x,
                         digits = 0,
                         big.mark = ifelse(decimal.mark == ",", " ", ","),
                         decimal.mark = getOption("OutDec"),
                         scale = 1,
                         prefix = "",
                         suffix = "",
                         na = NA_character_,
                         ...) {
  if (missing(decimal.mark)) {
    decimal.mark <- default_decimal_mark()
  }
  if (missing(big.mark)) {
    big.mark <- default_big_mark(decimal.mark)
  }
  check_string(prefix)
  check_string(suffix)

  digits <- rep_len(digits, length(x))
  na_mask <- is.na(x)
  ret <- character(length(x))
  for (d in unique(digits)) {
    idx <- digits == d
    ret[idx] <- fast_format(
      round5(x[idx] * scale, digits = d),
      digits = d, big.mark = big.mark, decimal.mark = decimal.mark
    )
  }
  if (nzchar(prefix) || nzchar(suffix)) {
    ret <- paste0(prefix, ret, suffix)
  }
  ret[na_mask] <- na
  attributes(ret) <- attributes(unclass(x))
  ret
}

# A theme outranks the options (decisions/0015); formatters read the marks
# when they are created, so tables built under a theme keep its marks.
default_decimal_mark <- function() {
  theme_element(
    "style_number-arg:decimal.mark",
    getOption("ltsummary.decimal.mark", getOption("OutDec"))
  )
}

default_big_mark <- function(decimal.mark) {
  theme_element(
    "style_number-arg:big.mark",
    getOption("ltsummary.big.mark", if (identical(decimal.mark, ",")) "\u2009" else ",")
  )
}

# sprintf() instead of format(): exact digits, no shared width, and no
# 7-significant-digit ceiling on large values.
fast_format <- function(x, digits, big.mark = ",", decimal.mark = ".") {
  x[!is.na(x) & x == 0] <- 0 # sprintf() would otherwise print "-0"
  ret <- sprintf(paste0("%.", digits, "f"), x)
  needs_mark <- !is.na(x) & is.finite(x) & abs(x) >= 1000
  if (nzchar(big.mark) && any(needs_mark)) {
    pattern <- "(\\d)(?=(\\d{3})+(?!\\d))"
    replacement <- paste0("\\1", big.mark)
    if (digits > 0) {
      parts <- strsplit(ret[needs_mark], ".", fixed = TRUE)
      int_parts <- vapply(parts, `[`, character(1), 1L)
      frac_parts <- vapply(parts, `[`, character(1), 2L)
      int_parts <- gsub(pattern, replacement, int_parts, perl = TRUE)
      ret[needs_mark] <- paste0(int_parts, decimal.mark, frac_parts)
    } else {
      ret[needs_mark] <- gsub(pattern, replacement, ret[needs_mark], perl = TRUE)
    }
  } else {
    needs_mark[] <- FALSE
  }
  if (decimal.mark != "." && digits > 0) {
    ret[!needs_mark] <- sub(".", decimal.mark, ret[!needs_mark], fixed = TRUE)
  }
  ret
}

#' Style percentages
#'
#' Formats proportions as percentages without a percent sign. Values of 10%
#' and above get `digits` decimal places, values below 10% get one more, and
#' values too small to show are displayed as e.g. `"<0.1"`.
#'
#' @inheritParams style_number
#' @param x (`numeric`)\cr Proportions between 0 and 1.
#' @return A character vector the same length as `x`.
#' @family style helpers
#' @export
#' @examples
#' percent_vals <- c(-1, 0, 0.0001, 0.005, 0.01, 0.10, 0.45356, 0.99, 1.45)
#' style_percent(percent_vals)
#' style_percent(percent_vals, suffix = "%", digits = 1)
style_percent <- function(x,
                          digits = 0,
                          big.mark = ifelse(decimal.mark == ",", " ", ","),
                          decimal.mark = getOption("OutDec"),
                          prefix = "",
                          suffix = "",
                          na = NA_character_,
                          ...) {
  if (missing(decimal.mark)) {
    decimal.mark <- default_decimal_mark()
  }
  if (missing(big.mark)) {
    big.mark <- default_big_mark(decimal.mark)
  }
  fmt <- function(v, d) {
    style_number(
      v, digits = d, big.mark = big.mark, decimal.mark = decimal.mark,
      prefix = prefix, suffix = suffix, na = na
    )
  }
  y <- x * 100
  ret <- rep(na, length(x))
  ok <- !is.na(x)
  i_large <- ok & y >= 10
  i_small <- ok & !i_large & y >= 10^(-(digits + 1))
  i_tiny <- ok & !i_large & !i_small & x > 0
  i_zero <- ok & x == 0
  ret[i_large] <- fmt(y[i_large], digits)
  ret[i_small] <- fmt(y[i_small], digits + 1)
  ret[i_tiny] <- paste0("<", fmt(10^(-(digits + 1)), digits + 1))
  ret[i_zero] <- paste0(prefix, "0", suffix)
  attributes(ret) <- attributes(unclass(x))
  ret
}

#' Style p-values
#'
#' Formats p-values the way most journals expect: values above `0.9` (for
#' `digits = 1`) are shown as `">0.9"`, values below `0.001` as `"<0.001"`,
#' and the number of decimals in between shrinks as the p-value grows.
#'
#' @section Details:
#' With `digits = 1`, values above 0.9 are shown as `">0.9"`; a value gets 1
#' decimal place when it rounds to at least 0.2 at 1 decimal place, 2 when it
#' rounds to at least 0.1 at 2 decimal places, and 3 down to 0.001; anything
#' smaller is `"<0.001"`. With `digits = 2` the ceiling moves to `">0.99"` and
#' the 1-place branch drops out; with `digits = 3` the ceiling is `">0.999"`
#' and every value from 0.001 to the ceiling gets 3 decimal places. Rounding
#' is half away from zero throughout.
#'
#' @inheritParams style_number
#' @param x (`numeric`)\cr P-values between 0 and 1. Values outside that range
#'   are returned as `NA`.
#' @param digits (`integer`)\cr Number of decimal places for large p-values:
#'   `1`, `2` or `3`.
#' @param prepend_p (`scalar logical`)\cr Whether to prefix the value with
#'   `"p="` (or `"p"` when the value starts with `<` or `>`).
#' @return A character vector the same length as `x`.
#' @family style helpers
#' @export
#' @examples
#' pvals <- c(
#'   1.5, 1, 0.999, 0.5, 0.25, 0.2, 0.197, 0.12, 0.10, 0.0999, 0.06,
#'   0.03, 0.002, 0.001, 0.00099, 0.0002, 0.00002, -1
#' )
#' style_pvalue(pvals)
#' style_pvalue(pvals, digits = 2, prepend_p = TRUE)
#' style_pvalue(pvals, digits = 3)
style_pvalue <- function(x,
                         digits = 1,
                         prepend_p = FALSE,
                         big.mark = ifelse(decimal.mark == ",", " ", ","),
                         decimal.mark = getOption("OutDec"),
                         na = NA_character_,
                         ...) {
  if (missing(decimal.mark)) {
    decimal.mark <- default_decimal_mark()
  }
  if (missing(big.mark)) {
    big.mark <- default_big_mark(decimal.mark)
  }
  if (!digits %in% 1:3) {
    abort("The `digits` argument must be 1, 2, or 3.")
  }
  fmt <- function(v, d) {
    style_number(v, digits = d, big.mark = big.mark, decimal.mark = decimal.mark, na = na)
  }

  ret <- rep(na, length(x))
  # allowing some leeway for numeric storage errors
  out_of_range <- !is.na(x) & (x > 1 + 1e-15 | x < 0 - 1e-15)
  ok <- !is.na(x) & !out_of_range
  ceiling_value <- c(0.9, 0.99, 0.999)[digits]
  i_ceiling <- ok & x > ceiling_value
  i_one <- ok & !i_ceiling & digits == 1 & round5(x, 1) >= 0.2
  i_two <- ok & !i_ceiling & !i_one & digits <= 2 & round5(x, 2) >= 0.1
  i_three <- ok & !i_ceiling & !i_one & !i_two & x >= 0.001
  i_floor <- ok & !i_ceiling & !i_one & !i_two & !i_three
  ret[i_ceiling] <- paste0(">", fmt(ceiling_value, digits))
  ret[i_one] <- fmt(x[i_one], 1)
  ret[i_two] <- fmt(x[i_two], 2)
  ret[i_three] <- fmt(x[i_three], 3)
  ret[i_floor] <- paste0("<", fmt(0.001, 3))
  ret[out_of_range] <- NA_character_

  if (isTRUE(prepend_p)) {
    keep <- is.na(ret) | (!is.na(na) & ret == na)
    symbolic <- !keep & grepl("<|>", ret)
    ret[symbolic] <- paste0("p", ret[symbolic])
    ret[!keep & !symbolic] <- paste0("p=", ret[!keep & !symbolic])
  }
  attributes(ret) <- attributes(unclass(x))
  ret
}

#' Style significant figure-like rounding
#'
#' Converts a numeric vector into strings rounded to a significant-figure-like
#' number of digits. Scientific notation is avoided, and additional
#' significant figures may be displayed for large numbers: with 2 significant
#' figures requested, 123 is displayed as `"123"` rather than `"120"` or
#' `"1.2e2"`.
#'
#' @section Details:
#' - Scientific notation output is avoided.
#' - If 2 significant figures are requested, the number is rounded to no more
#'   than 2 decimal places: a number is rounded to 2 decimal places when
#'   `abs(x) < 1`, to 1 decimal place when `abs(x) >= 1 & abs(x) < 10`, and
#'   to the nearest integer when `abs(x) >= 10`.
#' - Additional significant figures may be displayed for large numbers.
#'
#' @inheritParams style_number
#' @param digits (`integer`)\cr Number of significant figures.
#' @return A character vector the same length as `x`.
#' @family style helpers
#' @export
#' @examples
#' c(0.123, 0.9, 1.1234, 12.345, -0.123, -0.9, -1.1234, -132.345, NA, -0.001) |>
#'   style_sigfig()
#' c(0.9949, 0.995, 1.005, 12.345) |>
#'   style_sigfig(digits = 3)
style_sigfig <- function(x,
                         digits = 2,
                         scale = 1,
                         big.mark = ifelse(decimal.mark == ",", " ", ","),
                         decimal.mark = getOption("OutDec"),
                         prefix = "",
                         suffix = "",
                         na = NA_character_,
                         ...) {
  if (missing(decimal.mark)) {
    decimal.mark <- default_decimal_mark()
  }
  if (missing(big.mark)) {
    big.mark <- default_big_mark(decimal.mark)
  }
  check_scalar_integerish(digits, min = 1)

  ax <- abs(x * scale)
  d <- integer(length(x))
  assigned <- logical(length(x))
  for (k in seq.int(digits, 1L)) {
    cond <- !assigned & !is.na(ax) &
      round5(ax, k + 1L) < 10^(digits - k) - 0.5 * 10^(-k)
    d[cond] <- k
    assigned <- assigned | cond
  }
  style_number(
    x, digits = d, scale = scale, big.mark = big.mark, decimal.mark = decimal.mark,
    prefix = prefix, suffix = suffix, na = na
  )
}

#' Style ratios
#'
#' When reporting ratios, such as a relative risk or an odds ratio, the
#' rounding should be similar on each side of the number 1: an odds ratio of
#' 0.95 with a confidence interval of 0.70 to 1.24 is best shown with two
#' decimal places throughout. `style_ratio()` uses `digits` significant
#' figures for numbers below 1 and `digits + 1` for numbers of 1 and larger,
#' so that `0.123` becomes `"0.12"`, `1.005` becomes `"1.01"` and `12.3`
#' becomes `"12.3"`.
#'
#' @inheritParams style_number
#' @param digits (`integer`)\cr Number of significant figures for values below
#'   one.
#' @return A character vector the same length as `x`.
#' @family style helpers
#' @export
#' @examples
#' c(0.123, 0.9, 1.1234, 12.345, 101.234,
#'   -0.123, -0.9, -1.1234, -12.345, -101.234) |>
#'   style_ratio()
style_ratio <- function(x,
                        digits = 2,
                        big.mark = ifelse(decimal.mark == ",", " ", ","),
                        decimal.mark = getOption("OutDec"),
                        prefix = "",
                        suffix = "",
                        na = NA_character_,
                        ...) {
  if (missing(decimal.mark)) {
    decimal.mark <- default_decimal_mark()
  }
  if (missing(big.mark)) {
    big.mark <- default_big_mark(decimal.mark)
  }
  fmt <- function(v, d) {
    style_sigfig(
      v, digits = d, big.mark = big.mark, decimal.mark = decimal.mark,
      prefix = prefix, suffix = suffix, na = na
    )
  }
  ret <- rep(na, length(x))
  ok <- !is.na(x)
  i_small <- ok & round5(abs(x), digits) < 1
  i_pos <- ok & !i_small & x > 0
  i_neg <- ok & !i_small & x < 0
  ret[i_small] <- fmt(x[i_small], digits)
  ret[i_pos] <- fmt(pmax(1, x[i_pos]), digits + 1)
  ret[i_neg] <- fmt(pmin(-1, x[i_neg]), digits + 1)
  attributes(ret) <- attributes(unclass(x))
  ret
}

#' Style functions
#'
#' Similar to the `style_*()` family of functions, but these return a
#' `style_*()` **function** rather than performing the styling. Use them
#' wherever an argument expects a formatting function: `tbl_summary(digits =)`,
#' `add_p(pvalue_fun =)`, `modify_fmt_fun()` and `inline_text(pvalue_fun =)`.
#'
#' @inheritParams style_number
#' @inheritParams style_pvalue
#' @param digits (`integer`)\cr Passed to the `style_*()` function of the same
#'   name: decimal places in `label_style_number()`, `label_style_percent()`
#'   and `label_style_pvalue()`, significant figures in
#'   `label_style_sigfig()` and `label_style_ratio()`.
#' @return A function that takes a numeric vector and returns a character
#'   vector.
#' @family style helpers
#' @name label_style
#' @examples
#' my_style <- label_style_number(digits = 1)
#' my_style(3.14)
#'
#' # Example 1 ----------------------------------
#' # formatting functions as `digits` and `pvalue_fun`
#' trial |>
#'   tbl_summary(
#'     by = trt,
#'     include = c(age, marker),
#'     statistic = all_continuous() ~ "{mean} ({sd})",
#'     digits = list(
#'       age = label_style_number(digits = 1),
#'       marker = label_style_sigfig(digits = 3)
#'     ),
#'     missing = "no"
#'   ) |>
#'   add_p(
#'     test = everything() ~ "t.test",
#'     pvalue_fun = label_style_pvalue(digits = 3)
#'   )
NULL

#' @rdname label_style
#' @export
label_style_number <- function(digits = 0,
                               big.mark = ifelse(decimal.mark == ",", " ", ","),
                               decimal.mark = getOption("OutDec"),
                               scale = 1,
                               prefix = "",
                               suffix = "",
                               na = NA_character_,
                               ...) {
  if (missing(decimal.mark)) {
    decimal.mark <- default_decimal_mark()
  }
  if (missing(big.mark)) {
    big.mark <- default_big_mark(decimal.mark)
  }
  function(x) {
    style_number(
      x, digits = digits, big.mark = big.mark, decimal.mark = decimal.mark,
      scale = scale, prefix = prefix, suffix = suffix, na = na, ...
    )
  }
}

#' @rdname label_style
#' @export
label_style_percent <- function(prefix = "",
                                suffix = "",
                                digits = 0,
                                big.mark = ifelse(decimal.mark == ",", " ", ","),
                                decimal.mark = getOption("OutDec"),
                                na = NA_character_,
                                ...) {
  if (missing(decimal.mark)) {
    decimal.mark <- default_decimal_mark()
  }
  if (missing(big.mark)) {
    big.mark <- default_big_mark(decimal.mark)
  }
  function(x) {
    style_percent(
      x, prefix = prefix, suffix = suffix, digits = digits, big.mark = big.mark,
      decimal.mark = decimal.mark, na = na, ...
    )
  }
}

#' @rdname label_style
#' @export
label_style_pvalue <- function(digits = 1,
                               prepend_p = FALSE,
                               big.mark = ifelse(decimal.mark == ",", " ", ","),
                               decimal.mark = getOption("OutDec"),
                               na = NA_character_,
                               ...) {
  if (missing(decimal.mark)) {
    decimal.mark <- default_decimal_mark()
  }
  if (missing(big.mark)) {
    big.mark <- default_big_mark(decimal.mark)
  }
  function(x) {
    style_pvalue(
      x, digits = digits, prepend_p = prepend_p, big.mark = big.mark,
      decimal.mark = decimal.mark, na = na, ...
    )
  }
}

#' @rdname label_style
#' @export
label_style_sigfig <- function(digits = 2,
                               scale = 1,
                               big.mark = ifelse(decimal.mark == ",", " ", ","),
                               decimal.mark = getOption("OutDec"),
                               prefix = "",
                               suffix = "",
                               na = NA_character_,
                               ...) {
  if (missing(decimal.mark)) {
    decimal.mark <- default_decimal_mark()
  }
  if (missing(big.mark)) {
    big.mark <- default_big_mark(decimal.mark)
  }
  function(x) {
    style_sigfig(
      x, digits = digits, scale = scale, big.mark = big.mark,
      decimal.mark = decimal.mark, prefix = prefix, suffix = suffix, na = na, ...
    )
  }
}

#' @rdname label_style
#' @export
label_style_ratio <- function(digits = 2,
                              big.mark = ifelse(decimal.mark == ",", " ", ","),
                              decimal.mark = getOption("OutDec"),
                              prefix = "",
                              suffix = "",
                              na = NA_character_,
                              ...) {
  if (missing(decimal.mark)) {
    decimal.mark <- default_decimal_mark()
  }
  if (missing(big.mark)) {
    big.mark <- default_big_mark(decimal.mark)
  }
  function(x) {
    style_ratio(
      x, digits = digits, big.mark = big.mark, decimal.mark = decimal.mark,
      prefix = prefix, suffix = suffix, na = na, ...
    )
  }
}
