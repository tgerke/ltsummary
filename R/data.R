#' Simulated clinical trial data
#'
#' A simulated data set of 200 patients in a two-arm chemotherapy trial. The
#' column names, types and `label` attributes match `gtsummary::trial`, so
#' gtsummary examples can be run unchanged; the values themselves are
#' different. Generated with a fixed seed in `data-raw/trial.R`.
#'
#' @format A data frame with 200 rows and 8 variables:
#' \describe{
#'   \item{trt}{Chemotherapy Treatment: `"Drug A"` or `"Drug B"`}
#'   \item{age}{Age, years (11 missing)}
#'   \item{marker}{Marker Level (ng/mL) (10 missing)}
#'   \item{stage}{T Stage: factor with levels `T1`, `T2`, `T3`, `T4`}
#'   \item{grade}{Grade: factor with levels `I`, `II`, `III`}
#'   \item{response}{Tumor Response: `1` = responder, `0` = non-responder
#'     (7 missing)}
#'   \item{death}{Patient Died: `1` = died within 24 months, `0` = censored}
#'   \item{ttdeath}{Months to Death/Censor, administratively censored at 24}
#' }
#' @source Simulated; no real patients. See `data-raw/trial.R`.
#' @examples
#' head(trial)
#' str(trial)
"trial"
