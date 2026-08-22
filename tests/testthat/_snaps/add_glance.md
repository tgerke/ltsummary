# add_glance_table() appends labelled, formatted rows with a line above

    Code
      snap_lt(x, include = c(lt_label, lt_style_line))
    Output
      <script>((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
      {
        "data": {
          "label": ["Chemotherapy Treatment", "Drug A", "Drug B", "R²", "Adjusted R²", "Sigma", "Statistic", "p-value", "df", "Log-likelihood", "AIC", "BIC", "Deviance", "Residual df", "No. Obs."],
          "estimate": ["", "—", "3.4", "0.022", "0.017", "11.6", "4.19", "0.042", "1", "-730", "1,465", "1,475", "24,973", "187", "189"],
          "conf.low": ["", "—", "0.12, 6.8", "", "", "", "", "", "", "", "", "", "", "", ""],
          "p.value": ["", "", "0.042", "", "", "", "", "", "", "", "", "", "", "", ""]
        },
        "ops": [
          {
            "type": "label",
            "labels": {
              "label": ["<strong>Characteristic</strong>"],
              "estimate": ["<strong>Beta</strong>"],
              "conf.low": ["<strong>95% CI</strong>"],
              "p.value": ["<strong>p-value</strong>"]
            }
          },
          {
            "type": "style",
            "rows": [4],
            "css": "border-top:1px solid #888"
          }
        ],
        "auto_format": false,
        "auto_label": false
      }
      })</script>

# the glance functions validate their input

    Code
      add_glance_table(tbl_summary(trial, include = age))
    Condition
      Error:
      ! `add_glance_table()` is available for `tbl_regression` tables, not <tbl_summary>.

---

    Code
      add_glance_table(tbl_regression(m), include = nope)
    Condition
      Error:
      ! Column "nope" selected in the `include` argument does not exist. Select among "r.squared", "adj.r.squared", "sigma", "statistic", "p.value", "df", "logLik", "AIC", "BIC", "deviance", "df.residual", "nobs".

---

    Code
      add_glance_table(tbl_regression(m), label = list(nobs ~ 1))
    Condition
      Error:
      ! The value passed in the `label` argument for variable "nobs" must be a string.

---

    Code
      add_glance_table(tbl_regression(m), fmt_fun = list(nobs ~ "round"))
    Condition
      Error:
      ! The value passed in the `fmt_fun` argument for variable "nobs" must be a function.

---

    Code
      add_glance_table(tbl_regression(m), glance_fun = function(x) data.frame(a = 1:2))
    Condition
      Error:
      ! The `glance_fun` function must return a data frame with one row.

---

    Code
      add_glance_source_note(tbl_regression(m), sep1 = 1)
    Condition
      Error:
      ! The `sep1` argument must be a string.

---

    Code
      add_glance_source_note(tbl_regression(m), text_interpret = "none")
    Condition
      Error:
      ! The `text_interpret` argument must be one of "md", "html".

---

    Code
      add_glance_table(tbl_uvregression(trial, y = age, include = marker, method = lm))
    Condition
      Error:
      ! `add_glance_table()` is available for `tbl_regression` tables, not <tbl_uvregression>.

