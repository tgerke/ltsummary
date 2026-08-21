# base R only gained `%||%` in 4.4; the package supports 4.1
`%||%` <- function(x, y) if (is.null(x)) y else x

# Round half away from zero. The epsilon term protects values such as 0.15,
# whose binary representation sits just below the halfway point. Identical to
# cards::round5(), which gtsummary uses everywhere.
round5 <- function(x, digits = 0) {
  trunc(abs(x) * 10^digits + 0.5 + sqrt(.Machine$double.eps)) / 10^digits *
    sign(as.numeric(x))
}

# Hook for future language themes: every user-facing default string passes
# through here so a translation table can be added without touching callers.
translate_string <- function(x) x

abort <- function(..., call. = FALSE) {
  stop(paste0(...), call. = call.)
}

inform <- function(...) {
  message(paste0(...))
}
