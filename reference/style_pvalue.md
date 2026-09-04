# Style p-values

Formats p-values the way most journals expect: values above `0.9` (for
`digits = 1`) are shown as `">0.9"`, values below `0.001` as `"<0.001"`,
and the number of decimals in between shrinks as the p-value grows.

## Usage

``` r
style_pvalue(
  x,
  digits = 1,
  prepend_p = FALSE,
  big.mark = ifelse(decimal.mark == ",", " ", ","),
  decimal.mark = getOption("OutDec"),
  na = NA_character_,
  ...
)
```

## Arguments

- x:

  (`numeric`)  
  P-values between 0 and 1. Values outside that range are returned as
  `NA`.

- digits:

  (`integer`)  
  Number of decimal places for large p-values: `1`, `2` or `3`.

- prepend_p:

  (`scalar logical`)  
  Whether to prefix the value with `"p="` (or `"p"` when the value
  starts with `<` or `>`).

- big.mark:

  (`string`)  
  Character used between every three digits to the left of the decimal
  mark.

- decimal.mark:

  (`string`)  
  Character used as the decimal mark.

- na:

  (`string`)  
  Replacement for missing values.

- ...:

  Not used. Accepted so that formatting functions can be called
  interchangeably.

## Value

A character vector the same length as `x`.

## See also

Other style helpers:
[`label_style`](https://tgerke.github.io/ltsummary/reference/label_style.md),
[`style_number()`](https://tgerke.github.io/ltsummary/reference/style_number.md),
[`style_percent()`](https://tgerke.github.io/ltsummary/reference/style_percent.md),
[`style_ratio()`](https://tgerke.github.io/ltsummary/reference/style_ratio.md),
[`style_sigfig()`](https://tgerke.github.io/ltsummary/reference/style_sigfig.md)

## Examples

``` r
style_pvalue(c(0.0001, 0.0099, 0.049, 0.123, 0.15, 0.95))
#> [1] "<0.001" "0.010"  "0.049"  "0.12"   "0.2"    ">0.9"  
style_pvalue(c(0.0001, 0.049, 0.95), prepend_p = TRUE)
#> [1] "p<0.001" "p=0.049" "p>0.9"  
style_pvalue(0.994, digits = 2)
#> [1] ">0.99"
```
