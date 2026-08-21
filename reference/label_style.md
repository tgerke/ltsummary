# Formatting function factories

Each `label_style_*()` function returns a function of one argument that
calls the matching `style_*()` function with the supplied settings. Use
them wherever an argument expects a formatting function, such as
`tbl_summary(digits =)` or `add_p(pvalue_fun =)`.

## Usage

``` r
label_style_number(
  digits = 0,
  big.mark = ifelse(decimal.mark == ",", " ", ","),
  decimal.mark = getOption("OutDec"),
  scale = 1,
  prefix = "",
  suffix = "",
  na = NA_character_,
  ...
)

label_style_percent(
  prefix = "",
  suffix = "",
  digits = 0,
  big.mark = ifelse(decimal.mark == ",", " ", ","),
  decimal.mark = getOption("OutDec"),
  na = NA_character_,
  ...
)

label_style_pvalue(
  digits = 1,
  prepend_p = FALSE,
  big.mark = ifelse(decimal.mark == ",", " ", ","),
  decimal.mark = getOption("OutDec"),
  na = NA_character_,
  ...
)

label_style_sigfig(
  digits = 2,
  scale = 1,
  big.mark = ifelse(decimal.mark == ",", " ", ","),
  decimal.mark = getOption("OutDec"),
  prefix = "",
  suffix = "",
  na = NA_character_,
  ...
)

label_style_ratio(
  digits = 2,
  big.mark = ifelse(decimal.mark == ",", " ", ","),
  decimal.mark = getOption("OutDec"),
  prefix = "",
  suffix = "",
  na = NA_character_,
  ...
)
```

## Arguments

- digits:

  (`integer`)  
  Number of decimal places. Recycled to the length of `x`.

- big.mark:

  (`string`)  
  Character used between every three digits to the left of the decimal
  mark.

- decimal.mark:

  (`string`)  
  Character used as the decimal mark.

- scale:

  (`scalar numeric`)  
  Values are multiplied by `scale` before rounding, e.g. `scale = 100`
  to show a proportion as a percentage.

- prefix, suffix:

  (`string`)  
  Text added before and after each formatted value.

- na:

  (`string`)  
  Replacement for missing values.

- ...:

  Not used. Accepted so that formatting functions can be called
  interchangeably.

- prepend_p:

  (`scalar logical`)  
  Whether to prefix the value with `"p="` (or `"p"` when the value
  starts with `<` or `>`).

## Value

A function that takes a numeric vector and returns a character vector.

## See also

Other style helpers:
[`style_number()`](https://tgerke.github.io/ltsummary/reference/style_number.md),
[`style_percent()`](https://tgerke.github.io/ltsummary/reference/style_percent.md),
[`style_pvalue()`](https://tgerke.github.io/ltsummary/reference/style_pvalue.md),
[`style_ratio()`](https://tgerke.github.io/ltsummary/reference/style_ratio.md),
[`style_sigfig()`](https://tgerke.github.io/ltsummary/reference/style_sigfig.md)

## Examples

``` r
fmt <- label_style_number(digits = 1)
fmt(c(1.25, 10.35))
#> [1] "1.3"  "10.4"

label_style_pvalue(digits = 2, prepend_p = TRUE)(0.0234)
#> [1] "p=0.023"
```
