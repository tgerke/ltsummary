# Oracle tests: the cells of tbl_rift() must match rifttable's on the designs
# of its own articles, with one documented exception (rounding ties). Numbers
# are printed without a big mark because rifttable prints none.

skip_on_cran()
skip_if_not_installed("rifttable", "0.7.3")
skip_if_not_installed("risks", "0.4.3")
skip_if_not_installed("survival")

withr::local_options(ltsummary.big.mark = "")
data(cancer, package = "survival")
cancer$sex <- factor(cancer$sex, levels = 1:2, labels = c("Male", "Female"))
cancer$time <- cancer$time / 365.25
cancer$status <- cancer$status - 1

expect_rift_parity <- function(design, data, ..., skip_rows = character()) {
  mine <- as.data.frame(suppressMessages(tbl_rift(design, data, ...)), col_labels = FALSE)
  mine <- mine[, setdiff(names(mine), c("variable", "var_label", "row_type", "type")), drop = FALSE]
  theirs <- as.data.frame(rifttable::rifttable(design, data, ...))
  expect_equal(dim(mine), dim(theirs))
  for (j in seq_len(ncol(mine))[-1]) mine[[j]][is.na(mine[[j]])] <- ""
  keep <- !trimws(theirs[[1]]) %in% skip_rows
  expect_equal(unname(as.list(mine[keep, -1])), unname(as.list(theirs[keep, -1])))
}

test_that("binary outcomes match rifttable", {
  design <- data.frame(label = c("Outcomes", "Total", "Outcomes/Total", "Risk", "Risk (CI)", "Outcomes (Risk)",
                                 "Outcomes/Total (Risk)", "RR", "RD"), stringsAsFactors = FALSE)
  design$type <- design$label
  design$exposure <- "sex"
  design$outcome <- "status"
  expect_rift_parity(design, cancer)
  design2 <- data.frame(label = c("Outcomes/Total (Risk)", "RR robpoisson", "RR glm_startp", "RD", "OR", "Risk nmin"),
                        type = c("outcomes/total (risk)", "rr", "rr", "rd", "or", "risk"), stringsAsFactors = FALSE)
  design2$arguments <- list(NULL, list(approach = "robpoisson"), list(approach = "glm_startp"), NULL, NULL, NULL)
  design2$nmin <- c(NA, NA, NA, NA, NA, 200)
  design2$exposure <- "ph.ecog_factor"
  design2$outcome <- "status"
  design2$confounders <- c("", "+ age", "+ age", "+ age", "+ age", "")
  cancer3 <- cancer[!is.na(cancer$ph.ecog) & cancer$ph.ecog < 3, ]
  cancer3$ph.ecog_factor <- factor(cancer3$ph.ecog)
  expect_rift_parity(design2, cancer3, risk_percent = TRUE)
})

test_that("survival outcomes with strata, confounders and joint models match rifttable", {
  design <- data.frame(
    label = c("**Overall**", "  Events", "  Person-years", "  Rate/1000 py (95% CI)", "  Unadjusted HR (95% CI)",
              "  Age-adjusted HR (95% CI)", "", "**Stratified models**", "*ECOG PS1* (events/N)", "  Unadjusted",
              "  Age-adjusted", "*ECOG PS2* (events/N)", "  Unadjusted", "  Age-adjusted", "", "**Joint model**, age-adj.",
              "  ECOG PS1", "  ECOG PS2"),
    confounders = c("", "", "", "", "", "+ age", "", "", "", "", "+ age", "", "", "+ age", "", "", "+ age", "+ age"),
    type = c("blank", "events", "time", "rate (ci)", "hr", "hr", "blank", "", "events/total", "hr", "hr", "events/total",
             "hr", "hr", "", "", "hr_joint", "hr_joint"),
    stringsAsFactors = FALSE
  )
  design$stratum <- list(NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, 1, 1, 2, 2, 2, NULL, NULL, 1, 2)
  design$exposure <- "sex"
  design$event <- "status"
  design$time <- "time"
  design$effect_modifier <- "ph.ecog"
  expect_rift_parity(design, cancer[cancer$ph.ecog %in% 1:2, ])
})

test_that("every survival estimator matches rifttable", {
  design <- data.frame(
    label = c("Observations", "Events", "Events/Total", "Events/Time", "Person-time", "Max follow-up", "Median follow-up",
              "Median follow-up (IQR)", "Rate", "Rate (CI)", "Events/Time (Rate)", "Survival", "Survival (CI)", "Cuminc",
              "Cuminc (CI)", "Median survival", "Median survival (CI)", "Survival difference", "Survival ratio",
              "Cuminc difference", "Cuminc ratio", "HR"),
    type = c("total", "events", "events/total", "events/time", "time", "maxfu", "medfu", "medfu (iqr)", "rate", "rate (ci)",
             "events/time (rate)", "surv", "surv (ci)", "cuminc", "cuminc (ci)", "medsurv", "medsurv (ci)", "survdiff",
             "survratio", "cumincdiff", "cumincratio", "hr"),
    stringsAsFactors = FALSE
  )
  design$time <- "time"
  design$event <- "status"
  design$exposure <- "sex"
  design$arguments <- rep(list(list(timepoint = 1)), nrow(design))
  expect_rift_parity(design, cancer, overall = TRUE)
})

test_that("the timepoint column and the strata spelling match rifttable", {
  design <- data.frame(
    label = c("Survival at 1", "Survival at 2, from arguments", "Survival at the end", "Survival difference"),
    type = c("surv (ci)", "surv (ci)", "surv (ci)", "survdiff"),
    timepoint = c(1, NA, NA, 1),
    time = "time", event = "status", exposure = "sex", stringsAsFactors = FALSE
  )
  design$arguments <- list(list(timepoint = 2), list(timepoint = 2), NULL, NULL)
  expect_rift_parity(design, cancer)
  design2 <- data.frame(label = c("Events", "HR"), type = c("events", "hr"), time = "time", event = "status",
                        exposure = "sex", effect_modifier = "ph.ecog", stringsAsFactors = FALSE)
  design2$strata <- list(1, NULL)
  expect_rift_parity(design2, cancer[!is.na(cancer$ph.ecog), ])
  design2$stratum <- list(2, 1)
  expect_rift_parity(design2, cancer[!is.na(cancer$ph.ecog), ])
})

test_that("continuous outcomes with a trend match rifttable", {
  cancer3 <- cancer[!is.na(cancer$ph.ecog) & cancer$ph.ecog < 3, ]
  cancer3$ph.ecog_factor <- factor(cancer3$ph.ecog)
  design <- data.frame(
    label = c("Marginal mean (95% CI)", "  Male", "  Female", "", "Stratified model", "  Male", "  Female", "",
              "Joint model", "  Male", "  Female"),
    type = c("mean (ci)", "mean", "mean", "", "", "diff", "diff", "", "", "diff_joint", "diff_joint"),
    digits = c(1, NA, NA, NA, NA, 1, 1, NA, NA, NA, NA), stringsAsFactors = FALSE
  )
  design$stratum <- list(NULL, "Male", "Female", NULL, NULL, "Male", "Female", NULL, NULL, "Male", "Female")
  design$exposure <- "ph.ecog_factor"
  design$trend <- "ph.ecog"
  design$outcome <- "age"
  design$effect_modifier <- "sex"
  expect_rift_parity(design, cancer3)
  design2 <- data.frame(
    label = c("Observations", "Sum", "Range", "Mean", "Mean (95% CI)", "Mean (SD)", "Geometric mean", "Median",
              "Median (IQR)", "Mean difference", "Fold", "Fold rob", "Fold log", "IRR"),
    type = c("total", "sum", "range", "mean", "mean (ci)", "mean (sd)", "geomean", "median", "median (iqr)", "diff",
             "fold", "irrrob", "foldlog", "irr"),
    stringsAsFactors = FALSE
  )
  design2$exposure <- "ph.ecog_factor"
  design2$outcome <- "age"
  # a quartile of 60.25 rounds half away from zero here and to even in rifttable
  expect_rift_parity(design2, cancer3, diff_digits = 1, ratio_digits = 3, overall = TRUE, skip_rows = "Median (IQR)")
})
