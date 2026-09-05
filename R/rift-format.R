# Cell formatting of results tables (tbl_rift()). Every number goes through
# style_number(), so the theme's decimal and big marks and half-away-from-zero
# rounding apply; rifttable rounds with round() and prints no big mark.

# The decimal places of each element of `x`: `digits`, reduced for large
# ratios by `decrease`, a named vector of thresholds and decrements such as
# c("2.995" = -1, "9.95" = -2), applied at or above each threshold (Wilcox,
# 2004: an epidemiologic ratio carries two significant digits).
rift_digits <- function(x, digits, decrease = NULL) {
  out <- rep_len(digits, length(x))
  if (!length(decrease)) {
    return(out)
  }
  thresholds <- as.numeric(names(decrease))
  ord <- order(thresholds)
  thresholds <- thresholds[ord]
  decrease <- unname(decrease[ord])
  for (i in seq_along(x)) {
    if (is.na(x[i])) next
    hit <- which(thresholds <= x[i])
    if (length(hit)) out[i] <- out[i] + decrease[max(hit)]
  }
  pmax(out, 0)
}

check_ratio_digits_decrease <- function(x) {
  if (is.null(x)) {
    return(invisible(NULL))
  }
  if (!is.numeric(x) || !length(x) || anyNA(x) || is.null(names(x)) ||
      anyNA(suppressWarnings(as.numeric(names(x))))) {
    abort(
      "The `ratio_digits_decrease` argument must be `NULL` or a numeric vector whose names are ",
      "numbers, e.g. `c(\"2.995\" = -1, \"9.95\" = -2)`."
    )
  }
  invisible(x)
}

# A number as text; missing and non-finite values become "--".
rift_number <- function(x, digits, decrease = NULL, scale = 1) {
  if (!length(x)) {
    return(character())
  }
  out <- style_number(x, digits = rift_digits(x, digits, decrease), scale = scale)
  out[is.na(x) | !is.finite(x)] <- "--"
  out
}

rift_count <- function(x) {
  rift_number(x, 0)
}

# "estimate (low, high)", the estimate carrying `suffix` (a percent sign);
# a missing estimate is the whole cell missing.
rift_ci_cell <- function(estimate, conf.low, conf.high, digits, to, decrease = NULL, scale = 1,
                         suffix = "") {
  if (is.na(estimate) || !is.finite(estimate)) {
    return("--")
  }
  paste0(
    rift_number(estimate, digits, decrease, scale), suffix, " (",
    rift_number(conf.low, digits, decrease, scale), to,
    rift_number(conf.high, digits, decrease, scale), ")"
  )
}

# The reference cell of a comparative estimate: "1 (reference)" or
# "0 (reference)".
rift_reference_cell <- function(null_value, reference) {
  trimws(paste(null_value, reference))
}

rift_suppressed_cell <- function(nmin) {
  paste0("-- (<", nmin, ")")
}
