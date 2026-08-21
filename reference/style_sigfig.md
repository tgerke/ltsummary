# Style with significant figures

Rounds each value to `digits` significant figures and formats it, so
that `0.123` becomes `"0.12"`, `1.23` becomes `"1.2"` and `12.3` becomes
`"12"`. Values with more integer digits than `digits` are shown without
decimals.

## Usage

``` r
style_sigfig(
  x,
  digits = 2,
  scale = 1,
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
  Numeric vector.

- digits:

  (`integer`)  
  Number of significant figures.

- scale:

  (`scalar numeric`)  
  Values are multiplied by `scale` before rounding, e.g. `scale = 100`
  to show a proportion as a percentage.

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
[`style_percent()`](https://tgerke.github.io/ltsummary/reference/style_percent.md),
[`style_pvalue()`](https://tgerke.github.io/ltsummary/reference/style_pvalue.md),
[`style_ratio()`](https://tgerke.github.io/ltsummary/reference/style_ratio.md)

## Examples

``` r
style_sigfig(c(0.12345, 1.2345, 12.345, 1234.5))
#> [1] "0.12"  "1.2"   "12"    "1,235"
style_sigfig(c(0.9949, 1.005), digits = 3)
#> [1] "0.995" "1.01" 
```
