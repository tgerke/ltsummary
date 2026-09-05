# Six observations in two groups; the cells can be checked by hand.
#   y (binary):  a = 1, 0, 1 -> 2/3;  b = 1, 1, 0 -> 2/3
#   num:         a = 1, 2, 3;  b = 10, 20, NA
#   time/ev:     a = 1 (event), 2 (event), 3 (censored); b = 4 (event), 5, 6 (event)
d <- data.frame(
  grp = c("a", "a", "a", "b", "b", "b"), y = c(1, 0, 1, 1, 1, 0), num = c(1, 2, 3, 10, 20, NA),
  time = c(1, 2, 3, 4, 5, 6), ev = c(1, 1, 0, 1, 0, 1), stringsAsFactors = FALSE
)
a <- d[d$grp == "a", ]
b <- d[d$grp == "b", ]

test_that("binary cells count outcomes and compute Wilson limits", {
  w <- suppressWarnings(prop.test(2, 3, correct = FALSE))$conf.int
  cell <- function(type, y = a$y, ...) rift_binary_cell(y, type, digits = 2, ci = 0.95, risk_percent = FALSE, to = ", ", ...)$cell
  expect_equal(cell("outcomes"), "2")
  expect_equal(cell("outcomes/total"), "2/3")
  expect_equal(cell("cases/controls"), "2/1")
  expect_equal(cell("risk"), "0.67")
  expect_equal(cell("risk (ci)"), paste0("0.67 (", style_number(w[1], 2), ", ", style_number(w[2], 2), ")"))
  expect_equal(cell("outcomes (risk)"), "2 (0.67)")
  expect_equal(cell("outcomes/total (risk)"), "2/3 (0.67)")
  res <- rift_binary_cell(a$y, "risk (ci)", 0, 0.95, TRUE, ", ")
  expect_equal(res$cell, paste0("67% (", style_number(w[1], 0, scale = 100), ", ", style_number(w[2], 0, scale = 100), ")"))
  expect_equal(res$stats$estimate, 2 / 3)
  expect_equal(res$stats$conf.low, w[1])
  expect_equal(res$fmt$estimate, "67%")
  expect_equal(res$fmt$n, "2")
  # a missing outcome makes the count missing, an empty group too
  expect_equal(rift_binary_cell(c(1, NA), "outcomes/total (risk)", 2, 0.95, FALSE, ", ")$cell, "--/2 (--)")
  expect_equal(rift_binary_cell(c(1, NA), "risk (ci)", 2, 0.95, FALSE, ", ")$cell, "--")
  expect_equal(rift_binary_cell(numeric(), "risk", 2, 0.95, FALSE, ", ")$cell, "--")
})

test_that("continuous cells use the normal interval and type-7 quantiles", {
  cell <- function(type, y = a$num) rift_continuous_cell(y, type, digits = 2, ci = 0.95, to = ", ")$cell
  expect_equal(cell("total"), "3")
  expect_equal(cell("sum"), "6.00")
  expect_equal(cell("mean"), "2.00")
  expect_equal(cell("mean (sd)"), "2.00 (1.00)")
  expect_equal(cell("sd"), "1.00")
  se <- sqrt(var(a$num) / 3)
  expect_equal(cell("mean (ci)"), paste0("2.00 (", style_number(2 - qnorm(0.975) * se, 2), ", ", style_number(2 + qnorm(0.975) * se, 2), ")"))
  expect_equal(cell("geomean"), style_number(exp(mean(log(1:3))), 2))
  expect_equal(cell("median"), "2.00")
  expect_equal(cell("median (iqr)"), "2.00 (1.50, 2.50)")
  expect_equal(cell("range"), "1.00, 3.00")
  # a missing value makes everything but the count missing
  expect_equal(cell("total", b$num), "3")
  expect_equal(cell("mean (sd)", b$num), "-- (--)")
  expect_equal(cell("median (iqr)", b$num), "-- (--, --)")
  expect_equal(cell("range", b$num), "--")
  expect_equal(cell("mean", numeric()), "--")
  res <- rift_continuous_cell(a$num, "median (iqr)", 1, 0.95, " to ")
  expect_equal(res$stats[c("N", "estimate", "p25", "p75")], list(N = 3L, estimate = 2, p25 = 1.5, p75 = 2.5))
  expect_equal(res$cell, "2.0 (1.5 to 2.5)")
})

test_that("event-time cells count events and person-time and read survival curves", {
  skip_if_not_installed("survival")
  g <- a
  g$.time <- g$time
  g$.event <- g$ev
  g$.event_compete <- g$ev
  cell <- function(type, data = g, digits = 1, timepoint = 2.5, factor = 1000) {
    rift_event_time_cell(data, type, digits, 0.95, factor, FALSE, ", ", timepoint, NULL, FALSE)$cell
  }
  expect_equal(cell("events"), "2")
  expect_equal(cell("time", digits = 0), "6")
  expect_equal(cell("events/time", digits = 0), "2/6")
  expect_equal(cell("events/total"), "2/3")
  expect_equal(cell("rate"), style_number(2 / 6 * 1000, 1))
  z <- qnorm(0.975)
  expect_equal(cell("rate (ci)"), paste0(style_number(2 / 6 * 1000, 1), " (", style_number(exp(log(2 / 6) - z / sqrt(2)) * 1000, 1), ", ", style_number(exp(log(2 / 6) + z / sqrt(2)) * 1000, 1), ")"))
  expect_equal(cell("events/time (rate)"), paste0("2/6 (", style_number(2 / 6 * 1000, 1), ")"))
  expect_equal(cell("maxfu"), "3.0")
  # Kaplan-Meier at 2.5: S = (1 - 1/3)(1 - 1/2) = 1/3, with survfit's log limits
  fit <- survival::survfit(survival::Surv(time, ev) ~ 1, a)
  s <- summary(fit, times = 2.5, extend = TRUE)
  expect_equal(s$surv, 1 / 3)
  expect_equal(cell("surv", digits = 2), "0.33")
  expect_equal(cell("surv (ci)", digits = 2), paste0("0.33 (", style_number(s$lower, 2), ", ", style_number(s$upper, 2), ")"))
  expect_equal(cell("cuminc", digits = 2), "0.67")
  expect_equal(cell("cuminc (ci)", digits = 2), paste0("0.67 (", style_number(1 - s$upper, 2), ", ", style_number(1 - s$lower, 2), ")"))
  # without a time point, the value at the last observed time
  expect_equal(cell("surv", digits = 2, timepoint = NULL), style_number(summary(fit, times = 3, extend = TRUE)$surv, 2))
  # median survival: S drops to 1/3 at 2, so the median is 2
  q <- quantile(fit, 0.5)
  expect_equal(cell("medsurv"), unname(style_number(q$quantile, 1)))
  # the upper limit is not reached on three observations
  expect_true(is.na(q$upper))
  expect_equal(cell("medsurv (ci)"), paste0(style_number(q$quantile, 1), " (", style_number(q$lower, 1), ", --)"), ignore_attr = TRUE)
  # reverse Kaplan-Meier: the one censoring at 3 is the event
  rq <- quantile(survival::survfit(survival::Surv(time, 1 - ev) ~ 1, a), c(0.5, 0.25, 0.75))
  expect_equal(cell("medfu"), style_number(rq$quantile[[1]], 1))
  expect_equal(cell("medfu (iqr)"), paste0(style_number(rq$quantile[[1]], 1), " (", style_number(rq$quantile[[2]], 1), ", ", style_number(rq$quantile[[3]], 1), ")"))
  res <- rift_event_time_cell(g, "surv (ci)", 2, 0.95, 1000, TRUE, ", ", 2.5, NULL, FALSE)
  expect_equal(res$cell, paste0("33.33% (", style_number(s$lower, 2, scale = 100), ", ", style_number(s$upper, 2, scale = 100), ")"))
  expect_equal(res$stats[c("events", "time", "N", "estimate", "timepoint")], list(events = 2, time = 6, N = 3L, estimate = 1 / 3, timepoint = 2.5))
  expect_error(rift_event_time_cell(g, "surv", 2, 0.95, 1000, FALSE, ", ", 2.5, "x", FALSE), "competing events")
})

test_that("competing events read the Aalen-Johansen state", {
  skip_if_not_installed("survival")
  set.seed(2)
  t2 <- trial
  t2$cr <- factor(ifelse(t2$death == 0, "censor", ifelse(runif(nrow(t2)) < 0.5, "cancer", "other")), levels = c("censor", "cancer", "other"))
  g <- t2
  g$.time <- g$ttdeath
  g$.event_compete <- g$cr
  g$.event <- as.numeric(g$cr == "cancer")
  fit <- survival::survfit(survival::Surv(ttdeath, cr) ~ 1, t2)
  s <- summary(fit, times = 12, extend = TRUE)
  j <- match("cancer", s$states)
  res <- rift_event_time_cell(g, "cuminc (ci)", 2, 0.95, 1000, FALSE, ", ", 12, "cancer", FALSE)
  expect_equal(res$stats$estimate, unname(s$pstate[, j]))
  expect_equal(res$cell, paste0(style_number(s$pstate[, j], 2), " (", style_number(s$lower[, j], 2), ", ", style_number(s$upper[, j], 2), ")"))
  expect_warning(m <- rift_event_time_cell(g, "medsurv", 2, 0.95, 1000, FALSE, ", ", 12, "cancer", FALSE), "competing events")
  expect_equal(m$stats$estimate, unname(quantile(survival::survfit(survival::Surv(ttdeath, cr == "cancer") ~ 1, t2), 0.5)$quantile))
})
