# set_ltsummary_theme() validates its input

    Code
      set_ltsummary_theme(list(bad_name = 1))
    Condition
      Error:
      ! The following names of `x` are not accepted theme elements: "bad_name".

---

    Code
      set_ltsummary_theme(list(1, 2))
    Condition
      Error:
      ! The `x` argument must be a named list of theme elements.

---

    Code
      set_ltsummary_theme("Compact")
    Condition
      Error:
      ! The `x` argument must be a named list of theme elements.

# constructors return their elements without setting when asked

    Code
      names(theme_ltsummary_mean_sd(set_theme = FALSE))
    Output
      [1] "tbl_summary-arg:statistic"                 
      [2] "add_p.tbl_summary-attr:test.continuous_by2"
      [3] "add_p.tbl_summary-attr:test.continuous"    

---

    Code
      names(theme_ltsummary_continuous2(set_theme = FALSE))
    Output
      [1] "tbl_summary-str:default_con_type" "tbl_summary-arg:statistic"       

---

    Code
      names(theme_ltsummary_eda(set_theme = FALSE))
    Output
      [1] "pkgwide-str:theme_name"           "tbl_summary-str:default_con_type"
      [3] "tbl_summary-arg:statistic"        "tbl_summary-fn:percent_fun"      

---

    Code
      names(theme_ltsummary_compact(set_theme = FALSE))
    Output
      [1] "pkgwide-str:theme_name" "as_lt-lst:table_style" 

---

    Code
      names(theme_ltsummary_journal("jama", set_theme = FALSE))
    Output
       [1] "pkgwide-str:theme_name"            "pkgwide-fn:pvalue_fun"            
       [3] "pkgwide-fn:prependpvalue_fun"      "pkgwide-str:ci.sep"               
       [5] "style_number-arg:decimal.mark"     "style_number-arg:big.mark"        
       [7] "add_stat_label-arg:location"       "tbl_summary-arg:statistic"        
       [9] "tbl_summary-fn:addnl-fn-to-run"    "add_difference-fn:addnl-fn-to-run"
      [11] "tbl_regression-fn:addnl-fn-to-run"

---

    Code
      names(theme_ltsummary_journal("nejm", set_theme = FALSE))
    Output
      [1] "pkgwide-str:theme_name"         "pkgwide-fn:pvalue_fun"         
      [3] "pkgwide-fn:prependpvalue_fun"   "style_number-arg:decimal.mark" 
      [5] "style_number-arg:big.mark"      "tbl_summary-arg:statistic"     
      [7] "pkgwide-str:ci.sep"             "tbl_summary-fn:addnl-fn-to-run"

---

    Code
      names(theme_ltsummary_journal("lancet", set_theme = FALSE))
    Output
      [1] "pkgwide-str:theme_name"         "pkgwide-fn:pvalue_fun"         
      [3] "pkgwide-fn:prependpvalue_fun"   "tbl_summary-arg:statistic"     
      [5] "style_number-arg:decimal.mark"  "style_number-arg:big.mark"     
      [7] "pkgwide-str:ci.sep"             "tbl_summary-fn:addnl-fn-to-run"

---

    Code
      names(theme_ltsummary_journal("qjecon", set_theme = FALSE))
    Output
      [1] "pkgwide-str:theme_name"            "tbl_regression-arg:conf.int"      
      [3] "tbl_summary-fn:percent_fun"        "tbl_regression-fn:addnl-fn-to-run"

---

    Code
      names(theme_ltsummary_language("fr", set_theme = FALSE))
    Output
      [1] "pkgwide-str:theme_name" "pkgwide-str:language"  

---

    Code
      names(theme_ltsummary_language("de", decimal.mark = ",", set_theme = FALSE))
    Output
      [1] "pkgwide-str:theme_name"        "pkgwide-str:language"         
      [3] "style_number-arg:decimal.mark" "tbl_summary-arg:statistic"    
      [5] "pkgwide-str:ci.sep"           

