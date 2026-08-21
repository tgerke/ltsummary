
<!-- README.md is generated from README.Rmd. Please edit that file -->

# ltsummary

<!-- badges: start -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

ltsummary builds presentation-ready summary tables with the interface of
[gtsummary](https://www.danieldsjoberg.com/gtsummary/) and renders them
with [lt](https://github.com/yihui/lt), Yihui Xie’s lightweight grammar
of tables. The package depends on `lt`, `stats` and `utils` only; `lt`
in turn depends on `xfun`. A full install is four packages instead of
gtsummary’s sixty-eight.

The package is under active development. The design notes live in
[`decisions/`](decisions/).

## Installation

``` r
# install.packages("pak")
pak::pak("tgerke/ltsummary")
```
