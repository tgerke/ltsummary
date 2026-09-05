ae_small <- data.frame(
  id = c(1L, 1L, 1L, 2L, 2L, 3L, 5L, 5L, 6L),
  trt = c("A", "A", "A", "A", "A", "A", "B", "B", "B"),
  soc = c("Nerv", "Nerv", "GI", "Nerv", "GI", "GI", "Nerv", "GI", "GI"),
  term = c("Head", "Head", "Naus", "Dizz", "Naus", "Vomi", "Head", "Naus", "Naus")
)
adsl_small <- data.frame(id = 1:8, trt = rep(c("A", "B"), each = 4))
tbl <- tbl_hierarchical(ae_small, variables = c(soc, term), by = trt,
                        denominator = adsl_small, id = id, overall_row = TRUE)

test_that("descending sort orders sections and rows by their summed counts", {
  x <- sort_hierarchical(tbl)
  b <- x$table_body
  # the overall row stays first; GI (3 + 2 subjects) outranks Nerv (2 + 1)
  expect_equal(b$variable[1], "..ard_hierarchical_overall..")
  expect_equal(b$label[b$variable == "soc"], c("GI", "Nerv"))
  # within GI: Naus 2 + 2 beats Vomi 1 + 0; within Nerv: Head 1 + 1 beats Dizz 1 + 0
  expect_equal(b$label[b$variable == "term"], c("Naus", "Vomi", "Head", "Dizz"))
  # a permutation only: the cells travel with their rows
  expect_equal(b$stat_1[b$label == "Naus"], "2 (50%)")
  expect_equal(names(x$call_list), "tbl_hierarchical")
  expect_snapshot(snap_body(x))
})

test_that("ties keep their order and alphanumeric restores the byte order", {
  # Head and Dizz tie at 1 subject in column A without Vomi and B
  ae_tie <- ae_small[ae_small$trt == "A" & ae_small$term != "Vomi", ]
  x <- sort_hierarchical(tbl_hierarchical(ae_tie, variables = c(soc, term), by = trt,
                                          denominator = adsl_small, id = id))
  expect_equal(x$table_body$label[x$table_body$group1_level == "Nerv" &
                                    x$table_body$variable == "term"], c("Dizz", "Head"))
  # a descending sort then an alphanumeric one round-trips
  y <- sort_hierarchical(sort_hierarchical(tbl), "alphanumeric")
  expect_equal(y$table_body, tbl$table_body)
  # per-variable types mix
  z <- sort_hierarchical(tbl, sort = list(soc = "descending", term = "alphanumeric"))
  expect_equal(z$table_body$label[z$table_body$variable == "soc"], c("GI", "Nerv"))
  expect_equal(z$table_body$label[z$table_body$variable == "term"],
               c("Naus", "Vomi", "Dizz", "Head"))
})

test_that("sorting a variable outside include sums its children, with a message", {
  t2 <- tbl_hierarchical(ae_small, variables = c(soc, term), by = trt,
                         denominator = adsl_small, id = id, include = term)
  expect_snapshot(x <- sort_hierarchical(t2))
  expect_equal(x$table_body$var_label[x$table_body$variable == "soc"], c("GI", "Nerv"))
})

test_that("styling survives the permutation because selectors are predicates", {
  x <- sort_hierarchical(tbl)
  ind <- finalize_styling(x)$indent
  rows_at_4 <- sort(unique(unlist(ind$row_numbers[ind$n_spaces == 4])))
  expect_equal(rows_at_4, which(x$table_body$variable == "term"))
  expect_snapshot(snap_lt(x))
})

test_that("sort_hierarchical() validates its input", {
  expect_snapshot(sort_hierarchical(tbl, sort = ~"upwards"), error = TRUE)
  expect_snapshot(sort_hierarchical(tbl_summary(trial, include = age)), error = TRUE)
  expect_snapshot(sort_hierarchical(trial), error = TRUE)
})

test_that("by_level ranks the rows by one arm's counts", {
  # arm A: GI has 3 subjects and Nerv 2; Naus 2 and Vomi 1; Head and Dizz tie
  # at 1, so they keep the alphanumeric order (the sum over arms put Head first)
  x <- sort_hierarchical(tbl, by_level = "A")
  b <- x$table_body
  expect_equal(b$label[b$variable == "soc"], c("GI", "Nerv"))
  expect_equal(b$label[b$variable == "term"], c("Naus", "Vomi", "Dizz", "Head"))
  # arm B: GI 2 and Nerv 1; Naus 2 and Vomi 0; Head 1 and Dizz 0
  y <- sort_hierarchical(tbl, by_level = "B")
  expect_equal(y$table_body$label[y$table_body$variable == "term"], c("Naus", "Vomi", "Head", "Dizz"))
  # alphanumeric ignores it
  z <- sort_hierarchical(tbl, "alphanumeric", by_level = "B")
  expect_equal(z$table_body, tbl$table_body)
  # a count table: arm A has 3 rows in each class, so GI keeps first place;
  # Head (2 rows) outranks Dizz (1) and Naus (2) outranks Vomi (1)
  cnt <- sort_hierarchical(tbl_hierarchical_count(ae_small, variables = c(soc, term), by = trt), by_level = "A")
  expect_equal(cnt$table_body$label[cnt$table_body$variable == "soc"], c("GI", "Nerv"))
  expect_equal(cnt$table_body$label[cnt$table_body$variable == "term"], c("Naus", "Vomi", "Head", "Dizz"))
  expect_snapshot(snap_body(x))
  expect_snapshot(sort_hierarchical(tbl, by_level = "C"), error = TRUE)
  expect_snapshot(sort_hierarchical(tbl, by_level = c("A", "B")), error = TRUE)
  no_by <- tbl_hierarchical(ae_small, variables = c(soc, term), denominator = adsl_small, id = id)
  expect_snapshot(sort_hierarchical(no_by, by_level = "A"), error = TRUE)
})

test_that("sort_hierarchical() keeps emptied sections", {
  x <- filter_hierarchical(tbl, n > 100, keep_empty = TRUE)
  expect_setequal(sort_hierarchical(x)$table_body$label, x$table_body$label)
})
