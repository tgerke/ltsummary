# one row per adverse event: subject 1 has two Headache events in Nervous,
# so rates count it once there while counts see both rows
ae_small <- data.frame(
  id = c(1L, 1L, 1L, 2L, 2L, 3L, 5L, 5L, 6L),
  trt = c("A", "A", "A", "A", "A", "A", "B", "B", "B"),
  soc = c("Nerv", "Nerv", "GI", "Nerv", "GI", "GI", "Nerv", "GI", "GI"),
  term = c("Head", "Head", "Naus", "Dizz", "Naus", "Vomi", "Head", "Naus", "Naus")
)
adsl_small <- data.frame(id = 1:8, trt = rep(c("A", "B"), each = 4))

test_that("tbl_hierarchical() counts distinct subjects against the denominator", {
  x <- tbl_hierarchical(ae_small, variables = c(soc, term), by = trt,
                        denominator = adsl_small, id = id, overall_row = TRUE)
  b <- x$table_body
  expect_equal(names(b), c("row_type", "group1", "group1_level", "var_label",
                           "variable", "label", "stat_1", "stat_2"))
  # overall row first: A has subjects 1, 2, 3 of 4; B has 5, 6 of 4
  expect_equal(b$variable[1], "..ard_hierarchical_overall..")
  expect_equal(b$label[1], "Number of patients with event")
  expect_equal(b$stat_1[1], "3 (75%)")
  expect_equal(b$stat_2[1], "2 (50%)")
  # sections in byte order: GI before Nerv; GI A = subjects 1, 2, 3
  expect_equal(b$label[b$variable == "soc"], c("GI", "Nerv"))
  expect_equal(b$stat_1[b$label == "GI"], "3 (75%)")
  # subject 1 has two Head rows and counts once
  expect_equal(b$stat_1[b$label == "Head"], "1 (25%)")
  # a combination observed only in one column shows a zero cell in the other
  expect_equal(b$stat_2[b$label == "Vomi"], "0 (0%)")
  # a summary row carries its own group pair, a leaf its parent's
  expect_equal(b$group1_level[b$label == "GI"], "GI")
  expect_equal(b$group1_level[b$label == "Naus"], "GI")
  expect_snapshot(snap_body(x))
  expect_snapshot(snap_lt(x))
})

test_that("tbl_hierarchical_count() counts rows and needs no denominator", {
  x <- tbl_hierarchical_count(ae_small, variables = c(soc, term), by = trt)
  b <- x$table_body
  # both Head rows of subject 1 count
  expect_equal(b$stat_1[b$label == "Head"], "2")
  expect_equal(b$stat_1[b$label == "GI"], "3")
  # without a denominator the headers carry only the level
  h <- x$table_styling$header
  expect_equal(h$label[match(c("stat_1", "stat_2"), h$column)], c("**A**", "**B**"))
  # a denominator fills the header counts but never the cells
  y <- tbl_hierarchical_count(ae_small, variables = c(soc, term), by = trt,
                              denominator = adsl_small)
  hy <- y$table_styling$header
  expect_equal(hy$label[match(c("stat_1", "stat_2"), hy$column)],
               c("**A**  \nN = 4", "**B**  \nN = 4"))
  expect_equal(y$table_body$stat_1, x$table_body$stat_1)
  expect_snapshot(snap_body(x))
})

test_that("percentages follow the denominator and the digits options", {
  # Nerv without `by`: subjects 1, 2, 5 of 8 = 37.5%, rounded half away from zero
  x <- tbl_hierarchical(ae_small, variables = soc, denominator = adsl_small, id = id)
  expect_equal(x$table_body$stat_0[x$table_body$label == "Nerv"], "3 (38%)")
  y <- tbl_hierarchical(ae_small, variables = soc, denominator = adsl_small, id = id,
                        digits = ~list(p = 1))
  expect_equal(y$table_body$stat_0[y$table_body$label == "Nerv"], "3 (37.5%)")
  # an integer denominator applies to every column
  z <- tbl_hierarchical(ae_small, variables = soc, by = trt, denominator = 10L, id = id)
  expect_equal(z$table_body$stat_1[z$table_body$label == "GI"], "3 (30%)")
  hz <- z$table_styling$header
  expect_equal(hz$label[match(c("stat_1", "stat_2"), hz$column)], c("**A**", "**B**"))
})

test_that("levels of a non-include variable become label rows", {
  x <- tbl_hierarchical(ae_small, variables = c(soc, term), by = trt,
                        denominator = adsl_small, id = id, include = term)
  b <- x$table_body
  soc_rows <- b[b$variable == "soc", ]
  expect_equal(soc_rows$row_type, c("label", "label"))
  expect_equal(soc_rows$var_label, c("GI", "Nerv"))
  expect_true(all(is.na(soc_rows$stat_1)))
})

test_that("an ordered last variable tabulates subjects at their highest level", {
  ae_sev <- data.frame(
    id = c(1L, 1L, 2L, 3L, 3L),
    trt = rep("A", 5),
    soc = rep("GI", 5),
    sev = factor(c("Low", "High", "Low", "Mid", "Mid"),
                 levels = c("Low", "Mid", "High"), ordered = TRUE)
  )
  adsl_sev <- data.frame(id = 1:4, trt = "A")
  # subject 1 counts only under High; rows resort by text when the section
  # variable is included
  x <- tbl_hierarchical(ae_sev, variables = c(soc, sev), by = trt,
                        denominator = adsl_sev, id = id)
  sev_rows <- x$table_body[x$table_body$variable == "sev", ]
  expect_equal(sev_rows$label, c("High", "Low", "Mid"))
  expect_equal(sev_rows$stat_1, c("1 (25%)", "1 (25%)", "1 (25%)"))
  # with only the last variable included, rows keep the factor order
  y <- tbl_hierarchical(ae_sev, variables = c(soc, sev), by = trt,
                        denominator = adsl_sev, id = id, include = sev)
  expect_equal(y$table_body$label[y$table_body$variable == "sev"], c("Low", "Mid", "High"))
  # a level no subject peaks at is dropped: give everyone a High event
  ae_top <- rbind(ae_sev, data.frame(id = 2:3, trt = "A", soc = "GI",
                                     sev = factor("High", levels = levels(ae_sev$sev), ordered = TRUE)))
  z <- tbl_hierarchical(ae_top, variables = c(soc, sev), by = trt,
                        denominator = adsl_sev, id = id)
  expect_equal(z$table_body$label[z$table_body$variable == "sev"], "High")
  # counts treat an ordered factor like an unordered one (gtsummary errors)
  cnt <- tbl_hierarchical_count(ae_sev, variables = c(soc, sev), by = trt)
  expect_equal(cnt$table_body$label[cnt$table_body$variable == "sev"],
               c("High", "Low", "Mid"))
  expect_equal(cnt$table_body$stat_1[cnt$table_body$variable == "sev"], c("1", "2", "2"))
})

test_that("rows with missing hierarchy or by values are dropped with a message", {
  ae_na <- ae_small
  ae_na$soc[1] <- NA
  expect_snapshot(x <- tbl_hierarchical(ae_na, variables = c(soc, term), by = trt,
                                        denominator = adsl_small, id = id))
  # the second Head row of subject 1 remains, so the rate is unchanged
  expect_equal(x$table_body$stat_1[x$table_body$label == "Head"], "1 (25%)")
})

test_that("the hierarchy header stacks the labels and inputs keep the overall key", {
  ae_lab <- ae_small
  attr(ae_lab$soc, "label") <- "System Organ Class"
  x <- tbl_hierarchical(ae_lab, variables = c(soc, term), by = trt,
                        denominator = adsl_small, id = id)
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "label"],
               "**System Organ Class**  \n    **term**")
  expect_equal(h$label[h$column == "stat_1"], "**A**  \nN = 4")
  # the statistic and label inputs always carry the overall key, for add_overall()
  expect_true("..ard_hierarchical_overall.." %in% names(x$inputs$statistic))
  expect_true("..ard_hierarchical_overall.." %in% names(x$inputs$label))
  expect_equal(names(x$call_list), "tbl_hierarchical")
  # the statistic footnote names the counting statistics
  fh <- x$table_styling$footnote_header
  expect_equal(unique(fh$footnote[fh$column %in% c("stat_1", "stat_2")]), "n (%)")
})

test_that("the group indentation follows the hierarchy depth", {
  x <- tbl_hierarchical(ae_small, variables = c(soc, term), by = trt,
                        denominator = adsl_small, id = id, overall_row = TRUE)
  ind <- finalize_styling(x)$indent
  rows_at <- function(n) sort(unique(unlist(ind$row_numbers[ind$n_spaces == n])))
  # overall and soc rows sit at 0, term rows at 4
  expect_equal(rows_at(4), which(x$table_body$variable == "term"))
})

test_that("tbl_hierarchical() and tbl_hierarchical_count() validate their input", {
  expect_snapshot(tbl_hierarchical(ae_small, variables = c(soc, term)), error = TRUE)
  expect_snapshot(
    tbl_hierarchical(ae_small, variables = c(soc, term), id = id),
    error = TRUE
  )
  expect_snapshot(
    tbl_hierarchical(ae_small, variables = c(soc, term), id = id, denominator = "nope"),
    error = TRUE
  )
  expect_snapshot(
    tbl_hierarchical(ae_small, variables = c(soc, term), by = trt, id = id,
                     denominator = data.frame(id = 1:8)),
    error = TRUE
  )
  expect_snapshot(
    tbl_hierarchical(ae_small, variables = c(soc, term), id = id, denominator = adsl_small,
                     statistic = ~"{mean}"),
    error = TRUE
  )
  expect_snapshot(
    tbl_hierarchical_count(ae_small, variables = c(soc, term), statistic = ~"{n} ({p}%)"),
    error = TRUE
  )
})

test_that("an integer denominator without by sets the column N and the rates", {
  x <- tbl_hierarchical(ae_small, variables = c(soc, term), id = id, denominator = 8)
  b <- x$table_body
  # subjects 1, 2 and 5 have a Nerv event: 3 of 8
  expect_equal(b$stat_0[b$variable == "soc" & b$label == "Nerv"], "3 (38%)")
  h <- x$table_styling$header
  expect_match(h$label[h$column == "stat_0"], "8")
})

test_that("the hierarchical builders validate their arguments", {
  expect_error(tbl_hierarchical(ae_small), "`variables` argument cannot be missing")
  expect_error(tbl_hierarchical(ae_small, variables = soc, id = starts_with("zz"), denominator = 8), "`id` argument cannot be empty")
  expect_error(tbl_hierarchical_count(ae_small), "`variables` argument cannot be missing")
  expect_error(tbl_hierarchical_count(ae_small[0, ], variables = soc), "at least one row")
  expect_error(tbl_hierarchical_count(ae_small, variables = starts_with("zz")), "at least one variable")
  bad <- ae_small
  bad[["..ard_hierarchical_overall.."]] <- 1
  expect_error(tbl_hierarchical_count(bad, variables = c("soc", "..ard_hierarchical_overall..")), "cannot include a column named")
  expect_error(tbl_hierarchical_count(ae_small, variables = soc, by = c(trt, term)), "length 1 or empty")
  expect_error(tbl_hierarchical_count(ae_small, variables = soc, denominator = "n"), "empty, a data frame, or an integer")
})
