design_bin <- data.frame(
  label = c("**Response**", "  Responders/N (risk)", "  Risk ratio (95% CI)", "  Risk difference (95% CI)", "",
            "Age, mean (SD)"),
  type = c("", "outcomes/total (risk)", "rr", "rd", "", "mean (sd)"),
  outcome = c(NA, "response", "response", "response", NA, "age"),
  stringsAsFactors = FALSE
)
design_bin$exposure <- "trt"
design_bin$na_rm <- TRUE
resp <- trial[!is.na(trial$response), ]
k_a <- sum(resp$response[resp$trt == "Drug A"])
n_a <- sum(resp$trt == "Drug A")
rr <- rift_risk_ratio(trial, "response", "trt")
rd <- rift_risk_difference(trial, "response", "trt")
fmt_ci <- function(res, digits = 2, to = ", ", scale = 1, suffix = "") {
  paste0(style_number(res$estimate, digits, scale = scale), suffix, " (", style_number(res$conf.low, digits, scale = scale), to,
         style_number(res$conf.high, digits, scale = scale), ")")
}

test_that("tbl_rift() builds one row per design row and one column per exposure level", {
  x <- tbl_rift(design_bin, trial)
  b <- x$table_body
  expect_s3_class(x, c("tbl_rift", "ltsummary"))
  expect_equal(names(b), c("variable", "var_label", "row_type", "label", "type", "stat_1", "stat_2"))
  expect_equal(b$variable, c("Response", "Responders/N (risk)", "Risk ratio (95% CI)", "Risk difference (95% CI)", "row_5", "Age, mean (SD)"))
  expect_equal(b$row_type, c("label", "level", "level", "level", "label", "label"))
  expect_equal(b$label, c("Response", "Responders/N (risk)", "Risk ratio (95% CI)", "Risk difference (95% CI)", "", "Age, mean (SD)"))
  expect_equal(b$type, design_bin$type)
  expect_true(all(is.na(c(b$stat_1[c(1, 5)], b$stat_2[c(1, 5)]))))
  expect_equal(b$stat_1[2], paste0(k_a, "/", n_a, " (", style_number(k_a / n_a, 2), ")"))
  expect_equal(b$stat_1[3:4], c("1 (reference)", "0 (reference)"))
  expect_equal(b$stat_2[3], fmt_ci(rr))
  expect_equal(b$stat_2[4], fmt_ci(rd))
  age_b <- trial$age[trial$trt == "Drug B" & !is.na(trial$age)]
  expect_equal(b$stat_2[6], paste0(style_number(mean(age_b), 2), " (", style_number(sd(age_b), 2), ")"))
  h <- x$table_styling$header
  expect_equal(h$label[!h$hide], c("**Chemotherapy Treatment**", "**Drug A**", "**Drug B**"))
  expect_equal(h$modify_stat_level[h$column %in% c("stat_1", "stat_2")], c("Drug A", "Drug B"))
  expect_equal(h$modify_stat_n[h$column %in% c("stat_1", "stat_2")], as.numeric(table(trial$trt)))
  expect_equal(unique(h$modify_stat_N), 200)
  expect_equal(x$df_by$by_chr, c("Drug A", "Drug B"))
  expect_equal(x$inputs$exposure, "trt")
  expect_equal(x$inputs$conf.level, 0.95)
  expect_equal(names(x$call_list), "tbl_rift")
  stats <- x$stats$tbl_rift
  expect_equal(unlist(stats$stat[stats$variable == "Risk ratio (95% CI)" & stats$column == "stat_2" & stats$stat_name == "estimate"]), rr$estimate)
  expect_equal(stats$stat_fmt[stats$variable == "Responders/N (risk)" & stats$column == "stat_1" & stats$stat_name == "n"], as.character(k_a))
  expect_equal(unique(stats$group_level[stats$column == "stat_2"]), "Drug B")
  spec <- format(as_lt(x), assets = FALSE)
  expect_match(spec, '"type": "indent",\\s+"rows": \\[2, 3, 4\\]')
  expect_match(spec, '"rows": \\[1\\],\\s+"css": "font-weight:bold"')
  expect_snapshot(snap_body(x))
  expect_snapshot(snap_lt(x))
})

test_that("the overall column, exposure levels and the unstratified table", {
  x <- tbl_rift(design_bin, trial, overall = TRUE)
  expect_equal(names(x$table_body)[6:8], c("stat_0", "stat_1", "stat_2"))
  k <- sum(resp$response)
  expect_equal(x$table_body$stat_0[2], paste0(k, "/", nrow(resp), " (", style_number(k / nrow(resp), 2), ")"))
  expect_true(all(is.na(x$table_body$stat_0[3:4])))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "stat_0"], "**Overall**")
  expect_equal(h$modify_stat_n[h$column == "stat_0"], 200)
  y <- add_overall(tbl_rift(design_bin, trial))
  expect_equal(y$table_body$stat_0, x$table_body$stat_0)
  expect_equal(names(y$call_list), c("tbl_rift", "add_overall"))
  yl <- add_overall(tbl_rift(design_bin, trial), last = TRUE, col_label = "**All**, N = {N}")
  expect_equal(names(yl$table_body)[6:8], c("stat_1", "stat_2", "stat_0"))
  expect_equal(yl$table_styling$header$label[yl$table_styling$header$column == "stat_0"], "**All**, N = 200")
  expect_message(add_overall(y), "already has an overall column")
  # a missing exposure is its own column, shown or dropped
  d <- trial
  d$trt[1:5] <- NA
  xn <- tbl_rift(design_bin, d)
  expect_equal(xn$table_styling$header$label[xn$table_styling$header$column == "stat_3"], "**NA**")
  expect_equal(xn$table_body$stat_3[2], paste0(sum(d$response[1:5], na.rm = TRUE), "/", sum(!is.na(d$response[1:5])), " (", style_number(mean(d$response[1:5], na.rm = TRUE), 2), ")"))
  expect_true(all(is.na(xn$table_body$stat_3[3:4])))
  expect_equal(xn$df_by$n, c(as.numeric(table(d$trt)), 5))
  xna <- tbl_rift(design_bin, d, exposure_levels = "nona")
  expect_equal(names(xna$table_body)[6:7], c("stat_1", "stat_2"))
  expect_equal(xna$table_body$stat_2[3], fmt_ci(rift_risk_ratio(d[!is.na(d$trt), ], "response", "trt")))
  d$trt <- factor(d$trt, levels = c("Drug A", "Drug B", "Drug C"))
  xall <- tbl_rift(design_bin, d, exposure_levels = "all")
  expect_equal(xall$table_styling$header$label[grepl("^stat_", xall$table_styling$header$column)], c("**Drug A**", "**Drug B**", "**Drug C**", "**NA**"))
  expect_equal(xall$table_body$stat_3[2], "0/0 (--)")
  expect_equal(xall$table_body$stat_3[3], "--")
  # no exposure: a single overall column, comparative rows blank
  du <- design_bin[2:4, ]
  du$exposure <- NULL
  xu <- tbl_rift(du, trial)
  expect_equal(names(xu$table_body)[6], "stat_0")
  expect_equal(xu$table_styling$header$label[!xu$table_styling$header$hide], c("**Summary**", "**Overall**"))
  expect_equal(xu$table_body$stat_0[1], x$table_body$stat_0[2])
  expect_true(all(is.na(xu$table_body$stat_0[2:3])))
  expect_message(add_overall(xu), "no `exposure`")
})

test_that("the formatting arguments and the design's per-row overrides apply", {
  d3 <- design_bin[2:4, ]
  d3$digits <- c(NA, 3, NA)
  d3$ci <- c(NA, NA, 0.9)
  d3$to <- c(NA, " to ", NA)
  x <- tbl_rift(d3, trial, risk_percent = TRUE, reference = "(ref.)", conf.level = 0.8)
  b <- x$table_body
  expect_equal(b$stat_1[1], paste0(k_a, "/", n_a, " (", style_number(k_a / n_a, 0, scale = 100), "%)"))
  expect_equal(b$stat_2[2], fmt_ci(rift_risk_ratio(trial, "response", "trt", conf.level = 0.8), 3, " to "))
  expect_equal(b$stat_2[3], fmt_ci(rift_risk_difference(trial, "response", "trt", conf.level = 0.9), 0, ", ", scale = 100, suffix = "%"))
  expect_equal(b$stat_1[2:3], c("1 (ref.)", "0 (ref.)"))
  expect_equal(x$inputs$risk_digits, 0)
  # large ratios lose decimals unless told otherwise
  dr <- data.frame(type = "or", outcome = "death", exposure = "grade", stringsAsFactors = FALSE)
  or <- suppressMessages(glm(death ~ grade, trial, family = binomial))
  ci <- suppressMessages(confint(or))
  xr <- tbl_rift(dr, trial)
  fmt_or <- function(row, digits) paste0(style_number(exp(coef(or)[[row]]), digits[1]), " (", style_number(exp(ci[row, 1]), digits[2]), ", ", style_number(exp(ci[row, 2]), digits[3]), ")")
  digits_of <- function(row) rift_digits(exp(c(coef(or)[[row]], ci[row, ])), 2, c("2.995" = -1, "9.95" = -2))
  expect_equal(xr$table_body$stat_3, fmt_or("gradeIII", digits_of("gradeIII")))
  xr2 <- tbl_rift(dr, trial, ratio_digits_decrease = NULL, ratio_digits = 3)
  expect_equal(xr2$table_body$stat_3, fmt_or("gradeIII", c(3, 3, 3)))
  # the theme's separator, and a language theme's Overall
  xj <- with_ltsummary_theme(theme_ltsummary_journal("jama", set_theme = FALSE), tbl_rift(design_bin[3, ], trial))
  expect_equal(xj$table_body$stat_2, fmt_ci(rr, 2, " to "))
  xd <- with_ltsummary_theme(theme_ltsummary_language("de", set_theme = FALSE), tbl_rift(design_bin[2, ], trial, overall = TRUE))
  expect_equal(xd$table_styling$header$label[xd$table_styling$header$column == "stat_0"], paste0("**", with_ltsummary_theme(theme_ltsummary_language("de", set_theme = FALSE), translate_string("Overall")), "**"))
  # nmin suppresses sparse cells
  dn <- design_bin[2:3, ]
  dn$nmin <- 100
  xn <- tbl_rift(dn, trial)
  expect_equal(xn$table_body$stat_1, c("-- (<100)", "-- (<100)"))
  expect_equal(xn$table_body$stat_2, c("-- (<100)", "-- (<100)"))
})

test_that("the survival rows, strata, joint models and the trend column", {
  skip_if_not_installed("survival")
  library(survival)
  design <- data.frame(
    label = c("Deaths/N", "Rate per 100 months (95% CI)", "Hazard ratio (95% CI)", "12-month survival (95% CI)",
              "Survival difference", "Grade I: deaths/N", "Grade I: HR", "Joint, grade I", "Joint, grade II"),
    type = c("events/total", "rate (ci)", "hr", "surv (ci)", "survdiff", "events/total", "hr", "hr_joint", "hr_joint"),
    stringsAsFactors = FALSE
  )
  design$time <- "ttdeath"
  design$event <- "death"
  design$exposure <- "trt"
  design$effect_modifier <- c(NA, NA, NA, NA, NA, "grade", "grade", "grade", "grade")
  design$stratum <- list(NULL, NULL, NULL, NULL, NULL, "I", "I", "I", "II")
  design$confounders <- c("", "", "+ age", "", "", "", "", "+ age", "+ age")
  design$trend <- c(NA, NA, "age", NA, NA, NA, NA, NA, NA)
  design$arguments <- list(NULL, NULL, NULL, list(timepoint = 12), list(timepoint = 12), NULL, NULL, NULL, NULL)
  x <- tbl_rift(design, trial, factor = 100, overall = TRUE)
  b <- x$table_body
  expect_equal(names(b)[6:9], c("stat_0", "stat_1", "stat_2", "trend"))
  a <- trial[trial$trt == "Drug A", ]
  expect_equal(b$stat_1[1], paste0(sum(a$death), "/", nrow(a)))
  expect_equal(b$stat_0[1], paste0(sum(trial$death), "/", nrow(trial)))
  expect_equal(b$stat_1[2], fmt_ci(rift_rate(a, "death", "ttdeath", factor = 100), 1))
  cox <- coxph(Surv(ttdeath, death) ~ trt + age, trial)
  se <- sqrt(vcov(cox)["trtDrug B", "trtDrug B"])
  expect_equal(b$stat_2[3], paste0(style_number(exp(coef(cox)[["trtDrug B"]]), 2), " (", style_number(exp(coef(cox)[["trtDrug B"]] - qnorm(0.975) * se), 2), ", ", style_number(exp(coef(cox)[["trtDrug B"]] + qnorm(0.975) * se), 2), ")"))
  cox_age <- coxph(Surv(ttdeath, death) ~ age, trial)
  se_age <- sqrt(vcov(cox_age)[1, 1])
  expect_equal(b$trend[3], paste0(style_number(exp(coef(cox_age)[[1]]), 2), " (", style_number(exp(coef(cox_age)[[1]] - qnorm(0.975) * se_age), 2), ", ", style_number(exp(coef(cox_age)[[1]] + qnorm(0.975) * se_age), 2), ")"))
  expect_true(all(is.na(b$trend[-3])))
  expect_true(is.na(b$stat_0[3]))
  s12 <- summary(survfit(Surv(ttdeath, death) ~ trt, trial), times = 12)
  expect_equal(b$stat_2[4], paste0(style_number(s12$surv[2], 2), " (", style_number(s12$lower[2], 2), ", ", style_number(s12$upper[2], 2), ")"))
  expect_equal(b$stat_2[5], fmt_ci(rift_survival_difference(Surv(ttdeath, death) ~ trt, trial, time = 12)))
  expect_equal(b$stat_1[5], "0 (reference)")
  g1 <- trial[trial$grade == "I", ]
  expect_equal(b$stat_2[6], paste0(sum(g1$death[g1$trt == "Drug B"]), "/", sum(g1$trt == "Drug B")))
  cox1 <- coxph(Surv(ttdeath, death) ~ trt, g1)
  expect_equal(substr(b$stat_2[7], 1, 4), style_number(exp(coef(cox1)[[1]]), 2))
  joint <- coxph(Surv(ttdeath, death) ~ joint + age, transform(trial, joint = factor(paste(grade, trt))))
  expect_equal(b$stat_1[8], "1 (reference)")
  expect_equal(substr(b$stat_2[8], 1, 4), style_number(exp(coef(joint)[["jointI Drug B"]]), 2))
  expect_equal(substr(b$stat_1[9], 1, 4), style_number(exp(coef(joint)[["jointII Drug A"]]), 2))
  expect_equal(substr(b$stat_2[9], 1, 4), style_number(exp(coef(joint)[["jointII Drug B"]]), 2))
  h <- x$table_styling$header
  expect_equal(h$label[h$column == "trend"], "**Trend**")
  expect_equal(h$modify_stat_level[h$column == "trend"], "Trend")
  expect_snapshot(snap_body(x))
})

test_that("inline_text() reads a cell or the statistics behind it", {
  x <- tbl_rift(design_bin, trial, overall = TRUE)
  expect_equal(inline_text(x, variable = "Risk ratio (95% CI)", column = "Drug B"), fmt_ci(rr))
  expect_equal(inline_text(x, variable = "Risk ratio (95% CI)", column = stat_2), fmt_ci(rr))
  expect_equal(inline_text(x, variable = "Risk ratio (95% CI)", column = "Drug B", pattern = "RR {estimate}; {conf.low} to {conf.high}"),
               paste0("RR ", style_number(rr$estimate, 2), "; ", style_number(rr$conf.low, 2), " to ", style_number(rr$conf.high, 2)))
  expect_equal(inline_text(x, variable = "Responders/N (risk)"), x$table_body$stat_0[2])
  expect_equal(inline_text(x, variable = "Responders/N (risk)", column = "Drug A", pattern = "{n} of {N}"), paste0(k_a, " of ", n_a))
  expect_error(inline_text(x, variable = "Risk ratio (95% CI)", column = "Drug C"), "Drug C")
  expect_error(inline_text(x, column = "Drug A"), "`variable`")
})

test_that("failures are reported once and the arguments are checked", {
  d <- trial
  d$marker[1:3] <- -1
  design <- data.frame(label = "Fold change", type = "fold", outcome = "marker", exposure = "trt", stringsAsFactors = FALSE)
  expect_message(x <- tbl_rift(design, d), "Fold change")
  expect_equal(x$table_body$stat_2, "--")
  expect_equal(x$table_body$stat_1, "1 (reference)")
  expect_error(tbl_rift(), "`design`")
  expect_error(tbl_rift(design_bin), "`data`")
  expect_error(tbl_rift(design_bin, trial, layout = "cols"), "not supported")
  expect_error(tbl_rift(design_bin, trial, id = "id"), "not supported")
  expect_error(tbl_rift(design_bin, trial, factor = 0), "`factor`")
  expect_error(tbl_rift(design_bin, trial, risk_digits = -1), "`risk_digits`")
  expect_error(tbl_rift(design_bin, trial, ratio_digits_decrease = c(x = 1)), "`ratio_digits_decrease`")
  expect_error(tbl_rift(design_bin, trial, conf.level = 95), "`conf.level`")
  expect_error(tbl_rift(design_bin, trial, exposure_levels = "some"), "`exposure_levels`")
  expect_error(tbl_rift(design_bin, trial, to = 1), "`to`")
  expect_error(tbl_rift(design_bin, transform(trial, .exposure = 1)), "reserved")
  expect_error(tbl_rift(transform(design_bin, exposure = c("trt", "grade", "trt", "trt", "trt", "trt")), trial), "same `exposure`")
  expect_error(tbl_rift(transform(design_bin, exposure = "age"), trial), "must be a factor, character or logical")
  expect_error(tbl_rift(design_bin, trial[0, ]), "at least one row")
})

test_that("rift tables stack, merge and take the styling functions", {
  a <- tbl_rift(design_bin[2:4, ], trial)
  b <- tbl_rift(design_bin[6, , drop = FALSE], trial)
  s <- tbl_stack(list(a, b), group_header = c("Response", "Age"))
  expect_equal(s$table_body$label, c("Responders/N (risk)", "Risk ratio (95% CI)", "Risk difference (95% CI)", "Age, mean (SD)"))
  expect_equal(s$table_body$groupname_col, c("Response", "Response", "Response", "Age"))
  m <- tbl_merge(list(a, tbl_rift(design_bin[2:4, ], trial, risk_percent = TRUE)))
  expect_true(all(c("stat_1_1", "stat_2_1", "stat_1_2", "stat_2_2") %in% names(m$table_body)))
  expect_equal(m$table_body$stat_2_2[2], fmt_ci(rr, 2, ", "))
  st <- tbl_rift(design_bin[1:4, ], trial) |> bold_labels() |> italicize_levels() |>
    modify_header(all_stat_cols() ~ "**{level}**, N = {n}")
  expect_equal(st$table_styling$header$label[st$table_styling$header$column == "stat_1"], "**Drug A**, N = 95")
  spec <- format(as_lt(st), assets = FALSE)
  expect_match(spec, '"rows": \\[2, 3, 4\\],\\s+"css": "font-style:italic"')
})
