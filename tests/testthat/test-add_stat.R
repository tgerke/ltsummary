# df_small: grp a has num 1, 2, 3 and cat x, y, x; grp b has num 10, 20, NA
# and cat y, y, x. flag is TRUE, FALSE, TRUE in a and TRUE, NA, FALSE in b.
tbl <- tbl_summary(df_small, by = grp, include = c(num, cat, flag), type = num ~ "continuous",
                   statistic = num ~ "{mean} ({sd})", missing = "no")

test_that("add_stat() adds custom columns on label or level rows", {
  my_stat <- function(data, variable, by, ...) kruskal.test(data[[variable]] ~ as.factor(data[[by]]))$p.value
  x <- add_stat(tbl, fns = num ~ my_stat)
  expect_equal(names(x$table_body)[8], "add_stat_1")
  expect_equal(x$table_body$add_stat_1, c(kruskal.test(df_small$num ~ as.factor(df_small$grp))$p.value, NA, NA, NA, NA))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "add_stat_1"], "add_stat_1")
  expect_false(h$hide[h$column == "add_stat_1"])
  expect_equal(as.data.frame(x, col_labels = FALSE)$add_stat_1[1], style_sigfig(x$table_body$add_stat_1[1], digits = 3))
  expect_equal(names(x$call_list), c("tbl_summary", "add_stat"))
  expect_equal(names(add_stat(x, fns = num ~ my_stat)$table_body)[9], "add_stat_2")

  # a data frame keeps its column names; p.value columns get p-value formatting
  two <- function(data, variable, ...) data.frame(p.value = 0.0004, n_obs = sum(!is.na(data[[variable]])))
  y <- add_stat(tbl, fns = everything() ~ two)
  expect_equal(y$table_body$p.value, c(0.0004, 0.0004, NA, NA, 0.0004))
  expect_equal(y$table_body$n_obs, c(5, 6, NA, NA, 5))
  df <- as.data.frame(y, col_labels = FALSE)
  expect_equal(df$p.value[1], "<0.001")
  expect_equal(df$n_obs[1], "5.00")

  # level rows: one value per level
  lev <- function(data, variable, ...) seq_along(levels(data[[variable]]))
  z <- add_stat(tbl, fns = cat ~ lev, location = cat ~ "level")
  expect_equal(z$table_body$add_stat_1, c(NA, NA, 1, 2, NA))
  chr <- function(...) "text"
  expect_equal(add_stat(tbl, fns = num ~ chr)$table_body$add_stat_1[1], "text")
  only_data <- function(data) nrow(data)
  expect_equal(add_stat(tbl, fns = num ~ only_data)$table_body$add_stat_1[1], 6)
  fct <- function(...) data.frame(f = factor("lvl"))
  expect_equal(add_stat(tbl, fns = num ~ fct)$table_body$f[1], "lvl")
  expect_snapshot(snap_body(y))
})

test_that("add_stat() reports conditions and validates its input", {
  boom <- function(data, variable, by, ...) stop("boom")
  expect_snapshot(x <- add_stat(tbl, fns = num ~ boom))
  expect_true(is.na(x$table_body$add_stat_1[1]))
  noisy <- function(data, variable, by, ...) {
    warning("careful")
    1
  }
  expect_snapshot(y <- add_stat(tbl, fns = num ~ noisy))
  expect_equal(y$table_body$add_stat_1[1], 1)
  bad <- function(data, variable, by, ...) c(1, 2)
  expect_error(add_stat(tbl, fns = num ~ bad), "Dimension of \"num\"")
  expect_error(add_stat(tbl, fns = num ~ "my_stat"), "`fns`")
  expect_error(add_stat(tbl, fns = num ~ noisy, location = num ~ "foo"), "`location`")
  exists <- function(...) data.frame(stat_1 = 1)
  expect_error(add_stat(tbl, fns = num ~ exists), "already exist")
  expect_error(add_stat(tbl), "`fns` argument cannot be missing")
  expect_error(add_stat(lm(num ~ grp, df_small) |> tbl_regression(), fns = grp ~ noisy), "created with `tbl_summary()`", fixed = TRUE)
})
