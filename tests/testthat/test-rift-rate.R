# trial: 93 deaths over 3941.58 person-months
d <- sum(trial$death)
pt <- sum(trial$ttdeath)
z <- qnorm(0.975)

test_that("rift_rate() reports the rate per factor person-time with normal-log limits", {
  r <- rift_rate(trial, "death", "ttdeath")
  expect_equal(names(r), c("events", "time", "estimate", "conf.low", "conf.high", "method"))
  expect_equal(r$events, d)
  expect_equal(r$time, pt)
  expect_equal(r$estimate, d / pt * 1000)
  expect_equal(r$conf.low, exp(log(d / pt) - z / sqrt(d)) * 1000)
  expect_equal(r$conf.high, exp(log(d / pt) + z / sqrt(d)) * 1000)
  expect_equal(r$method, "Incidence rate (normal-log)")
  n <- rift_rate(trial, "death", "ttdeath", factor = 100, conf.level = 0.9, conf.type = "normal")
  expect_equal(n$estimate, d / pt * 100)
  expect_equal(n$conf.low, (d / pt - qnorm(0.95) * sqrt(d) / pt) * 100)
  e <- rift_rate(trial, "death", "ttdeath", conf.type = "exact")
  ci <- poisson.test(d, pt)$conf.int
  expect_equal(c(e$conf.low, e$conf.high), as.numeric(ci) * 1000)
  # the exact interval needs a whole-number count
  dh <- trial
  dh$death <- dh$death / 2
  expect_true(is.na(rift_rate(dh, "death", "ttdeath", conf.type = "exact")$conf.low))
})

test_that("missing values are dropped with na.rm, logical events count, and inputs are checked", {
  dm <- trial
  dm$death[1:3] <- NA
  dm$ttdeath[4] <- NA
  r <- rift_rate(dm, "death", "ttdeath")
  keep <- !is.na(dm$death) & !is.na(dm$ttdeath)
  expect_equal(r$events, sum(dm$death[keep]))
  expect_equal(r$time, sum(dm$ttdeath[keep]))
  expect_true(is.na(rift_rate(dm, "death", "ttdeath", na.rm = FALSE)$estimate))
  dl <- trial
  dl$death <- dl$death == 1
  expect_equal(rift_rate(dl, "death", "ttdeath")$estimate, d / pt * 1000)
  expect_error(rift_rate(trial, "death", "months"), "months")
  expect_error(rift_rate(trial, "trt", "ttdeath"), "numeric or logical")
  expect_error(rift_rate(trial, "death", "ttdeath", factor = -1), "`factor`")
  expect_error(rift_rate(trial, "death", "ttdeath", conf.type = "byar"), "`conf.type`")
  expect_error(rift_rate(trial, "death", "ttdeath", conf.level = 1), "`conf.level`")
})

test_that("the rate and its limits match cardx", {
  skip_if_not_installed("cardx")
  skip_if_not(exists("ard_incidence_rate", asNamespace("cardx")))
  ard <- as.data.frame(cardx::ard_incidence_rate(trial, time = ttdeath, count = death, n_person_time = 1000, conf.type = "normal-log"))
  value <- function(name) ard$stat[ard$stat_name == name][[1]]
  r <- rift_rate(trial, "death", "ttdeath")
  expect_equal(r$estimate, value("estimate"))
  expect_equal(r$conf.low, value("conf.low"))
  expect_equal(r$conf.high, value("conf.high"))
  ardn <- as.data.frame(cardx::ard_incidence_rate(trial, time = ttdeath, count = death, n_person_time = 1000, conf.type = "normal"))
  rn <- rift_rate(trial, "death", "ttdeath", conf.type = "normal")
  expect_equal(rn$conf.low, ardn$stat[ardn$stat_name == "conf.low"][[1]])
})

test_that("rift_rate() works as a stat_fns function", {
  x <- trial |>
    tbl_custom_summary(
      include = grade,
      stat_fns = ~ function(data, ...) rift_rate(data, "death", "ttdeath", factor = 100),
      statistic = ~ "{estimate} ({conf.low}, {conf.high})",
      digits = ~ 1
    )
  g1 <- rift_rate(trial[trial$grade == "I", ], "death", "ttdeath", factor = 100)
  expect_equal(x$table_body$stat_0[2], paste0(style_number(g1$estimate, 1), " (", style_number(g1$conf.low, 1), ", ", style_number(g1$conf.high, 1), ")"))
})
