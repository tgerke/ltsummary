# tbl_uvregression(x =) fits one model per outcome

    Code
      snap_body(x)
    Output
       tbl_id1 variable var_label            var_type reference_row row_type header_row N_obs N   coefficients_type coefficients_label label                stat_n term      var_class var_nlevels
       1       marker   Marker Level (ng/mL) <NA>     FALSE         label    NA         190   190 generic           Beta               Marker Level (ng/mL) 190    trtDrug B character 2          
       2       age      Age                  <NA>     FALSE         label    NA         189   189 generic           Beta               Age                  189    trtDrug B character 2          
       contrasts       contrasts_type n_obs estimate std.error statistic conf.low conf.high p.value
       contr.treatment treatment      98    -0.1965  0.1242    -1.5820   -0.4416  0.04859   0.1154 
       contr.treatment treatment      98     0.4380  2.0890     0.2097   -3.6830  4.55900   0.8341 

# tbl_uvregression() validates its input

    Code
      tbl_uvregression(gtrial, method = lm)
    Condition
      Error:
      ! Must specify one and only one of arguments `x` and `y`.

---

    Code
      tbl_uvregression(gtrial, x = trt, y = age, method = lm)
    Condition
      Error:
      ! Must specify one and only one of arguments `x` and `y`.

---

    Code
      tbl_uvregression(gtrial, y = age)
    Condition
      Error:
      ! The `method` argument cannot be missing.

---

    Code
      tbl_uvregression(gtrial, y = age, method = lm, formula = "{y} ~ {x} + {x}")
    Condition
      Error:
      ! Error in argument `formula` structure. The substring "{x}" must appear once in the string and it must be on the RHS of the formula.

---

    Code
      tbl_uvregression(gtrial, y = age, method = lm, formula = "{x} ~ {y}")
    Condition
      Error:
      ! Error in argument `formula` structure. The substring "{y}" must appear once in the string and it must be on the LHS of the formula.

---

    Code
      tbl_uvregression(gtrial, y = age, method = lm, formula = "{y} + {x}")
    Condition
      Error:
      ! The `formula` argument must have the structure of a standard formula, e.g. "{y} ~ {x}".

---

    Code
      tbl_uvregression(gtrial, y = age, include = age, method = lm)
    Condition
      Error:
      ! The `include` argument cannot be empty.

---

    Code
      tbl_uvregression(gtrial, y = nope, include = age, method = lm)
    Condition
      Error:
      ! Column "nope" selected in the `y` argument does not exist. Select among "trt", "age", "marker", "stage", "grade", "response", "death", "ttdeath".

---

    Code
      tbl_uvregression(gtrial, y = age, include = c(marker, trt), method = lm,
      method.args = list(1))
    Condition
      Error:
      ! The `method.args` argument must be a named list.

---

    Code
      tbl_uvregression(gtrial, y = age, include = trt, method = function(formula,
        data, ...) stop("boom"))
    Condition
      Error:
      ! There was an error constructing the model for variable "trt". boom

---

    Code
      tbl_uvregression(gtrial, y = age, include = trt, method = lm, hide_n = "no")
    Condition
      Error:
      ! The `hide_n` argument must be `TRUE` or `FALSE`.

---

    Code
      tbl_uvregression(gtrial, y = age, include = c(marker, trt), method = lm, label = list(
        trt ~ 1))
    Condition
      Error:
      ! The value passed in the `label` argument for variable "trt" must be a string.

---

    Code
      add_global_p(tbl_uvregression(gtrial, x = trt, include = c(marker, age),
      method = lm))
    Condition
      Error:
      ! `add_global_p()` does not support `tbl_uvregression(x=)` objects.

