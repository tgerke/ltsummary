test_that("rift_design() fills rifttable's defaults and classifies the types", {
  d <- rift_design(data.frame(type = c("Outcomes", "hr_joint", "blank", NA, "RD"), stringsAsFactors = FALSE) |>
    transform(exposure = "trt", outcome = "response", time = "ttdeath", event = "death",
              effect_modifier = "grade", stratum = "I"), trial)
  expect_equal(d$type, c("outcomes", "hr_joint", "", "", "rd"))
  expect_equal(d$label, c("Outcomes", "hr_joint", "blank", "", "RD"))
  expect_equal(d$display, c("Outcomes", "hr_joint", "blank", "", "RD"))
  expect_equal(d$base_type, c("outcomes", "hr", "", "", "rd"))
  expect_equal(d$joint, c(FALSE, TRUE, FALSE, FALSE, FALSE))
  expect_equal(d$family, c("binary", "cox", NA, NA, "binary_model"))
  expect_equal(d$confounders, rep("", 5))
  expect_equal(d$na_rm, rep(FALSE, 5))
  expect_true(all(is.na(d$digits)) && all(is.na(d$nmin)) && all(is.na(d$ci)) && all(is.na(d$to)))
  expect_equal(d$stratum, as.list(rep("I", 5)))
  expect_equal(d$arguments, rep(list(list()), 5))
  expect_true(all(is.na(d$trend)) && all(is.na(d$time2)) && all(is.na(d$weights)))
  expect_equal(rift_family(c("mean", "survdiff", "diff", "nope")), c("continuous", "survdiff", "continuous_model", NA))
  expect_equal(rift_digit_family(c("rr")), "ratio")
  expect_equal(vapply(c("risk", "rate", "time", "events", "mean", "medsurv", "rd", "survdiff", "irrrob"), rift_digit_family, character(1), USE.NAMES = FALSE),
               c("risk", "rate", "time", "count", "diff", "diff", "risk", "risk", "ratio"))
})

test_that("labels give indentation and emphasis", {
  p <- rift_label_parts(c("Plain", "  Indented", "**Bold**", "*Italic* text", "_Whole_", "**Joint model**, adj.", "a_b_c"))
  expect_equal(p$display, c("Plain", "Indented", "Bold", "Italic text", "Whole", "Joint model, adj.", "a_b_c"))
  expect_equal(p$indent, c(FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE))
  expect_equal(p$bold, c(FALSE, FALSE, TRUE, FALSE, FALSE, TRUE, FALSE))
  expect_equal(p$italic, c(FALSE, FALSE, FALSE, TRUE, TRUE, FALSE, FALSE))
})

test_that("the stratum and arguments columns are normalised", {
  d <- data.frame(type = "outcomes", outcome = "response", stringsAsFactors = FALSE)[rep(1, 5), ]
  d$stratum <- list(NULL, "", NA, "I", c("I", "II"))
  d$arguments <- list(NULL, NA, list(timepoint = 1), list(), list(approach = "glm"))
  n <- rift_design(d, trial)
  expect_equal(n$stratum, list(NULL, NULL, NA, "I", c("I", "II")))
  expect_equal(n$arguments, list(list(), list(), list(timepoint = 1), list(), list(approach = "glm")))
  d2 <- d[1:3, ]
  d2$stratum <- c("", "I", NA)
  d2$arguments <- NA
  n2 <- rift_design(d2, trial)
  expect_equal(n2$stratum, list(NULL, "I", NA_character_))
  expect_equal(n2$arguments, rep(list(list()), 3))
  # rifttable 0.7.3: the timepoint column wins, its missing values fall back
  # to `arguments`, and `strata` is read only when there is no `stratum`
  d5 <- d[1:4, ]
  d5$timepoint <- c(2, NA, NA, 3)
  d5$arguments <- list(list(timepoint = 1), list(timepoint = 1), NULL, list(approach = "glm"))
  n5 <- rift_design(d5, trial)
  expect_equal(n5$arguments, list(list(timepoint = 2), list(timepoint = 1), list(), list(approach = "glm", timepoint = 3)))
  d5$timepoint <- "one"
  expect_error(rift_design(d5, trial), "`timepoint` column of `design` must be numeric")
  d6 <- d[1:3, ]
  d6$strata <- c("II", "III", NA)
  d6$stratum <- NULL
  expect_equal(rift_design(d6, trial)$stratum, list("II", "III", NA_character_))
  d6$stratum <- "I"
  expect_equal(rift_design(d6, trial)$stratum, list("I", "I", "I"))
  d3 <- d[1:2, ]
  d3$arguments <- list(list(1), list(a = 1))
  expect_error(rift_design(d3, trial), "named list")
  d4 <- d[1:2, ]
  d4$arguments <- c("a", "b")
  expect_error(rift_design(d4, trial), "list column")
  expect_equal(rift_argument(list(timepoint = 2), "timepoint", numeric = TRUE), 2)
  expect_equal(rift_argument(list(), "timepoint", default = 5), 5)
  expect_error(rift_argument(list(timepoint = "a"), "timepoint", numeric = TRUE), "`timepoint`")
  expect_error(rift_argument(list(robust = 1), "robust", logical = TRUE), "`robust`")
  expect_error(rift_argument(list(approach = "x"), "approach", choices = c("a", "b")), "`arguments\\$approach`")
  expect_equal(rift_parse_at("death_cr@cancer"), list(variable = "death_cr", level = "cancer"))
  expect_equal(rift_parse_at("death"), list(variable = "death", level = NULL))
  expect_equal(rift_parse_at(NA), list(variable = NA, level = NULL))
})

test_that("the design is validated against the data and the version's scope", {
  base <- function(...) data.frame(type = "outcomes", outcome = "response", exposure = "trt", ..., stringsAsFactors = FALSE)
  expect_error(rift_design(data.frame(type = "outcomes")[0, , drop = FALSE], trial), "at least one row")
  expect_error(rift_design(data.frame(label = "x"), trial), "`type` column")
  expect_error(rift_design(data.frame(type = "risk ratio"), trial), "Unknown `type`")
  expect_error(rift_design(data.frame(type = "mean_joint", outcome = "age"), trial), "\"_joint\" suffix")
  expect_error(rift_design(base(weights = "age"), trial), "`weights`")
  expect_error(rift_design(base(weight = "age"), trial), "`weights`")
  expect_error(rift_design(base(type2 = "risk"), trial), "`type2`")
  expect_error(rift_design(base(ci = 95), trial), "`ci` column")
  expect_error(rift_design(base(digits = 1.5), trial), "`digits` column")
  expect_error(rift_design(base(nmin = -1), trial), "`nmin` column")
  expect_error(rift_design(base(digits = "two"), trial), "must be numeric")
  expect_error(rift_design(data.frame(type = "outcomes", exposure = "trt"), trial), "needs the `outcome` column")
  expect_error(rift_design(data.frame(type = "hr", exposure = "trt", time = "ttdeath"), trial), "needs the `event` column")
  expect_error(rift_design(data.frame(type = "outcomes", outcome = "resp", exposure = "trt"), trial), "\"resp\" is not a column")
  expect_error(rift_design(data.frame(type = "hr", exposure = "trt", time = "ttdeath", event = "died@x"), trial), "\"died\" is not a column")
  expect_error(rift_design(base(trend = "grade"), trial), "`trend` variable \"grade\" must be numeric")
  expect_error(rift_design(data.frame(type = "rr_joint", outcome = "response", exposure = "trt"), trial), "joint model needs")
  expect_error(rift_design(data.frame(type = "survdiff", exposure = "trt", time = "ttdeath", event = "death"), trial), "time point")
  d <- data.frame(type = "surv", exposure = "trt", time = "age", time2 = "ttdeath", event = "death_cr@cancer", stringsAsFactors = FALSE)
  t2 <- trial
  t2$death_cr <- factor("censor")
  expect_error(rift_design(d, t2), "clustered observations")
  # total needs no outcome, a descriptive row needs no exposure
  expect_equal(rift_design(data.frame(type = "total"), trial)$family, "continuous")
  expect_equal(rift_design(data.frame(type = "mean", outcome = "age"), trial)$exposure, NA_character_)
})

test_that("rift_prepare() subsets by stratum, builds the joint factor and the standard columns", {
  d <- trial
  d$.exposure <- factor(d$trt)
  design <- data.frame(type = c("outcomes", "outcomes", "outcomes", "hr_joint", "outcomes", "events", "events"),
                       outcome = c("response", "response", "response", NA, "response", NA, NA),
                       time = c(NA, NA, NA, "ttdeath", NA, "ttdeath", "ttdeath"),
                       event = c(NA, NA, NA, "death", NA, "death", "death"),
                       effect_modifier = "grade", exposure = "trt", stringsAsFactors = FALSE)
  design$stratum <- list("I", NA, c("I", "II"), "II", NULL, NULL, NULL)
  design$na_rm <- c(FALSE, FALSE, FALSE, FALSE, TRUE, FALSE, FALSE)
  design$time2 <- c(NA, NA, NA, NA, NA, NA, "age")
  nd <- rift_design(design, d)
  p1 <- rift_prepare(d, rift_row(nd, 1))
  expect_equal(nrow(p1), sum(trial$grade == "I"))
  expect_equal(p1$.outcome, trial$response[trial$grade == "I"], ignore_attr = TRUE)
  dm <- d
  dm$grade[1:4] <- NA
  expect_equal(nrow(rift_prepare(dm, rift_row(nd, 2))), 4L)
  expect_equal(nrow(rift_prepare(d, rift_row(nd, 3))), sum(trial$grade %in% c("I", "II")))
  # the joint factor: grade-major levels, the reference is I:Drug A
  p4 <- rift_prepare(d, rift_row(nd, 4))
  expect_equal(levels(p4$.exposure), as.vector(t(outer(c("I", "II", "III"), c("Drug A", "Drug B"), paste, sep = "\r"))))
  expect_equal(attr(p4, "joint"), paste("II", c("Drug A", "Drug B"), sep = "\r"))
  expect_equal(as.character(p4$.exposure)[1], paste(trial$grade[1], trial$trt[1], sep = "\r"))
  expect_equal(p4$.event, trial$death, ignore_attr = TRUE)
  expect_equal(p4$.time, trial$ttdeath, ignore_attr = TRUE)
  # na_rm drops the missing outcomes; the stratum row with NULL keeps all rows
  expect_equal(nrow(rift_prepare(d, rift_row(nd, 5))), sum(!is.na(trial$response)))
  expect_equal(nrow(rift_prepare(d, rift_row(nd, 6))), nrow(trial))
  # time2: entry and exit times
  p7 <- rift_prepare(d, rift_row(nd, 7))
  expect_equal(p7$.time, trial$age - trial$ttdeath, ignore_attr = TRUE)
  expect_equal(p7$.time_orig, trial$ttdeath, ignore_attr = TRUE)
  expect_equal(p7$.time2, trial$age, ignore_attr = TRUE)
  expect_true(attr(p7, "time2"))
  # the trend replaces the exposure
  nd_t <- rift_design(data.frame(type = "diff", outcome = "marker", exposure = "trt", trend = "age", stringsAsFactors = FALSE), d)
  pt <- rift_prepare(d, rift_row(nd_t, 1), is_trend = TRUE)
  expect_equal(pt$.exposure, trial$age, ignore_attr = TRUE)
  expect_warning(rift_prepare(d, rift_row(rift_design(transform(design[1, ], stratum = "IV"), d), 1)), "is empty")
  expect_error(rift_prepare(d, rift_row(rift_design(transform(design[4, ], stratum = "IV"), d), 1)), "not a level")
  bad <- rift_design(design[4, ], d)
  bad$stratum <- list(c("I", "II"))
  expect_error(rift_prepare(d, rift_row(bad, 1)), "single, non-missing `stratum`")
})

test_that("competing events and the outcome coding are checked", {
  d <- trial
  d$.exposure <- factor(d$trt)
  set.seed(1)
  d$death_cr <- factor(ifelse(d$death == 0, "censor", ifelse(runif(nrow(d)) < 0.5, "cancer", "other")), levels = c("censor", "cancer", "other"))
  row <- function(...) rift_row(rift_design(data.frame(..., exposure = "trt", stringsAsFactors = FALSE), d), 1)
  p <- rift_prepare(d, row(type = "cuminc", time = "ttdeath", event = "death_cr@cancer"))
  expect_equal(attr(p, "event_type"), "cancer")
  expect_equal(p$.event_compete, d$death_cr)
  expect_equal(p$.event, as.numeric(d$death_cr == "cancer"))
  expect_error(rift_prepare(d, row(type = "cuminc", time = "ttdeath", event = "death_cr@lost")), "not a level")
  expect_error(rift_prepare(d, row(type = "cuminc", time = "ttdeath", event = "death_cr@censor")), "censoring code")
  expect_error(rift_prepare(d, row(type = "cuminc", time = "ttdeath", event = "death@1")), "must be a factor")
  expect_error(rift_prepare(d, row(type = "cuminc", time = "ttdeath", event = "death_cr")), "competing events are requested")
  expect_error(rift_prepare(d, row(type = "cuminc", time = "ttdeath", event = "age")), "coded 0/1")
  expect_error(rift_prepare(d, row(type = "cuminc", time = "trt", event = "death")), "must be numeric")
  expect_error(rift_prepare(d, row(type = "risk", outcome = "age")), "coded 0/1")
  expect_error(rift_prepare(d, row(type = "mean", outcome = "grade")), "must be numeric")
  dl <- d
  dl$response <- dl$response == 1
  expect_equal(rift_prepare(dl, row(type = "risk", outcome = "response"))$.outcome, as.numeric(dl$response))
})

test_that("rift_counts() counts what nmin compares with", {
  df <- data.frame(.exposure = factor(c("a", "a", "b", "b", "b")), .outcome = c(1, 0, 1, 1, NA), .event = c(0, 1, 1, NA, 0))
  expect_equal(rift_counts(df, "total"), c(a = 2L, b = 3L))
  expect_equal(rift_counts(df, "binary"), c(a = 1L, b = 2L))
  expect_equal(rift_counts(df, "event"), c(a = 1L, b = 1L))
  expect_equal(vapply(c("binary", "binary_model", "event_time", "cox", "survdiff", "continuous", "continuous_model"), rift_suppress_family, character(1), USE.NAMES = FALSE),
               c("binary", "binary", "event", "event", "event", "total", "total"))
  expect_equal(levels(rift_exposure_factor(c("b", "a"), "x")), c("a", "b"))
  expect_equal(levels(rift_exposure_factor(c(TRUE, TRUE), "x", all_levels = TRUE)), c("FALSE", "TRUE"))
  expect_equal(levels(rift_exposure_factor(factor("a", levels = c("a", "b")), "x")), "a")
  expect_equal(levels(rift_exposure_factor(factor("a", levels = c("a", "b")), "x", all_levels = TRUE)), c("a", "b"))
})
