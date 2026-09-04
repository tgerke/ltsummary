ae_small <- data.frame(
  id = c(1L, 1L, 1L, 2L, 2L, 3L, 5L, 5L, 6L),
  trt = c("A", "A", "A", "A", "A", "A", "B", "B", "B"),
  soc = c("Nerv", "Nerv", "GI", "Nerv", "GI", "GI", "Nerv", "GI", "GI"),
  term = c("Head", "Head", "Naus", "Dizz", "Naus", "Vomi", "Head", "Naus", "Naus")
)
adsl_small <- data.frame(id = 1:8, trt = rep(c("A", "B"), each = 4))
tbl <- tbl_hierarchical(ae_small, variables = c(soc, term), by = trt,
                        denominator = adsl_small, id = id, overall_row = TRUE)
shown <- function(x) names(as.data.frame(x, col_labels = FALSE))
estimate_footnote <- function(x) {
  fh <- x$table_styling$footnote_header
  fh$footnote[fh$column == "estimate"]
}

test_that("add_difference() subtracts the rates of the two by levels", {
  # rates: A has GI 3/4, Nerv 2/4, Naus 2/4, Vomi 1/4, Dizz 1/4 and Head 1/4;
  # B has GI 2/4, Nerv 1/4, Naus 2/4, Vomi 0, Dizz 0 and Head 1/4
  x <- add_difference(tbl)
  b <- x$table_body
  expect_equal(names(b)[length(b)], "estimate")
  expect_equal(b$label, c("Number of patients with event", "GI", "Naus", "Vomi", "Nerv", "Dizz", "Head"))
  expect_equal(b$estimate, c(NA, "25.0%", "0.0%", "25.0%", "25.0%", "25.0%", "0.0%"))
  expect_equal(x$stats$add_difference$stat, c(0.25, 0, 0.25, 0.25, 0.25, 0))
  expect_equal(x$stats$add_difference$variable_level, c("GI", "Naus", "Vomi", "Nerv", "Dizz", "Head"))
  expect_equal(unique(x$stats$add_difference$stat_name), "estimate")
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "estimate"], "**Rate Difference**")
  expect_false(h$hide[h$column == "estimate"])
  expect_equal(estimate_footnote(x), "Difference: A - B")
  expect_equal(shown(x), c("label", "stat_1", "stat_2", "estimate"))
  expect_equal(as.data.frame(x, col_labels = FALSE)$estimate[1:3], c(NA, "25.0%", "0.0%"))
  expect_equal(names(x$call_list), c("tbl_hierarchical", "add_difference"))
  expect_snapshot(snap_body(x))
})

test_that("levels chooses the pair and its direction, and the pattern the display", {
  y <- add_difference(tbl, levels = c("B", "A"))
  expect_equal(y$table_body$estimate[2:3], c("-25.0%", "0.0%"))
  expect_equal(estimate_footnote(y), "Difference: B - A")
  z <- add_difference(tbl, statistic = "{estimate}", estimate_fun = label_style_sigfig(digits = 2))
  expect_equal(z$table_body$estimate[2:3], c("0.25", "0.00"))
  # a third arm makes the pair required; C has GI 1/2 and Naus 1/2
  ae3 <- rbind(ae_small, data.frame(id = 9L, trt = "C", soc = "GI", term = "Naus"))
  adsl3 <- rbind(adsl_small, data.frame(id = 9:10, trt = "C"))
  three <- tbl_hierarchical(ae3, variables = c(soc, term), by = trt, denominator = adsl3, id = id)
  expect_snapshot(add_difference(three), error = TRUE)
  w <- add_difference(three, levels = c("C", "A"))
  b <- w$table_body
  expect_equal(b$estimate[b$label %in% c("GI", "Naus", "Vomi")], c("-25.0%", "0.0%", "-25.0%"))
  expect_equal(estimate_footnote(w), "Difference: C - A")
})

test_that("the column survives sorting, filtering, an overall column and the overall row", {
  s <- add_difference(sort_hierarchical(tbl))
  expect_equal(s$table_body$estimate[s$table_body$label == "Vomi"], "25.0%")
  expect_equal(s$table_body$estimate[s$table_body$label == "Head"], "0.0%")
  f <- add_difference(filter_hierarchical(tbl, n > 1))
  expect_equal(f$table_body$label, c("Number of patients with event", "GI", "Naus"))
  expect_equal(f$table_body$estimate, c(NA, "25.0%", "0.0%"))
  o <- add_difference(add_overall(tbl))
  expect_equal(shown(o), c("label", "stat_0", "stat_1", "stat_2", "estimate"))
  expect_equal(o$table_body$estimate[1:2], c(NA, "25.0%"))
  no_row <- tbl_hierarchical(ae_small, variables = c(soc, term), by = trt, denominator = adsl_small, id = id)
  expect_equal(add_difference(no_row)$table_body$estimate[1], "25.0%")
})

test_that("add_difference() on hierarchical tables errors cleanly", {
  expect_snapshot(add_difference(add_difference(tbl)), error = TRUE)
  no_by <- tbl_hierarchical(ae_small, variables = c(soc, term), denominator = adsl_small, id = id)
  expect_snapshot(add_difference(no_by), error = TRUE)
  expect_snapshot(add_difference(tbl, levels = "A"), error = TRUE)
  expect_snapshot(add_difference(tbl, levels = c("A", "A")), error = TRUE)
  expect_snapshot(add_difference(tbl, levels = c("A", "Z")), error = TRUE)
  expect_snapshot(add_difference(tbl, statistic = 1), error = TRUE)
  cnt <- tbl_hierarchical_count(ae_small, variables = c(soc, term), by = trt)
  expect_snapshot(add_difference(cnt), error = TRUE)
  expect_snapshot(add_difference(tbl_regression(lm(age ~ marker, trial))), error = TRUE)
})
