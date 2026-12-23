# Assign default summary types

Determines how each variable is summarized: `"continuous"` (one line of
statistics), `"continuous2"` (one line per statistic), `"categorical"`
(one line per level) or `"dichotomous"` (one line showing a single
level). The rules follow gtsummary: a user-specified `type` wins; a
variable with a `value` is dichotomous; logicals, `0/1` numerics and
two-level yes/no variables are dichotomous; factors and characters are
categorical; numeric, date and time variables with fewer than
`cat_threshold` distinct values are categorical and otherwise
continuous. Continuous variables get the type `"continuous"` unless
`options(ltsummary.default_con_type = "continuous2")` is set.

## Usage

``` r
assign_summary_type(
  data,
  variables,
  value,
  type = NULL,
  cat_threshold = getOption("ltsummary.cat_threshold", 10L),
  dichotomous_values = NULL
)
```

## Arguments

- data:

  (`data.frame`)  
  A data frame.

- variables:

  (`character`)  
  Variables to assign a type to.

- value:

  (named `list`)  
  Values for dichotomous variables, keyed by variable name.

- type:

  (named `list`)  
  User-specified types, keyed by variable name.

- cat_threshold:

  (`integer`)  
  Numeric variables with fewer than this many distinct non-missing
  values are treated as categorical. The default can be set with
  `options(ltsummary.cat_threshold = )`.

- dichotomous_values:

  (named `list`)  
  The level to show for each dichotomous variable, keyed by variable
  name. The list takes the place of the rule for logical, `0/1` and
  yes/no variables: a variable in it is dichotomous, and one that is
  missing from it is not. Default is `NULL`, which applies the rule.
  `type` and `value` come before either.

## Value

A named list of summary types.

## See also

Other summary engine:
[`assign_summary_digits()`](https://tgerke.github.io/ltsummary/reference/assign_summary_digits.md)

## Examples

``` r
assign_summary_type(
  data = trial,
  variables = c("age", "grade", "response"),
  value = NULL
)
#> $age
#> [1] "continuous"
#> 
#> $grade
#> [1] "categorical"
#> 
#> $response
#> [1] "dichotomous"
#> 

# a numeric variable with few distinct values is categorical by default
df <- data.frame(x = rep(1:3, 10))
assign_summary_type(df, "x", value = NULL)
#> $x
#> [1] "categorical"
#> 
assign_summary_type(df, "x", value = NULL, cat_threshold = 3L)
#> $x
#> [1] "continuous"
#> 

# name the dichotomous variables instead of having them detected
assign_summary_type(
  data = trial,
  variables = c("age", "grade", "response"),
  value = NULL,
  dichotomous_values = list(grade = "III")
)
#> $age
#> [1] "continuous"
#> 
#> $grade
#> [1] "dichotomous"
#> 
#> $response
#> [1] "categorical"
#> 
```
