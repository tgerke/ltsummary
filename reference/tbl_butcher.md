# Butcher table

A table object carries the data and statistics it was built from, so it
can become large. `tbl_butcher()` removes every element except those
required to print the table. Functions that add information or modify
the table, such as
[`add_global_p()`](https://tgerke.github.io/ltsummary/reference/add_global_p.md),
no longer run on the butchered object; most
[`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
calls continue to work.

## Usage

``` r
tbl_butcher(x, include = c("table_body", "table_styling"))
```

## Arguments

- x:

  (`ltsummary`)  
  An ltsummary object.

- include:

  (`character`)  
  Names of additional elements to retain in the object.
  `c("table_body", "table_styling")` is always retained.

## Value

An ltsummary object.

## See also

Other advanced modifiers:
[`modify_bold_italic`](https://tgerke.github.io/ltsummary/reference/modify_bold_italic.md),
[`modify_column_alignment()`](https://tgerke.github.io/ltsummary/reference/modify_column_alignment.md),
[`modify_column_hide()`](https://tgerke.github.io/ltsummary/reference/modify_column_hide.md),
[`modify_column_merge()`](https://tgerke.github.io/ltsummary/reference/modify_column_merge.md),
[`modify_fmt_fun()`](https://tgerke.github.io/ltsummary/reference/modify_fmt_fun.md),
[`modify_indent()`](https://tgerke.github.io/ltsummary/reference/modify_indent.md),
[`modify_missing_symbol()`](https://tgerke.github.io/ltsummary/reference/modify_missing_symbol.md),
[`modify_post_fmt_fun()`](https://tgerke.github.io/ltsummary/reference/modify_post_fmt_fun.md)

## Examples

``` r
tbl_large <- tbl_uvregression(trial, y = age, method = lm)
tbl_butchered <- tbl_butcher(tbl_large)

# size comparison
object.size(tbl_large) |> format(units = "Kb")
#> [1] "5901.2 Kb"
object.size(tbl_butchered) |> format(units = "Kb")
#> [1] "1657.6 Kb"
```
