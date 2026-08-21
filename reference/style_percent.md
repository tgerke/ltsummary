# Style percentages

Formats proportions as percentages without a percent sign. Values of 10%
and above get `digits` decimal places, values below 10% get one more,
and values too small to show are displayed as e.g. `"<0.1"`.

## Usage

``` r
style_percent(
  x,
  digits = 0,
  big.mark = ifelse(decimal.mark == ",", " ", ","),
  decimal.mark = getOption("OutDec"),
  prefix = "",
  suffix = "",
  na = NA_character_,
  ...
)
```

## Arguments

- x:

  (`numeric`)  
  Proportions between 0 and 1.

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

- prefix, suffix:

  (`string`)  
  Text added before and after each formatted value.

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
[`style_pvalue()`](https://tgerke.github.io/ltsummary/reference/style_pvalue.md),
[`style_ratio()`](https://tgerke.github.io/ltsummary/reference/style_ratio.md),
[`style_sigfig()`](https://tgerke.github.io/ltsummary/reference/style_sigfig.md)

## Examples

``` r
style_percent(c(0, 0.0001, 0.004, 0.0149, 0.099, 0.1, 0.995, NA))
#> [1] "0"    "<0.1" "0.4"  "1.5"  "9.9"  "10"   "100"  NA    
style_percent(0.125, digits = 1, suffix = "%")
#> [1] "12.5%"
```
