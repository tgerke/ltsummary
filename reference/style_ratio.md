# Style ratios

Formats ratios such as odds and hazard ratios: values below 1 get
`digits` significant figures and values of 1 or more get one extra, so
that `0.123` becomes `"0.12"`, `1.005` becomes `"1.01"` and `12.3`
becomes `"12.3"`.

## Usage

``` r
style_ratio(
  x,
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

- x:

  (`numeric`)  
  Numeric vector.

- digits:

  (`integer`)  
  Number of significant figures for values below one.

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
[`style_sigfig()`](https://tgerke.github.io/ltsummary/reference/style_sigfig.md)

## Examples

``` r
style_ratio(c(0.1234, 0.995, 1.005, 9.95, 10.5, 123.4))
#> [1] "0.12" "1.00" "1.01" "9.95" "10.5" "123" 
```
