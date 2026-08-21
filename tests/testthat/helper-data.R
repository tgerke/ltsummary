# Tiny data frame whose summary statistics can be checked by hand.
#   num (non-missing): 1, 2, 3, 10, 20 -> median 3, Q1 2, Q3 10 (type 2 quantiles)
#   group a: 1, 2, 3 -> 2 (1, 3); group b: 10, 20, NA -> 15 (10, 20)
df_small <- data.frame(
  grp = c("a", "a", "a", "b", "b", "b"),
  num = c(1, 2, 3, 10, 20, NA),
  cat = factor(c("x", "y", "x", "y", "y", "x")),
  flag = c(TRUE, FALSE, TRUE, TRUE, NA, FALSE),
  stringsAsFactors = FALSE
)
attr(df_small$num, "label") <- "A number"
