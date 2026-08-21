## code to prepare `trial` dataset goes here
## Simulated trial data with the same schema (names, types, labels) as
## gtsummary::trial, so that gtsummary examples port verbatim. The values are
## different; see decisions/0006-dataset-name.md.

set.seed(20260821)
n <- 200

trt <- sample(c("Drug A", "Drug B"), n, replace = TRUE)
age <- round(pmin(pmax(rnorm(n, mean = 62, sd = 11), 18), 90))
marker <- round(rlnorm(n, meanlog = log(0.6), sdlog = 0.9), 3)
stage <- factor(
  sample(paste0("T", 1:4), n, replace = TRUE, prob = c(0.27, 0.27, 0.22, 0.24)),
  levels = paste0("T", 1:4)
)
grade <- factor(sample(c("I", "II", "III"), n, replace = TRUE), levels = c("I", "II", "III"))

lin_response <- -0.9 + 0.35 * (trt == "Drug B") - 0.25 * (as.integer(stage) - 1) + 0.3 * log(marker)
response <- rbinom(n, size = 1, prob = plogis(lin_response))

# accelerated failure time model: shape > 1 keeps early deaths rare, which is
# what puts the 5th-95th percentile spread of ttdeath in the 1-decimal band
lin_surv <- -0.2 * (trt == "Drug B") + 0.15 * (as.integer(stage) - 1) + 0.1 * (as.integer(grade) - 1)
t_event <- rweibull(n, shape = 2.5, scale = 36 * exp(-lin_surv))
ttdeath <- round(pmin(t_event, 24), 2)
death <- as.integer(t_event <= 24)

age[sample(n, 11)] <- NA
marker[sample(n, 10)] <- NA
response[sample(n, 7)] <- NA

trial <- data.frame(trt, age, marker, stage, grade, response, death, ttdeath)

labels <- c(
  trt = "Chemotherapy Treatment",
  age = "Age",
  marker = "Marker Level (ng/mL)",
  stage = "T Stage",
  grade = "Grade",
  response = "Tumor Response",
  death = "Patient Died",
  ttdeath = "Months to Death/Censor"
)
for (nm in names(labels)) attr(trial[[nm]], "label") <- labels[[nm]]

# the default number of decimals for a continuous variable depends on its
# 5th-95th percentile spread (>= 20 -> 0, [10, 20) -> 1, [0.1, 10) -> 2)
spread <- function(x) unname(diff(quantile(x, c(0.05, 0.95), na.rm = TRUE)))
stopifnot(
  spread(trial$age) >= 20,
  spread(trial$marker) >= 0.1, spread(trial$marker) < 10,
  spread(trial$ttdeath) >= 10, spread(trial$ttdeath) < 20,
  sum(trial$death) > 50, sum(trial$death) < 150
)

usethis::use_data(trial, overwrite = TRUE)
