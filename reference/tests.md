# Tests and methods available in add_p() and add_difference()

The tests below are available in
[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md) and
[`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md),
by name. They are computed with the stats package (and survival for
survival tables), so nothing beyond base R is needed to run them. Tests
listed with `...` accept additional arguments through `test.args`; for
example, to compute a p-value from
[`t.test()`](https://rdrr.io/r/stats/t.test.html) assuming equal
variances, use
`tbl_summary(trial, by = trt) |> add_p(age ~ "t.test", test.args = age ~ list(var.equal = TRUE))`.

The `test` argument also accepts the name of a function in your session,
or a function itself; see the section on custom functions.

## `tbl_summary() |> add_p()`

|  |  |  |  |
|----|----|----|----|
| **alias** | **description** | **pseudo-code** | **details** |
| `"t.test"` | t-test | `t.test(variable ~ as.factor(by), data = data, conf.level = 0.95, ...)` | `by` must have two levels. Welch's test unless `var.equal = TRUE` is passed in `test.args`. |
| `"paired.t.test"` | Paired t-test | `t.test(x = variable in by level 1, y = variable in by level 2, paired = TRUE, conf.level = 0.95, ...)` | Observations are paired on `group`. |
| `"oneway.test"` | One-way ANOVA | `oneway.test(variable ~ as.factor(by), data = data, ...)` | Welch's ANOVA unless `var.equal = TRUE` is passed in `test.args`. |
| `"kruskal.test"` | Kruskal-Wallis test | `kruskal.test(data[[variable]], as.factor(data[[by]]), ...)` |  |
| `"wilcox.test"` | Wilcoxon rank sum test | `wilcox.test(as.numeric(variable) ~ as.factor(by), data = data, conf.int = TRUE, conf.level = 0.95, ...)` | `by` must have two levels. |
| `"paired.wilcox.test"` | Paired Wilcoxon rank sum test | `wilcox.test(x = variable in by level 1, y = variable in by level 2, paired = TRUE, conf.int = TRUE, conf.level = 0.95, ...)` | Observations are paired on `group`. |
| `"mood.test"` | Mood two-sample test of scale | `mood.test(variable ~ as.factor(by), data = data, ...)` | `by` must have two levels. |
| `"chisq.test"` | chi-square test of independence | `chisq.test(x = data[[variable]], y = data[[by]], ...)` | With Yates' continuity correction for 2 x 2 tables. |
| `"chisq.test.no.correct"` | chi-square test of independence | `chisq.test(x = data[[variable]], y = data[[by]], correct = FALSE, ...)` |  |
| `"fisher.test"` | Fisher's exact test | `fisher.test(x = data[[variable]], y = data[[by]], conf.level = 0.95, ...)` | For large tables pass `test.args = list(simulate.p.value = TRUE)`. |
| `"prop.test"` | Test for equality of proportions | `prop.test(x = successes by level, n = observations by level, conf.level = 0.95, ...)` | Dichotomous variables only; `by` must have two levels. |
| `"mcnemar.test"` | McNemar's test | `mcnemar.test(x = table(variable in by level 1, variable in by level 2), ...)` | Observations are paired on `group`. |
| `"ancova"` | ANCOVA | `lm(variable ~ by + adj.vars, data = data)` | `by` must have two levels; the estimate is the difference between its first and second level, adjusted for `adj.vars`. |

The method names reported in the footnote are R's, with three shortened:
`"Wilcoxon rank sum test"`, `"Pearson's Chi-squared test"` and
`"Fisher's exact test"`.

## `tbl_summary() |> add_difference()`

|  |  |  |  |
|----|----|----|----|
| **alias** | **description** | **pseudo-code** | **details** |
| `"t.test"` | t-test | `t.test(variable ~ as.factor(by), data = data, conf.level = conf.level, ...)` | The difference in means. |
| `"wilcox.test"` | Wilcoxon rank sum test | `wilcox.test(as.numeric(variable) ~ as.factor(by), data = data, conf.int = TRUE, conf.level = conf.level, ...)` | The Hodges-Lehmann estimate of the difference in location. |
| `"paired.t.test"` | Paired t-test | `t.test(x = variable in by level 1, y = variable in by level 2, paired = TRUE, conf.level = conf.level, ...)` | Observations are paired on `group`. |
| `"prop.test"` | Test for equality of proportions | `prop.test(x = successes by level, n = observations by level, conf.level = conf.level, ...)` | Dichotomous variables only; the difference in proportions. |
| `"ancova"` | ANCOVA | `lm(variable ~ by + adj.vars, data = data)` | The adjusted difference in means, with [`confint()`](https://rdrr.io/r/stats/confint.html)'s interval. "One-way ANOVA" in the footnote without `adj.vars`. |
| `"smd"` | Standardized mean difference | `smd::smd(x = data[[variable]], g = data[[by]], std.error = TRUE)`, computed in base R | Continuous variables use the population variance of each group; factors use the multinomial covariance of the level proportions (Yang and Dalton, 2012). The interval is normal. No p-value. |
| `"cohens_d"` | Cohen's d | `effectsize::cohens_d(variable ~ by, data = data, ci = conf.level, ...)`, computed in base R | Numeric variables; `by` must have two levels. The difference in means over the pooled standard deviation, or over the root mean of the two variances with Welch's degrees of freedom when `test.args` passes `pooled_sd = FALSE`; `mu` and `alternative` are also accepted. The interval is the noncentral t interval. No p-value. |
| `"hedges_g"` | Hedges' g | `effectsize::hedges_g(variable ~ by, data = data, ci = conf.level, ...)`, computed in base R | Cohen's d and its limits times the exact small-sample correction. |
| `"paired_cohens_d"` | Paired Cohen's d | `effectsize::cohens_d(x = variable in by level 1, y = variable in by level 2, paired = TRUE, ci = conf.level, ...)`, computed in base R | Observations are paired on `group`; the mean of the pair differences over their standard deviation. `mu` and `alternative` are accepted in `test.args`. |
| `"paired_hedges_g"` | Paired Hedges' g | `effectsize::hedges_g(x = variable in by level 1, y = variable in by level 2, paired = TRUE, ci = conf.level, ...)`, computed in base R | Paired Cohen's d and its limits times the exact small-sample correction. |

Not available in ltsummary: `"emmeans"` (emmeans), `"lme4"` and
`"ancova_lme4"` (lme4).

## `tbl_continuous() |> add_p()`

|  |  |  |  |
|----|----|----|----|
| **alias** | **description** | **pseudo-code** | **details** |
| `"anova_2way"` | Two-way ANOVA | `lm(continuous_variable ~ variable + by, data = data)`, the omnibus F-test | Both predictors as factors, the include variable first. The default when the table has a `by` variable. |
| `"t.test"`, `"oneway.test"`, `"kruskal.test"`, `"wilcox.test"`, `"ancova"` | The [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md) tests with the roles swapped | as above, with `variable = continuous_variable` and `by = variable` | Cannot be used when the table has a `by` variable; the p-value is left missing. |

A custom function receives the include variable as `variable =`, the
`by` variable as `by =` and the summarized variable as
`continuous_variable =`. Not available in ltsummary: `"aov"`, `"lme4"`
and `"ancova_lme4"`.

## `tbl_survfit() |> add_p()`

|  |  |  |
|----|----|----|
| **alias** | **description** | **pseudo-code** |
| `"logrank"` | Log-rank test | `survival::survdiff(Surv(.) ~ variable, data, rho = 0)` |
| `"petopeto_gehanwilcoxon"` | Peto & Peto modification of Gehan-Wilcoxon test | `survival::survdiff(Surv(.) ~ variable, data, rho = 1)` |
| `"survdiff"` | G-rho family test | `survival::survdiff(Surv(.) ~ variable, data, ...)` |
| `"coxph_lrt"` | Cox regression (LRT) | `survival::coxph(Surv(.) ~ variable, data, ...)`, the likelihood ratio test of [`summary()`](https://rdrr.io/r/base/summary.html) |
| `"coxph_wald"` | Cox regression (Wald) | `survival::coxph(Surv(.) ~ variable, data, ...)`, the Wald test of [`summary()`](https://rdrr.io/r/base/summary.html) |
| `"coxph_score"` | Cox regression (Score) | `survival::coxph(Surv(.) ~ variable, data, ...)`, the score test of [`summary()`](https://rdrr.io/r/base/summary.html) |

## Custom functions

To report a p-value from a test that is not listed, write a function. It
returns a one-row data frame, or a list of scalars, with a column named
`"p.value"` and optionally `"method"` (shown in the footnote),
`"estimate"`, `"statistic"`, `"std.error"`, `"parameter"`, `"conf.low"`
and `"conf.high"`. This is the shape of
[`broom::tidy()`](https://generics.r-lib.org/reference/tidy.html)
applied to an `htest` object, so a function ending in
[`broom::tidy()`](https://generics.r-lib.org/reference/tidy.html) works
as is.

Example calculating a p-value from a t-test assuming a common variance
between groups.

    ttest_common_variance <- function(data, variable, by, ...) {
      res <- t.test(data[[variable]] ~ as.factor(data[[by]]), var.equal = TRUE)
      list(p.value = res$p.value, method = "t-test with equal variances")
    }

    trial |>
      tbl_summary(by = trt, include = age) |>
      add_p(test = age ~ "ttest_common_variance")

The function can be passed by name, as above, or as the function object,
`add_p(test = age ~ ttest_common_variance)`.

### Function arguments

The custom function is called with the arguments
`fun(data =, variable =, by =, group =, type =, value =, test.args =, conf.level =, tbl =, adj.vars =)`.
A function that accepts `...` receives all of them; otherwise only the
arguments it declares are passed, so `function(data, variable, by)` is
enough for most tests. Include `...` to stay compatible with arguments
added in the future.

|  |  |
|----|----|
| **argument** | **value** |
| `data=` | The data frame passed to [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md), without rows with a missing `by` value |
| `variable=` | String, the variable name |
| `by=` | String, the `by` variable name |
| `group=` | String, the `add_p(group =)` variable name, or `NULL` |
| `type=` | String, the summary type of the variable |
| `value=` | The level shown for a dichotomous variable, or `NULL` |
| `test.args=` | The list given for the variable in `add_p(test.args =)`, or an empty list |
| `conf.level=` | Confidence level, `0.95` in [`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md) and `add_difference(conf.level =)` |
| `tbl=` | The `tbl_summary` object |
| `adj.vars=` | Character vector, the `adj.vars` variable names, or `NULL` |
| `continuous_variable=` | String, the summarized variable of a [`tbl_continuous()`](https://tgerke.github.io/ltsummary/reference/tbl_continuous.md) table, or `NULL` |

Warnings and errors raised by a test are collected, reported once after
all tests have run, and the p-value is left `NA`.

## See also

[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md),
[`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md),
[`all_tests()`](https://tgerke.github.io/ltsummary/reference/select_helpers.md)

Other add statistics:
[`add_ci()`](https://tgerke.github.io/ltsummary/reference/add_ci.md),
[`add_difference()`](https://tgerke.github.io/ltsummary/reference/add_difference.md),
[`add_difference_row()`](https://tgerke.github.io/ltsummary/reference/add_difference_row.md),
[`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md),
[`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md),
[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md),
[`add_p_continuous`](https://tgerke.github.io/ltsummary/reference/add_p_continuous.md),
[`add_q()`](https://tgerke.github.io/ltsummary/reference/add_q.md),
[`add_stat()`](https://tgerke.github.io/ltsummary/reference/add_stat.md),
[`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md)

## Examples

``` r
# Example 1 ----------------------------------
# pass arguments to a built-in test
trial |>
  tbl_summary(by = trt, include = c(age, marker), missing = "no") |>
  add_p(
    test = everything() ~ "t.test",
    test.args = all_tests("t.test") ~ list(var.equal = TRUE)
  )


.lt-wrap{margin:1em auto;overflow-x:auto}.lt-table{--bg:4px solid transparent;--bd:1.5px solid #888;& th,& td{padding:5px}border-collapse:separate;caption-side:top;border-spacing:0;border-top:var(--bd);border-bottom:var(--bd);margin:auto;& caption{text-align:center;border-top:var(--bd);padding:.5em;& .lt-title{font-size:1.2em}& .lt-subtitle{font-size:.9em}}& th{font-weight:400}& tbody{& :not(:last-child) :is(td,th){border-bottom:1px solid #ddd}& .lt-row-group :is(td,th){border-bottom:1.5px solid #ddd}& .lt-row-group{text-align:left;&.lt-row-open{border-bottom-color:#0000}}& tr:not(:has(~tr th.lt-row-group)) th.lt-row-group{border-bottom:none}}& thead th{border-bottom:1px solid #888;&:not(:first-child){border-left:var(--bg)}&:not(:last-child){border-right:var(--bg)}}& thead{z-index:2;background:canvas;position:sticky;top:0}& .lt-type{opacity:.6;font-size:.8em}& .lt-indent{padding-left:1em}& .lt-spanner-row{& .lt-spanner{text-align:center;border-bottom:1px solid #bbb}& .lt-spanner-empty{border-bottom:none}}& .lt-summary{font-weight:700}& .lt-footer{& .lt-summary :is(td,th){border-top:1px solid #888}& .lt-footnote:not(.lt-footnote+*) td{border-top:1px solid #aaa}& .lt-source-note:first-child td{border-top:1px dashed #aaa}& .lt-source-note{font-style:italic}}& .lt-footnote,& .lt-source-note,& .lti-pager-row{font-size:.85em}& .al-r{text-align:right}& .al-c{text-align:center}& .lt-fnref{color:#06c;&:before{content:" ["}&:after{content:"]"}}}.lt-raw [title]:after{content:" (" attr(title) ")";background:#ffffe0;font-size:.85em}

((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
{
  "data": {
    "label": ["Age", "Marker Level (ng/mL)"],
    "stat_1": ["59 (51, 66)", "0.72 (0.39, 1.19)"],
    "stat_2": ["62 (54, 71)", "0.68 (0.29, 1.25)"],
    "p.value": ["0.042", "0.5"]
  },
  "ops": [
    {
      "type": "label",
      "labels": {
        "label": ["<strong>Characteristic</strong>"],
        "stat_1": ["<strong>Drug A</strong><br>N = 95"],
        "stat_2": ["<strong>Drug B</strong><br>N = 105"],
        "p.value": ["<strong>p-value</strong>"]
      }
    },
    {
      "type": "align",
      "columns": ["label"],
      "align": "left"
    },
    {
      "type": "align",
      "columns": ["stat_1", "stat_2", "p.value"],
      "align": "center"
    }
  ],
  "auto_format": false,
  "auto_label": false,
  "footnotes": [
    {
      "text": ["Median (Q1, Q3)"],
      "location": {
        "type": "column_labels",
        "columns": ["stat_1", "stat_2"]
      }
    },
    {
      "text": ["Two Sample t-test"],
      "location": {
        "type": "column_labels",
        "columns": ["p.value"]
      }
    }
  ]
}
})
(t=>{"use strict";if(t.LT?.buildHtml)return;const n=(t,n)=>t.querySelector(n),o=t.LT?.cells||{},e=t=>String(t).replace(/&/g,"&amp;").replace(/[<]/g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"),s=t=>Array.isArray(t)?String(t[0]??""):e(t),l=(t,n)=>t?String(n??""):e(n),r=(t,n)=>!0===t||Array.isArray(t)&&t.includes(n),c=t=>"string"==typeof t?new Function(`return (${t})`)():t,a=t=>`<sup class="lt-fnref">${[].concat(t)}</sup>`,i=t=>t===1/0?"∞":t===-1/0?"-∞":String(t??""),u=t=>"number"==typeof t&&isFinite(t),f=t=>u(t)||Math.abs(t)===1/0,p=t=>t?.length&&"number"==typeof t.find(t=>null!=t),h=t=>(t.columns||Object.keys(t.data||{})).filter(n=>n in(t.data||{})),d=(t,n)=>{let o=n;for(const e of t)"label"===e.type&&null!=e.labels?.[n]&&(o=e.labels[n]);return o};function g(t,n,o,e){if(t===1/0)return"∞";if(t===-1/0)return"−∞";if(!u(t))return null;let s=null!=e?function(t){if(!/e/i.test(t))return t;const[,n,o,e="",s]=t.match(/^(-?)(\d+)(?:\.(\d+))?e([+-]?\d+)$/i),l=+s,r=o+e,c=o.length+l;let a;return a=c<=0?`0.${"0".repeat(-c)}${r}`:c>=r.length?r+"0".repeat(c-r.length):`${r.slice(0,c)}.${r.slice(c)}`,n+a}(t.toPrecision(e)):null!=n?t.toFixed(n):String(t);if(/^-0(\.0+)?$/.test(s)&&(s=s.slice(1)),o){const t=s.split(".");t[0]=t[0].replace(/\B(?=(\d{3})+(?!\d))/g,o),s=t.join(".")}return"-"===s[0]&&(s=`−${s.slice(1)}`),null!=n||o||null!=e?s:null}function m(t,n){if(!n)return t.filter(t=>""!==t).join(" ");let o=n,e="";for(;o;){const n=o.match(/<<(.*?)>>/);if(!n){e+=w(o,t);break}n.index>0&&(e+=w(o.slice(0,n.index),t));const s=n[1],l=[...s.matchAll(/\{(\d+)\}/g)].map(t=>+t[1]);l.length&&!l.every(n=>""!==t[n-1])||(e+=w(s,t)),o=o.slice(n.index+n[0].length)}return e}function w(t,n){return n.forEach((n,o)=>t=t.split(`{${o+1}}`).join(n)),t}const b=t=>{const n=t?.filter(t=>null!=t&&!isNaN(t));return n?.length&&n.every(t=>t instanceof Date)?t=>isNaN(t)?"":t.toLocaleString("sv"):null};function $(t){const n=t.data||{},o=t.ops||[],e=h(t),s=e.length?n[e[0]].length:0,l={};for(const t of e)l[t]=n[t].map(i);!function(t,n,o){if(!1===t.auto_format)return;const e=t.data||{},s=t.ops||[],l=h(t);for(const t of l){const o=b(e[t]);o&&e[t].forEach((e,s)=>{null!=e&&(n[t][s]=o(e))})}const r=new Set;for(const t of s)if("fmt_number"===t.type)for(const n of t.columns||l)r.add(n);for(const t of l){if(r.has(t))continue;const l=e[t];if(!p(l))continue;const c=d(s,t),a=/%|[ _](pct|percent)$/i.test(c);if(/year/i.test(c)&&l.every(t=>null==t||/^\d{4}$/.test(String(t))))continue;let i=0,h=0;for(const t of l){if(!u(t))continue;const n=Math.abs(a?100*t:t),o=n<1?0:Math.floor(Math.log10(n))+1;o>i&&(i=o);const e=String(t).match(/\.(\d+)/);if(!e)continue;const s=e[1].replace(/0+$/,"").length-(a?2:0);s>h&&(h=s)}h=Math.min(h,Math.max(4-i,0));for(let e=0;e<o;e++){const o=l[e];if(!f(o))continue;const s=g(a?100*o:o,h," ");null!=s&&(n[t][e]=s+(a?"%":""))}}}(t,l,s);const r=(t,o)=>{for(const e of t)if(n[e])for(let t=0;t<s;t++)o(e,t,n[e][t])};for(const t of o){const n=t.columns||e;switch(t.type){case"fmt_number":{const o=t.transform&&c(t.transform);r(n,(n,e,s)=>{if(!f(s))return;const r=!0===t.percent?+(100*s).toPrecision(15):s,c=t.percent?"%":"",a=g(r,t.decimals,t.big_mark??"",t.sig_digits),i=t.prefix||"",u=(t.suffix||"")+c,p=null!=a?i+a+u:i||u?i+String(r)+u:null;if(null!=p){const t=o?o(s,p):p;null!=t&&(l[n][e]=String(t))}});break}case"fmt_date":r(n,(n,o,e)=>{if(null==e)return;const s=e instanceof Date?e:new Date(/^\d{4}-\d\d-\d\d$/.test(e)?e+"T00:00":e);isNaN(s)||(l[n][o]=t.method?s[t.method]():t.options?s.toLocaleDateString(t.locale,t.options):s.toLocaleDateString(t.locale))});break;case"sub":r(n,(n,o,e)=>{null!=t.small&&u(e)&&0!==e&&Math.abs(e)<t.small?l[n][o]=t.small_text??`<${t.small}`:null!=t.zero&&0===e?l[n][o]=t.zero:null!=t.missing&&null==e&&(l[n][o]=t.missing)});break;case"merge":{const n=t.columns;if(!n||n.length<2)break;const o=n[0];for(let e=0;e<s;e++){const s=n.map(t=>l[t]?.[e]??"");l[o][e]=m(s,t.pattern)}break}}}const a=void 0===t.missing?"—":t.missing;if(a)for(const t of e)for(let o=0;o<s;o++)null==n[t][o]&&""===l[t][o]&&(l[t][o]=a);return{display:l,nRow:s}}function y(n){!function(t){if(!1===t.sort||!t.row_group)return;const n=t.data||{},o=[].concat(t.row_group),e=h(t),s=e.length?n[e[0]].length:0;if(!s)return;const l=Array.from({length:s},(t,n)=>n),r=(t.ops||[]).find(t=>"summary"===t.type),c=new Array(s).fill(0);for(const t of r?.rows||[])c[t-1]=1;r?.grand&&(c[r.grand-1]=2),l.sort((t,e)=>{for(const s of o){const o=n[s]?.[t],l=n[s]?.[e];if(o!=l){if(null==o)return 1;if(null==l)return-1;if(o<l)return-1;if(o>l)return 1}}return c[t]-c[e]});for(const t of e)n[t]=l.map(o=>n[t][o]);const a=new Array(s);for(let t=0;t<s;t++)a[l[t]]=t+1;for(const n of t.ops||[])n.rows&&(n.rows=n.rows.map(t=>a[t-1])),n.grand&&(n.grand=a[n.grand-1])}(n),function(t){const n=t.data||(t.data={}),o=n[h(t)[0]]?.length||0;for(const e of t.ops||[])"add_col"===e.type&&e.column&&!(e.column in n)&&(n[e.column]=new Array(o).fill(e.value??""),t.columns&&!t.columns.includes(e.column)&&(t.columns=[...t.columns,e.column]))}(n);const f=n.data||{},{display:g,nRow:m}=$(n),{visible:w,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:S,rowSpans:M,styles:j,spanners:E,cellMap:L,sum:k,footnotes:A,notes:T,header:O}=function(t){const n=t.data||{},e=t.ops||[],s=h(t),l=e.find(t=>"summary"===t.type),c=(s.length?n[s[0]].length:0)-(l?.grand?1:0),a=(t,n)=>{for(const o of e)o.type===t&&n(o)};let u="string"==typeof t.row_group;const f=Array.isArray(t.row_group)?t.row_group:t.row_group?[t.row_group]:[];u||1!==f.length||!1===t.auto_sep||p(n[f[0]])||!n[f[0]]?.some(t=>(t+"").length>20)||(u=!0);const g=new Set;for(const t of f)g.add(t);a("merge",t=>{!1!==t.hide&&t.columns&&t.columns.slice(1).forEach(t=>g.add(t))}),a("hide",t=>(t.columns||[]).forEach(t=>g.add(t)));let m=s.filter(t=>!g.has(t));a("move",t=>{const n=(t.columns||[]).filter(t=>m.includes(t));if(!n.length)return;const o=m.filter(t=>!n.includes(t));if(null==t.after)m=[...n,...o];else{const e=o.indexOf(t.after);e>=0&&(m=[...o.slice(0,e+1),...n,...o.slice(e+1)])}});const w=(t,n,o)=>{const e=m.indexOf(n);e>=0&&(t[e]=o)},b=m.map(t=>p(n[t])?"right":"left");a("align",t=>{for(const n of t.columns||[])w(b,n,t.align)});const $=n=>!1===t.auto_label?n:n.replace(/[._]/g," "),y=m.map($);let _,x;a("label",t=>{for(const[n,o]of Object.entries(t.labels||{}))w(y,n,o)}),a("width",t=>{if(t.table&&(x=t.table),t.widths){_||(_=m.map(()=>""));for(const[n,o]of Object.entries(t.widths))w(_,n,o)}});const v=new Array(c).fill(0);a("indent",t=>{if(t.rows)for(const n of t.rows)v[n-1]=t.level??1});const S=t=>{const n=[];for(let o=0;o<c;){const e=i(t[o]),s=[o+1];for(;++o<c&&i(t[o])===e;)s.push(o+1);n.push({label:e,rows:s})}return n};let M=[];if(u&&f.length&&n[f[0]]){const o=r(t.html_cols,f[0]);M.push(...S(n[f[0]]).map(t=>({...t,raw:o})))}a("row_group",t=>M.push({label:t.label,rows:t.rows})),a("group_order",t=>{if(!M.length)return;const n=[],o=[];for(const o of t.order||[]){const t=M.find(t=>t.label===o);t&&n.push(t)}for(const t of M)n.includes(t)||o.push(t);M=[...n,...o]});const j=[];if(!u&&f.length)for(const t of f){const o=new Array(c).fill(0);for(const e of S(n[t]||[]))o[e.rows[0]-1]=e.rows.length;j.push({col:t,label:d(e,t),spans:o})}const E=e.filter(t=>"style"===t.type);let L=(t.spanners||[]).map(t=>{const n=t.columns.slice().sort((t,n)=>m.indexOf(t)-m.indexOf(n));return{...t,columns:n}});if(t.auto_span){const n="string"==typeof t.auto_span?new RegExp(t.auto_span):/[._]/;L=[...L];for(let t=0;t<m.length;){const o=m[t].match(n);if(!o){t++;continue}const e=m[t].slice(0,o.index);let s=t+1;for(;s<m.length;){const t=m[s].match(n);if(!t||m[s].slice(0,t.index)!==e)break;s++}if(s-t>=2){L.push({label:e,columns:m.slice(t,s)});for(let o=t;o<s;o++){const t=m[o].match(n);t&&(y[o]=$(m[o].slice(t.index+t[0].length)))}}t=s}}const k={};for(const t of e){const n=o[t.type];if(!n)continue;const e=n.resolve(t)||{};for(const t of Object.keys(e))k[t]={rnd:n,cfg:e[t]}}return{visible:m,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:M,rowSpans:j,styles:E,spanners:L,cellMap:k,sum:l&&{by:l.by,rows:l.rows||[],grand:l.grand},footnotes:t.footnotes||[],notes:t.notes||[],header:t.header||{},nRow:c}}(n),H=new Set(k?[...k.rows,k.grand]:[]),R=m-(k?.grand?1:0),N={esc:e,isNum:u,str:i},D=function(t){const n=[],o={};return t.forEach(t=>{null==o[t.text]&&(o[t.text]=n.length+1,n.push(t.text))}),{order:n,idx:o}}(A),q=((t,n)=>(o,e)=>{const s=new Set;for(const l of t){const t=l.location;t.type===o&&("title"===o?t.group===e:"column_labels"===o?t.columns.includes(e):"column_spanners"===o?t.spanners.includes(e):"row_groups"===o&&("all"===t.match||"exact"===t.match&&t.values.includes(e)||"starts_with"===t.match&&e.startsWith(t.value)))&&s.add(n[l.text])}return[...s].sort((t,n)=>t-n)})(A,D.idx),F=M.length,W=w.length+F,B=t=>r(n.html_cols,t),C=[`<table class="lt-table"${x?` style="width:${x}"`:""}>`],z=t.LT?.plugins?.interactive&&n.interactive?.pager,P=!n._viewRows&&Array.isArray(z)&&z[0]?z[0]:0,I=(t,n)=>{const o=q(t,n);return o.length?a(o):""},K=(t,n)=>g[t]?.[n-1]??"",G=(t,n)=>n?` ${t}="${n}"`:"",J=w.map((t,n)=>((0===n&&S.length?"lt-indent ":"")+({right:"al-r",center:"al-c"}[b[n]]||"")).trimEnd()),Q=(t,n,o)=>{for(let e=1;e<=m;e++)if(!t||t.includes(e))for(const t of n||w){const n=w.indexOf(t);n>=0&&o(`${e},${n}`,t,e)}},U={},V={},X={},Y=(t,n,o,e)=>{t[n]=t[n]?t[n]+e+o:o};for(const t of j){const n=t.test&&c(t.test),o=t.rows&&!t.columns&&!n;if(o&&t.css)for(const n of t.rows)Y(X,n,t.css,";");Q(t.rows,t.columns?[].concat(t.columns):null,(e,s,l)=>{n&&!n(f[s][l-1])||(t.css&&!o&&Y(U,e,t.css,";"),t.class&&Y(V,e,t.class," "))})}const Z=(t,n)=>parseInt(t.slice(n,n+2),16),tt=t=>(t/=255)<=.04045?t/12.92:((t+.055)/1.055)**2.4,nt=t=>.2126*tt(t[0])+.7152*tt(t[1])+.0722*tt(t[2]);for(const t of(n.ops||[]).filter(t=>"color"===t.type))for(const n of[].concat(t.columns)){const o=(f[n]||[]).filter((t,n)=>u(t)&&!H.has(n+1)),e=t.palette,[s,l]=t.domain||[o.reduce((t,n)=>Math.min(t,n),1/0),o.reduce((t,n)=>Math.max(t,n),-1/0)];Q(null,[n],(n,o,r)=>{const c=f[o][r-1];if(!u(c)||H.has(r))return;const a=(e.length-1)*(l>s?Math.min(1,Math.max(0,(c-s)/(l-s))):0),i=Math.min(Math.floor(a),e.length-2),p=a-i,h=[1,3,5].map(t=>Math.round(Z(e[i],t)*(1-p)+Z(e[i+1],t)*p)),d=!1===t.contrast?"":";color:"+(nt(h)<.179?"#fff":"#000");Y(U,n,`background:rgb(${h})${d}`,";")})}_&&_.some(t=>t)&&(C.push("<colgroup>"),F&&C.push("<col>".repeat(F)),_.forEach(t=>C.push(`<col${G("style",t?`width:${t}`:"")}>`)),C.push("</colgroup>"));const ot=[["title","lt-title"],["subtitle","lt-subtitle"]].filter(([t])=>null!=O[t]&&""!==O[t]).map(([t,n])=>`<div class="${n}">${s(O[t])}${I("title",t)}</div>`);if(ot.length&&C.push('<caption class="lt-caption">',...ot,"</caption>"),C.push("<thead>"),E.length){const t='<th class="lt-spanner-empty"></th>';C.push('<tr class="lt-spanner-row">'),C.push(t.repeat(F));for(let n=0;n<w.length;){const o=E.find(t=>t.columns[0]===w[n]);o?(C.push(`<th colspan="${o.columns.length}" scope="colgroup" class="lt-spanner">${s(o.label)}${I("column_spanners",o.label)}</th>`),n+=o.columns.length):(C.push(t),n++)}C.push("</tr>")}C.push("<tr>");for(const t of M)C.push(`<th scope="col" class="lt-row-group">${s(t.label)}</th>`);w.forEach((t,o)=>C.push(`<th scope="col"${G("class",J[o])}${y[o]!==t?` title="${e(t)}"`:""}>${s(y[o])}${I("column_labels",t)}${n.types?`<br><span class="lt-type">${e(n.types[t])}</span>`:""}</th>`)),C.push("</tr></thead>");const et={};for(const t of A){if("body"!==t.location.type)continue;const n=D.idx[t.text];Q(t.location.rows,t.location.columns||[],t=>{const o=et[t]||=[];o.includes(n)||o.push(n)})}const st=(t,n)=>{C.push(`<tr${G("class",H.has(t)&&"lt-summary")}${G("style",X[t])}>`);for(let o=0;o<M.length;o++){const e=M[o];let s=n?n[o]:null;if(!n){const n=e.spans[t-1],o=(e.spans[t-2]||0)-1;s=n>0?{label:!0,open:n>1}:o>0?{fill:o}:null}s&&(s.label?C.push(`<th scope="row" class="lt-row-group${s.open?" lt-row-open":""}">${l(B(e.col),K(e.col,t))}${I("row_groups",i(f[e.col][t-1]))}</th>`):C.push(`<th class="lt-row-group"${G("rowspan",s.fill>1?s.fill:0)}></th>`))}const o=v[t-1]||0;for(let n=0;n<w.length;n++){const s=`${t},${n}`,r=w[n],c=et[s],u=V[s],p=[J[n],u].filter(Boolean).join(" ");let h=U[s]||"";0===n&&o&&(h=(h?h+";":"")+`padding-left:${o+1}em`);const d=L[r];if(d){const n=[p,d.rnd.cellClass?.(d.cfg)||""].filter(Boolean).join(" ");C.push(`<td${G("class",n)}${G("style",h)}>${d.rnd.cell(d.cfg,f,t,N)}${c?a(c.sort((t,n)=>t-n)):""}</td>`);continue}const m=i(f[r][t-1]),b=g[r][t-1],$=m!==b?` title="${e(m)}"`:"";C.push(`<td${G("class",p)}${G("style",h)}${$}>${l(B(r),b)}${c?a(c.sort((t,n)=>t-n)):""}</td>`)}C.push("</tr>")},lt=(t,n)=>`<tr class="lt-row-group"><th colspan="${W}" scope="colgroup">${l(n,t)}${I("row_groups",t)}</th></tr>`;if(C.push("<tbody>"),n._viewRows){const t=M.length?(t=>{const n=t.map(()=>[]);for(let o=0;o<M.length;o++){const e=t=>M.slice(0,o+1).map(n=>i(f[n.col][t-1])).join("\0");for(let s=0;s<t.length;){let l=s+1;const r=e(t[s]);for(;l<t.length&&e(t[l])===r;)l++;const c=l-s;n[s][o]={label:!0,open:c>1},c>1&&(n[s+1][o]={fill:c-1}),s=l}}return n})(n._viewRows.filter(t=>"number"==typeof t)):null;let o=0;for(const e of n._viewRows)e&&"object"==typeof e?C.push(lt(e.label,e.raw)):st(e,t?t[o++]:null)}else if(S.length){const t={};let n=0;for(const o of S){if(P&&n>=P)break;C.push(lt(o.label,o.raw));for(const e of o.rows)if(t[e]=1,st(e),P&&++n>=P)break}for(let o=1;o<=R&&(!P||n<P);o++)t[o]||(st(o),n++)}else{const t=P?Math.min(R,P):R;for(let n=1;n<=t;n++)st(n)}C.push("</tbody>");const rt=w.map(t=>L[t]&&L[t].rnd.foot?.(L[t].cfg,N)||""),ct=rt.some(t=>t);if(D.order.length||T.length||ct||k?.grand){const t=(t,n)=>`<tr class="${t}"><td colspan="${W}">${n}</td></tr>`;C.push('<tfoot class="lt-footer">'),k?.grand&&st(k.grand,M.map(()=>({fill:1}))),ct&&(C.push('<tr class="lt-plot-foot">'),C.push("<td></td>".repeat(F)),w.forEach((t,n)=>{const o=L[t],e=rt[n]&&o&&o.rnd.cellClass?.(o.cfg)||"",s=[J[n],e].filter(Boolean).join(" ");C.push(`<td${G("class",s)}>${rt[n]}</td>`)}),C.push("</tr>")),D.order.forEach((n,o)=>C.push(t("lt-footnote",`${a(o+1)} ${s(n)}`)));for(const n of T)C.push(t("lt-source-note",s(n)));C.push("</tfoot>")}C.push("</table>"),n._cols=w,n._display=g,n._tbl={labels:y,align:b,spanners:E,header:O,notes:T},n._groups=S.length?S:null,n._sum=k||null,n._indent=v.some(t=>t)?v:null,n._rowspan=M.length?M.map(t=>t.col):null;const at=n.wrap||{},it=["lt-wrap"].concat(at.class||[]).join(" "),ut=Object.keys(at).filter(t=>"class"!==t).map(t=>G(t,e(at[t]))).join(""),ft=n.rules?`<style>@scope{:scope{${[].concat(n.rules).join("")}}}</style>`:"";return`<div${G("class",it)}${ut}>${C.join("")}${ft}</div>`}const _=t.LT?.plugins||{},x=t.LT?.onMount||[],v=(t,n)=>{t._ltSpec=n;const o=t.tHead&&[...t.tHead.rows].pop(),e=(n._rowspan||[]).length;if(o){const s=t._ltHead={};(n._cols||[]).forEach((t,n)=>s[t]=o.cells[e+n])}return(t=>{const n=(t,n)=>{t.altKey&&n.classList.toggle("lt-raw")};t.onclick=o=>{1===o.detail&&n(o,t)},t.ondblclick=o=>{n(o,t.ownerDocument.documentElement)}})(t),x.forEach(o=>o(t,n)),t},S=t.LT?.d||{},M=(t,o)=>{o.data_key&&(o.data={...S[o.data_key]}),t.insertAdjacentHTML("afterend",y(o)),v(n(t.nextElementSibling,"table"),o)},j={push:t=>M(t.s,t.d)};(t.LT?.q||[]).forEach(j.push),t.LT={build:t=>M(document.currentScript,t),render:(t,o)=>(t.innerHTML=y(o),v(n(t,"table"),o)),refresh:t=>{const o=t?._ltSpec,e=t?.closest(".lt-wrap");if(!o||!e)return;e.insertAdjacentHTML("afterend",y(o));const s=e.nextElementSibling;return e.remove(),v(n(s,"table"),o)},buildHtml:y,plugins:_,onMount:x,cells:o,q:j,d:S,$:n,$$:(t,n)=>t.querySelectorAll(n),on:(t,n,o,e)=>t.addEventListener(n,o,e),off:(t,n,o)=>t.removeEventListener(n,o),numCol:p,dateFmt:b,asFn:c}})(window);



# Example 2 ----------------------------------
# paired tests: `group` identifies the pairs, here a made-up patient id, and
# the data must hold complete pairs, one row per treatment per patient
trial_paired <- trial[c("trt", "marker", "response")]
trial_paired$id <- ave(seq_len(nrow(trial)), trial$trt, FUN = seq_along)
trial_paired <- trial_paired[complete.cases(trial_paired), ]
pair_size <- ave(trial_paired$id, trial_paired$id, FUN = length)
trial_paired <- trial_paired[pair_size == 2, ]

trial_paired |>
  tbl_summary(
    by = trt,
    include = c(marker, response),
    label = list(
      marker = "Marker Level (ng/mL)",
      response = "Tumor Response"
    ),
    missing = "no"
  ) |>
  add_p(
    test = list(marker ~ "paired.wilcox.test", response ~ "mcnemar.test"),
    group = id
  )


.lt-wrap{margin:1em auto;overflow-x:auto}.lt-table{--bg:4px solid transparent;--bd:1.5px solid #888;& th,& td{padding:5px}border-collapse:separate;caption-side:top;border-spacing:0;border-top:var(--bd);border-bottom:var(--bd);margin:auto;& caption{text-align:center;border-top:var(--bd);padding:.5em;& .lt-title{font-size:1.2em}& .lt-subtitle{font-size:.9em}}& th{font-weight:400}& tbody{& :not(:last-child) :is(td,th){border-bottom:1px solid #ddd}& .lt-row-group :is(td,th){border-bottom:1.5px solid #ddd}& .lt-row-group{text-align:left;&.lt-row-open{border-bottom-color:#0000}}& tr:not(:has(~tr th.lt-row-group)) th.lt-row-group{border-bottom:none}}& thead th{border-bottom:1px solid #888;&:not(:first-child){border-left:var(--bg)}&:not(:last-child){border-right:var(--bg)}}& thead{z-index:2;background:canvas;position:sticky;top:0}& .lt-type{opacity:.6;font-size:.8em}& .lt-indent{padding-left:1em}& .lt-spanner-row{& .lt-spanner{text-align:center;border-bottom:1px solid #bbb}& .lt-spanner-empty{border-bottom:none}}& .lt-summary{font-weight:700}& .lt-footer{& .lt-summary :is(td,th){border-top:1px solid #888}& .lt-footnote:not(.lt-footnote+*) td{border-top:1px solid #aaa}& .lt-source-note:first-child td{border-top:1px dashed #aaa}& .lt-source-note{font-style:italic}}& .lt-footnote,& .lt-source-note,& .lti-pager-row{font-size:.85em}& .al-r{text-align:right}& .al-c{text-align:center}& .lt-fnref{color:#06c;&:before{content:" ["}&:after{content:"]"}}}.lt-raw [title]:after{content:" (" attr(title) ")";background:#ffffe0;font-size:.85em}

((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
{
  "data": {
    "label": ["Marker Level (ng/mL)", "Tumor Response"],
    "stat_1": ["0.67 (0.39, 1.14)", "19 (24%)"],
    "stat_2": ["0.66 (0.27, 1.35)", "22 (28%)"],
    "p.value": ["0.6", "0.7"]
  },
  "ops": [
    {
      "type": "label",
      "labels": {
        "label": ["<strong>Characteristic</strong>"],
        "stat_1": ["<strong>Drug A</strong><br>N = 79"],
        "stat_2": ["<strong>Drug B</strong><br>N = 79"],
        "p.value": ["<strong>p-value</strong>"]
      }
    },
    {
      "type": "align",
      "columns": ["label"],
      "align": "left"
    },
    {
      "type": "align",
      "columns": ["stat_1", "stat_2", "p.value"],
      "align": "center"
    }
  ],
  "auto_format": false,
  "auto_label": false,
  "footnotes": [
    {
      "text": ["Median (Q1, Q3); n (%)"],
      "location": {
        "type": "column_labels",
        "columns": ["stat_1", "stat_2"]
      }
    },
    {
      "text": ["Wilcoxon signed rank test with continuity correction; McNemar's Chi-squared test with continuity correction"],
      "location": {
        "type": "column_labels",
        "columns": ["p.value"]
      }
    }
  ]
}
})
(t=>{"use strict";if(t.LT?.buildHtml)return;const n=(t,n)=>t.querySelector(n),o=t.LT?.cells||{},e=t=>String(t).replace(/&/g,"&amp;").replace(/[<]/g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"),s=t=>Array.isArray(t)?String(t[0]??""):e(t),l=(t,n)=>t?String(n??""):e(n),r=(t,n)=>!0===t||Array.isArray(t)&&t.includes(n),c=t=>"string"==typeof t?new Function(`return (${t})`)():t,a=t=>`<sup class="lt-fnref">${[].concat(t)}</sup>`,i=t=>t===1/0?"∞":t===-1/0?"-∞":String(t??""),u=t=>"number"==typeof t&&isFinite(t),f=t=>u(t)||Math.abs(t)===1/0,p=t=>t?.length&&"number"==typeof t.find(t=>null!=t),h=t=>(t.columns||Object.keys(t.data||{})).filter(n=>n in(t.data||{})),d=(t,n)=>{let o=n;for(const e of t)"label"===e.type&&null!=e.labels?.[n]&&(o=e.labels[n]);return o};function g(t,n,o,e){if(t===1/0)return"∞";if(t===-1/0)return"−∞";if(!u(t))return null;let s=null!=e?function(t){if(!/e/i.test(t))return t;const[,n,o,e="",s]=t.match(/^(-?)(\d+)(?:\.(\d+))?e([+-]?\d+)$/i),l=+s,r=o+e,c=o.length+l;let a;return a=c<=0?`0.${"0".repeat(-c)}${r}`:c>=r.length?r+"0".repeat(c-r.length):`${r.slice(0,c)}.${r.slice(c)}`,n+a}(t.toPrecision(e)):null!=n?t.toFixed(n):String(t);if(/^-0(\.0+)?$/.test(s)&&(s=s.slice(1)),o){const t=s.split(".");t[0]=t[0].replace(/\B(?=(\d{3})+(?!\d))/g,o),s=t.join(".")}return"-"===s[0]&&(s=`−${s.slice(1)}`),null!=n||o||null!=e?s:null}function m(t,n){if(!n)return t.filter(t=>""!==t).join(" ");let o=n,e="";for(;o;){const n=o.match(/<<(.*?)>>/);if(!n){e+=w(o,t);break}n.index>0&&(e+=w(o.slice(0,n.index),t));const s=n[1],l=[...s.matchAll(/\{(\d+)\}/g)].map(t=>+t[1]);l.length&&!l.every(n=>""!==t[n-1])||(e+=w(s,t)),o=o.slice(n.index+n[0].length)}return e}function w(t,n){return n.forEach((n,o)=>t=t.split(`{${o+1}}`).join(n)),t}const b=t=>{const n=t?.filter(t=>null!=t&&!isNaN(t));return n?.length&&n.every(t=>t instanceof Date)?t=>isNaN(t)?"":t.toLocaleString("sv"):null};function $(t){const n=t.data||{},o=t.ops||[],e=h(t),s=e.length?n[e[0]].length:0,l={};for(const t of e)l[t]=n[t].map(i);!function(t,n,o){if(!1===t.auto_format)return;const e=t.data||{},s=t.ops||[],l=h(t);for(const t of l){const o=b(e[t]);o&&e[t].forEach((e,s)=>{null!=e&&(n[t][s]=o(e))})}const r=new Set;for(const t of s)if("fmt_number"===t.type)for(const n of t.columns||l)r.add(n);for(const t of l){if(r.has(t))continue;const l=e[t];if(!p(l))continue;const c=d(s,t),a=/%|[ _](pct|percent)$/i.test(c);if(/year/i.test(c)&&l.every(t=>null==t||/^\d{4}$/.test(String(t))))continue;let i=0,h=0;for(const t of l){if(!u(t))continue;const n=Math.abs(a?100*t:t),o=n<1?0:Math.floor(Math.log10(n))+1;o>i&&(i=o);const e=String(t).match(/\.(\d+)/);if(!e)continue;const s=e[1].replace(/0+$/,"").length-(a?2:0);s>h&&(h=s)}h=Math.min(h,Math.max(4-i,0));for(let e=0;e<o;e++){const o=l[e];if(!f(o))continue;const s=g(a?100*o:o,h," ");null!=s&&(n[t][e]=s+(a?"%":""))}}}(t,l,s);const r=(t,o)=>{for(const e of t)if(n[e])for(let t=0;t<s;t++)o(e,t,n[e][t])};for(const t of o){const n=t.columns||e;switch(t.type){case"fmt_number":{const o=t.transform&&c(t.transform);r(n,(n,e,s)=>{if(!f(s))return;const r=!0===t.percent?+(100*s).toPrecision(15):s,c=t.percent?"%":"",a=g(r,t.decimals,t.big_mark??"",t.sig_digits),i=t.prefix||"",u=(t.suffix||"")+c,p=null!=a?i+a+u:i||u?i+String(r)+u:null;if(null!=p){const t=o?o(s,p):p;null!=t&&(l[n][e]=String(t))}});break}case"fmt_date":r(n,(n,o,e)=>{if(null==e)return;const s=e instanceof Date?e:new Date(/^\d{4}-\d\d-\d\d$/.test(e)?e+"T00:00":e);isNaN(s)||(l[n][o]=t.method?s[t.method]():t.options?s.toLocaleDateString(t.locale,t.options):s.toLocaleDateString(t.locale))});break;case"sub":r(n,(n,o,e)=>{null!=t.small&&u(e)&&0!==e&&Math.abs(e)<t.small?l[n][o]=t.small_text??`<${t.small}`:null!=t.zero&&0===e?l[n][o]=t.zero:null!=t.missing&&null==e&&(l[n][o]=t.missing)});break;case"merge":{const n=t.columns;if(!n||n.length<2)break;const o=n[0];for(let e=0;e<s;e++){const s=n.map(t=>l[t]?.[e]??"");l[o][e]=m(s,t.pattern)}break}}}const a=void 0===t.missing?"—":t.missing;if(a)for(const t of e)for(let o=0;o<s;o++)null==n[t][o]&&""===l[t][o]&&(l[t][o]=a);return{display:l,nRow:s}}function y(n){!function(t){if(!1===t.sort||!t.row_group)return;const n=t.data||{},o=[].concat(t.row_group),e=h(t),s=e.length?n[e[0]].length:0;if(!s)return;const l=Array.from({length:s},(t,n)=>n),r=(t.ops||[]).find(t=>"summary"===t.type),c=new Array(s).fill(0);for(const t of r?.rows||[])c[t-1]=1;r?.grand&&(c[r.grand-1]=2),l.sort((t,e)=>{for(const s of o){const o=n[s]?.[t],l=n[s]?.[e];if(o!=l){if(null==o)return 1;if(null==l)return-1;if(o<l)return-1;if(o>l)return 1}}return c[t]-c[e]});for(const t of e)n[t]=l.map(o=>n[t][o]);const a=new Array(s);for(let t=0;t<s;t++)a[l[t]]=t+1;for(const n of t.ops||[])n.rows&&(n.rows=n.rows.map(t=>a[t-1])),n.grand&&(n.grand=a[n.grand-1])}(n),function(t){const n=t.data||(t.data={}),o=n[h(t)[0]]?.length||0;for(const e of t.ops||[])"add_col"===e.type&&e.column&&!(e.column in n)&&(n[e.column]=new Array(o).fill(e.value??""),t.columns&&!t.columns.includes(e.column)&&(t.columns=[...t.columns,e.column]))}(n);const f=n.data||{},{display:g,nRow:m}=$(n),{visible:w,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:S,rowSpans:M,styles:j,spanners:E,cellMap:L,sum:k,footnotes:A,notes:T,header:O}=function(t){const n=t.data||{},e=t.ops||[],s=h(t),l=e.find(t=>"summary"===t.type),c=(s.length?n[s[0]].length:0)-(l?.grand?1:0),a=(t,n)=>{for(const o of e)o.type===t&&n(o)};let u="string"==typeof t.row_group;const f=Array.isArray(t.row_group)?t.row_group:t.row_group?[t.row_group]:[];u||1!==f.length||!1===t.auto_sep||p(n[f[0]])||!n[f[0]]?.some(t=>(t+"").length>20)||(u=!0);const g=new Set;for(const t of f)g.add(t);a("merge",t=>{!1!==t.hide&&t.columns&&t.columns.slice(1).forEach(t=>g.add(t))}),a("hide",t=>(t.columns||[]).forEach(t=>g.add(t)));let m=s.filter(t=>!g.has(t));a("move",t=>{const n=(t.columns||[]).filter(t=>m.includes(t));if(!n.length)return;const o=m.filter(t=>!n.includes(t));if(null==t.after)m=[...n,...o];else{const e=o.indexOf(t.after);e>=0&&(m=[...o.slice(0,e+1),...n,...o.slice(e+1)])}});const w=(t,n,o)=>{const e=m.indexOf(n);e>=0&&(t[e]=o)},b=m.map(t=>p(n[t])?"right":"left");a("align",t=>{for(const n of t.columns||[])w(b,n,t.align)});const $=n=>!1===t.auto_label?n:n.replace(/[._]/g," "),y=m.map($);let _,x;a("label",t=>{for(const[n,o]of Object.entries(t.labels||{}))w(y,n,o)}),a("width",t=>{if(t.table&&(x=t.table),t.widths){_||(_=m.map(()=>""));for(const[n,o]of Object.entries(t.widths))w(_,n,o)}});const v=new Array(c).fill(0);a("indent",t=>{if(t.rows)for(const n of t.rows)v[n-1]=t.level??1});const S=t=>{const n=[];for(let o=0;o<c;){const e=i(t[o]),s=[o+1];for(;++o<c&&i(t[o])===e;)s.push(o+1);n.push({label:e,rows:s})}return n};let M=[];if(u&&f.length&&n[f[0]]){const o=r(t.html_cols,f[0]);M.push(...S(n[f[0]]).map(t=>({...t,raw:o})))}a("row_group",t=>M.push({label:t.label,rows:t.rows})),a("group_order",t=>{if(!M.length)return;const n=[],o=[];for(const o of t.order||[]){const t=M.find(t=>t.label===o);t&&n.push(t)}for(const t of M)n.includes(t)||o.push(t);M=[...n,...o]});const j=[];if(!u&&f.length)for(const t of f){const o=new Array(c).fill(0);for(const e of S(n[t]||[]))o[e.rows[0]-1]=e.rows.length;j.push({col:t,label:d(e,t),spans:o})}const E=e.filter(t=>"style"===t.type);let L=(t.spanners||[]).map(t=>{const n=t.columns.slice().sort((t,n)=>m.indexOf(t)-m.indexOf(n));return{...t,columns:n}});if(t.auto_span){const n="string"==typeof t.auto_span?new RegExp(t.auto_span):/[._]/;L=[...L];for(let t=0;t<m.length;){const o=m[t].match(n);if(!o){t++;continue}const e=m[t].slice(0,o.index);let s=t+1;for(;s<m.length;){const t=m[s].match(n);if(!t||m[s].slice(0,t.index)!==e)break;s++}if(s-t>=2){L.push({label:e,columns:m.slice(t,s)});for(let o=t;o<s;o++){const t=m[o].match(n);t&&(y[o]=$(m[o].slice(t.index+t[0].length)))}}t=s}}const k={};for(const t of e){const n=o[t.type];if(!n)continue;const e=n.resolve(t)||{};for(const t of Object.keys(e))k[t]={rnd:n,cfg:e[t]}}return{visible:m,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:M,rowSpans:j,styles:E,spanners:L,cellMap:k,sum:l&&{by:l.by,rows:l.rows||[],grand:l.grand},footnotes:t.footnotes||[],notes:t.notes||[],header:t.header||{},nRow:c}}(n),H=new Set(k?[...k.rows,k.grand]:[]),R=m-(k?.grand?1:0),N={esc:e,isNum:u,str:i},D=function(t){const n=[],o={};return t.forEach(t=>{null==o[t.text]&&(o[t.text]=n.length+1,n.push(t.text))}),{order:n,idx:o}}(A),q=((t,n)=>(o,e)=>{const s=new Set;for(const l of t){const t=l.location;t.type===o&&("title"===o?t.group===e:"column_labels"===o?t.columns.includes(e):"column_spanners"===o?t.spanners.includes(e):"row_groups"===o&&("all"===t.match||"exact"===t.match&&t.values.includes(e)||"starts_with"===t.match&&e.startsWith(t.value)))&&s.add(n[l.text])}return[...s].sort((t,n)=>t-n)})(A,D.idx),F=M.length,W=w.length+F,B=t=>r(n.html_cols,t),C=[`<table class="lt-table"${x?` style="width:${x}"`:""}>`],z=t.LT?.plugins?.interactive&&n.interactive?.pager,P=!n._viewRows&&Array.isArray(z)&&z[0]?z[0]:0,I=(t,n)=>{const o=q(t,n);return o.length?a(o):""},K=(t,n)=>g[t]?.[n-1]??"",G=(t,n)=>n?` ${t}="${n}"`:"",J=w.map((t,n)=>((0===n&&S.length?"lt-indent ":"")+({right:"al-r",center:"al-c"}[b[n]]||"")).trimEnd()),Q=(t,n,o)=>{for(let e=1;e<=m;e++)if(!t||t.includes(e))for(const t of n||w){const n=w.indexOf(t);n>=0&&o(`${e},${n}`,t,e)}},U={},V={},X={},Y=(t,n,o,e)=>{t[n]=t[n]?t[n]+e+o:o};for(const t of j){const n=t.test&&c(t.test),o=t.rows&&!t.columns&&!n;if(o&&t.css)for(const n of t.rows)Y(X,n,t.css,";");Q(t.rows,t.columns?[].concat(t.columns):null,(e,s,l)=>{n&&!n(f[s][l-1])||(t.css&&!o&&Y(U,e,t.css,";"),t.class&&Y(V,e,t.class," "))})}const Z=(t,n)=>parseInt(t.slice(n,n+2),16),tt=t=>(t/=255)<=.04045?t/12.92:((t+.055)/1.055)**2.4,nt=t=>.2126*tt(t[0])+.7152*tt(t[1])+.0722*tt(t[2]);for(const t of(n.ops||[]).filter(t=>"color"===t.type))for(const n of[].concat(t.columns)){const o=(f[n]||[]).filter((t,n)=>u(t)&&!H.has(n+1)),e=t.palette,[s,l]=t.domain||[o.reduce((t,n)=>Math.min(t,n),1/0),o.reduce((t,n)=>Math.max(t,n),-1/0)];Q(null,[n],(n,o,r)=>{const c=f[o][r-1];if(!u(c)||H.has(r))return;const a=(e.length-1)*(l>s?Math.min(1,Math.max(0,(c-s)/(l-s))):0),i=Math.min(Math.floor(a),e.length-2),p=a-i,h=[1,3,5].map(t=>Math.round(Z(e[i],t)*(1-p)+Z(e[i+1],t)*p)),d=!1===t.contrast?"":";color:"+(nt(h)<.179?"#fff":"#000");Y(U,n,`background:rgb(${h})${d}`,";")})}_&&_.some(t=>t)&&(C.push("<colgroup>"),F&&C.push("<col>".repeat(F)),_.forEach(t=>C.push(`<col${G("style",t?`width:${t}`:"")}>`)),C.push("</colgroup>"));const ot=[["title","lt-title"],["subtitle","lt-subtitle"]].filter(([t])=>null!=O[t]&&""!==O[t]).map(([t,n])=>`<div class="${n}">${s(O[t])}${I("title",t)}</div>`);if(ot.length&&C.push('<caption class="lt-caption">',...ot,"</caption>"),C.push("<thead>"),E.length){const t='<th class="lt-spanner-empty"></th>';C.push('<tr class="lt-spanner-row">'),C.push(t.repeat(F));for(let n=0;n<w.length;){const o=E.find(t=>t.columns[0]===w[n]);o?(C.push(`<th colspan="${o.columns.length}" scope="colgroup" class="lt-spanner">${s(o.label)}${I("column_spanners",o.label)}</th>`),n+=o.columns.length):(C.push(t),n++)}C.push("</tr>")}C.push("<tr>");for(const t of M)C.push(`<th scope="col" class="lt-row-group">${s(t.label)}</th>`);w.forEach((t,o)=>C.push(`<th scope="col"${G("class",J[o])}${y[o]!==t?` title="${e(t)}"`:""}>${s(y[o])}${I("column_labels",t)}${n.types?`<br><span class="lt-type">${e(n.types[t])}</span>`:""}</th>`)),C.push("</tr></thead>");const et={};for(const t of A){if("body"!==t.location.type)continue;const n=D.idx[t.text];Q(t.location.rows,t.location.columns||[],t=>{const o=et[t]||=[];o.includes(n)||o.push(n)})}const st=(t,n)=>{C.push(`<tr${G("class",H.has(t)&&"lt-summary")}${G("style",X[t])}>`);for(let o=0;o<M.length;o++){const e=M[o];let s=n?n[o]:null;if(!n){const n=e.spans[t-1],o=(e.spans[t-2]||0)-1;s=n>0?{label:!0,open:n>1}:o>0?{fill:o}:null}s&&(s.label?C.push(`<th scope="row" class="lt-row-group${s.open?" lt-row-open":""}">${l(B(e.col),K(e.col,t))}${I("row_groups",i(f[e.col][t-1]))}</th>`):C.push(`<th class="lt-row-group"${G("rowspan",s.fill>1?s.fill:0)}></th>`))}const o=v[t-1]||0;for(let n=0;n<w.length;n++){const s=`${t},${n}`,r=w[n],c=et[s],u=V[s],p=[J[n],u].filter(Boolean).join(" ");let h=U[s]||"";0===n&&o&&(h=(h?h+";":"")+`padding-left:${o+1}em`);const d=L[r];if(d){const n=[p,d.rnd.cellClass?.(d.cfg)||""].filter(Boolean).join(" ");C.push(`<td${G("class",n)}${G("style",h)}>${d.rnd.cell(d.cfg,f,t,N)}${c?a(c.sort((t,n)=>t-n)):""}</td>`);continue}const m=i(f[r][t-1]),b=g[r][t-1],$=m!==b?` title="${e(m)}"`:"";C.push(`<td${G("class",p)}${G("style",h)}${$}>${l(B(r),b)}${c?a(c.sort((t,n)=>t-n)):""}</td>`)}C.push("</tr>")},lt=(t,n)=>`<tr class="lt-row-group"><th colspan="${W}" scope="colgroup">${l(n,t)}${I("row_groups",t)}</th></tr>`;if(C.push("<tbody>"),n._viewRows){const t=M.length?(t=>{const n=t.map(()=>[]);for(let o=0;o<M.length;o++){const e=t=>M.slice(0,o+1).map(n=>i(f[n.col][t-1])).join("\0");for(let s=0;s<t.length;){let l=s+1;const r=e(t[s]);for(;l<t.length&&e(t[l])===r;)l++;const c=l-s;n[s][o]={label:!0,open:c>1},c>1&&(n[s+1][o]={fill:c-1}),s=l}}return n})(n._viewRows.filter(t=>"number"==typeof t)):null;let o=0;for(const e of n._viewRows)e&&"object"==typeof e?C.push(lt(e.label,e.raw)):st(e,t?t[o++]:null)}else if(S.length){const t={};let n=0;for(const o of S){if(P&&n>=P)break;C.push(lt(o.label,o.raw));for(const e of o.rows)if(t[e]=1,st(e),P&&++n>=P)break}for(let o=1;o<=R&&(!P||n<P);o++)t[o]||(st(o),n++)}else{const t=P?Math.min(R,P):R;for(let n=1;n<=t;n++)st(n)}C.push("</tbody>");const rt=w.map(t=>L[t]&&L[t].rnd.foot?.(L[t].cfg,N)||""),ct=rt.some(t=>t);if(D.order.length||T.length||ct||k?.grand){const t=(t,n)=>`<tr class="${t}"><td colspan="${W}">${n}</td></tr>`;C.push('<tfoot class="lt-footer">'),k?.grand&&st(k.grand,M.map(()=>({fill:1}))),ct&&(C.push('<tr class="lt-plot-foot">'),C.push("<td></td>".repeat(F)),w.forEach((t,n)=>{const o=L[t],e=rt[n]&&o&&o.rnd.cellClass?.(o.cfg)||"",s=[J[n],e].filter(Boolean).join(" ");C.push(`<td${G("class",s)}>${rt[n]}</td>`)}),C.push("</tr>")),D.order.forEach((n,o)=>C.push(t("lt-footnote",`${a(o+1)} ${s(n)}`)));for(const n of T)C.push(t("lt-source-note",s(n)));C.push("</tfoot>")}C.push("</table>"),n._cols=w,n._display=g,n._tbl={labels:y,align:b,spanners:E,header:O,notes:T},n._groups=S.length?S:null,n._sum=k||null,n._indent=v.some(t=>t)?v:null,n._rowspan=M.length?M.map(t=>t.col):null;const at=n.wrap||{},it=["lt-wrap"].concat(at.class||[]).join(" "),ut=Object.keys(at).filter(t=>"class"!==t).map(t=>G(t,e(at[t]))).join(""),ft=n.rules?`<style>@scope{:scope{${[].concat(n.rules).join("")}}}</style>`:"";return`<div${G("class",it)}${ut}>${C.join("")}${ft}</div>`}const _=t.LT?.plugins||{},x=t.LT?.onMount||[],v=(t,n)=>{t._ltSpec=n;const o=t.tHead&&[...t.tHead.rows].pop(),e=(n._rowspan||[]).length;if(o){const s=t._ltHead={};(n._cols||[]).forEach((t,n)=>s[t]=o.cells[e+n])}return(t=>{const n=(t,n)=>{t.altKey&&n.classList.toggle("lt-raw")};t.onclick=o=>{1===o.detail&&n(o,t)},t.ondblclick=o=>{n(o,t.ownerDocument.documentElement)}})(t),x.forEach(o=>o(t,n)),t},S=t.LT?.d||{},M=(t,o)=>{o.data_key&&(o.data={...S[o.data_key]}),t.insertAdjacentHTML("afterend",y(o)),v(n(t.nextElementSibling,"table"),o)},j={push:t=>M(t.s,t.d)};(t.LT?.q||[]).forEach(j.push),t.LT={build:t=>M(document.currentScript,t),render:(t,o)=>(t.innerHTML=y(o),v(n(t,"table"),o)),refresh:t=>{const o=t?._ltSpec,e=t?.closest(".lt-wrap");if(!o||!e)return;e.insertAdjacentHTML("afterend",y(o));const s=e.nextElementSibling;return e.remove(),v(n(s,"table"),o)},buildHtml:y,plugins:_,onMount:x,cells:o,q:j,d:S,$:n,$$:(t,n)=>t.querySelectorAll(n),on:(t,n,o,e)=>t.addEventListener(n,o,e),off:(t,n,o)=>t.removeEventListener(n,o),numCol:p,dateFmt:b,asFn:c}})(window);



# Example 3 ----------------------------------
# a custom test function
ttest_common_variance <- function(data, variable, by, ...) {
  res <- t.test(data[[variable]] ~ as.factor(data[[by]]), var.equal = TRUE)
  list(p.value = res$p.value, method = "t-test with equal variances")
}

trial |>
  tbl_summary(by = trt, include = c(age, marker), missing = "no") |>
  add_p(test = all_continuous() ~ ttest_common_variance)


.lt-wrap{margin:1em auto;overflow-x:auto}.lt-table{--bg:4px solid transparent;--bd:1.5px solid #888;& th,& td{padding:5px}border-collapse:separate;caption-side:top;border-spacing:0;border-top:var(--bd);border-bottom:var(--bd);margin:auto;& caption{text-align:center;border-top:var(--bd);padding:.5em;& .lt-title{font-size:1.2em}& .lt-subtitle{font-size:.9em}}& th{font-weight:400}& tbody{& :not(:last-child) :is(td,th){border-bottom:1px solid #ddd}& .lt-row-group :is(td,th){border-bottom:1.5px solid #ddd}& .lt-row-group{text-align:left;&.lt-row-open{border-bottom-color:#0000}}& tr:not(:has(~tr th.lt-row-group)) th.lt-row-group{border-bottom:none}}& thead th{border-bottom:1px solid #888;&:not(:first-child){border-left:var(--bg)}&:not(:last-child){border-right:var(--bg)}}& thead{z-index:2;background:canvas;position:sticky;top:0}& .lt-type{opacity:.6;font-size:.8em}& .lt-indent{padding-left:1em}& .lt-spanner-row{& .lt-spanner{text-align:center;border-bottom:1px solid #bbb}& .lt-spanner-empty{border-bottom:none}}& .lt-summary{font-weight:700}& .lt-footer{& .lt-summary :is(td,th){border-top:1px solid #888}& .lt-footnote:not(.lt-footnote+*) td{border-top:1px solid #aaa}& .lt-source-note:first-child td{border-top:1px dashed #aaa}& .lt-source-note{font-style:italic}}& .lt-footnote,& .lt-source-note,& .lti-pager-row{font-size:.85em}& .al-r{text-align:right}& .al-c{text-align:center}& .lt-fnref{color:#06c;&:before{content:" ["}&:after{content:"]"}}}.lt-raw [title]:after{content:" (" attr(title) ")";background:#ffffe0;font-size:.85em}

((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
{
  "data": {
    "label": ["Age", "Marker Level (ng/mL)"],
    "stat_1": ["59 (51, 66)", "0.72 (0.39, 1.19)"],
    "stat_2": ["62 (54, 71)", "0.68 (0.29, 1.25)"],
    "p.value": ["0.042", "0.5"]
  },
  "ops": [
    {
      "type": "label",
      "labels": {
        "label": ["<strong>Characteristic</strong>"],
        "stat_1": ["<strong>Drug A</strong><br>N = 95"],
        "stat_2": ["<strong>Drug B</strong><br>N = 105"],
        "p.value": ["<strong>p-value</strong>"]
      }
    },
    {
      "type": "align",
      "columns": ["label"],
      "align": "left"
    },
    {
      "type": "align",
      "columns": ["stat_1", "stat_2", "p.value"],
      "align": "center"
    }
  ],
  "auto_format": false,
  "auto_label": false,
  "footnotes": [
    {
      "text": ["Median (Q1, Q3)"],
      "location": {
        "type": "column_labels",
        "columns": ["stat_1", "stat_2"]
      }
    },
    {
      "text": ["t-test with equal variances"],
      "location": {
        "type": "column_labels",
        "columns": ["p.value"]
      }
    }
  ]
}
})
(t=>{"use strict";if(t.LT?.buildHtml)return;const n=(t,n)=>t.querySelector(n),o=t.LT?.cells||{},e=t=>String(t).replace(/&/g,"&amp;").replace(/[<]/g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"),s=t=>Array.isArray(t)?String(t[0]??""):e(t),l=(t,n)=>t?String(n??""):e(n),r=(t,n)=>!0===t||Array.isArray(t)&&t.includes(n),c=t=>"string"==typeof t?new Function(`return (${t})`)():t,a=t=>`<sup class="lt-fnref">${[].concat(t)}</sup>`,i=t=>t===1/0?"∞":t===-1/0?"-∞":String(t??""),u=t=>"number"==typeof t&&isFinite(t),f=t=>u(t)||Math.abs(t)===1/0,p=t=>t?.length&&"number"==typeof t.find(t=>null!=t),h=t=>(t.columns||Object.keys(t.data||{})).filter(n=>n in(t.data||{})),d=(t,n)=>{let o=n;for(const e of t)"label"===e.type&&null!=e.labels?.[n]&&(o=e.labels[n]);return o};function g(t,n,o,e){if(t===1/0)return"∞";if(t===-1/0)return"−∞";if(!u(t))return null;let s=null!=e?function(t){if(!/e/i.test(t))return t;const[,n,o,e="",s]=t.match(/^(-?)(\d+)(?:\.(\d+))?e([+-]?\d+)$/i),l=+s,r=o+e,c=o.length+l;let a;return a=c<=0?`0.${"0".repeat(-c)}${r}`:c>=r.length?r+"0".repeat(c-r.length):`${r.slice(0,c)}.${r.slice(c)}`,n+a}(t.toPrecision(e)):null!=n?t.toFixed(n):String(t);if(/^-0(\.0+)?$/.test(s)&&(s=s.slice(1)),o){const t=s.split(".");t[0]=t[0].replace(/\B(?=(\d{3})+(?!\d))/g,o),s=t.join(".")}return"-"===s[0]&&(s=`−${s.slice(1)}`),null!=n||o||null!=e?s:null}function m(t,n){if(!n)return t.filter(t=>""!==t).join(" ");let o=n,e="";for(;o;){const n=o.match(/<<(.*?)>>/);if(!n){e+=w(o,t);break}n.index>0&&(e+=w(o.slice(0,n.index),t));const s=n[1],l=[...s.matchAll(/\{(\d+)\}/g)].map(t=>+t[1]);l.length&&!l.every(n=>""!==t[n-1])||(e+=w(s,t)),o=o.slice(n.index+n[0].length)}return e}function w(t,n){return n.forEach((n,o)=>t=t.split(`{${o+1}}`).join(n)),t}const b=t=>{const n=t?.filter(t=>null!=t&&!isNaN(t));return n?.length&&n.every(t=>t instanceof Date)?t=>isNaN(t)?"":t.toLocaleString("sv"):null};function $(t){const n=t.data||{},o=t.ops||[],e=h(t),s=e.length?n[e[0]].length:0,l={};for(const t of e)l[t]=n[t].map(i);!function(t,n,o){if(!1===t.auto_format)return;const e=t.data||{},s=t.ops||[],l=h(t);for(const t of l){const o=b(e[t]);o&&e[t].forEach((e,s)=>{null!=e&&(n[t][s]=o(e))})}const r=new Set;for(const t of s)if("fmt_number"===t.type)for(const n of t.columns||l)r.add(n);for(const t of l){if(r.has(t))continue;const l=e[t];if(!p(l))continue;const c=d(s,t),a=/%|[ _](pct|percent)$/i.test(c);if(/year/i.test(c)&&l.every(t=>null==t||/^\d{4}$/.test(String(t))))continue;let i=0,h=0;for(const t of l){if(!u(t))continue;const n=Math.abs(a?100*t:t),o=n<1?0:Math.floor(Math.log10(n))+1;o>i&&(i=o);const e=String(t).match(/\.(\d+)/);if(!e)continue;const s=e[1].replace(/0+$/,"").length-(a?2:0);s>h&&(h=s)}h=Math.min(h,Math.max(4-i,0));for(let e=0;e<o;e++){const o=l[e];if(!f(o))continue;const s=g(a?100*o:o,h," ");null!=s&&(n[t][e]=s+(a?"%":""))}}}(t,l,s);const r=(t,o)=>{for(const e of t)if(n[e])for(let t=0;t<s;t++)o(e,t,n[e][t])};for(const t of o){const n=t.columns||e;switch(t.type){case"fmt_number":{const o=t.transform&&c(t.transform);r(n,(n,e,s)=>{if(!f(s))return;const r=!0===t.percent?+(100*s).toPrecision(15):s,c=t.percent?"%":"",a=g(r,t.decimals,t.big_mark??"",t.sig_digits),i=t.prefix||"",u=(t.suffix||"")+c,p=null!=a?i+a+u:i||u?i+String(r)+u:null;if(null!=p){const t=o?o(s,p):p;null!=t&&(l[n][e]=String(t))}});break}case"fmt_date":r(n,(n,o,e)=>{if(null==e)return;const s=e instanceof Date?e:new Date(/^\d{4}-\d\d-\d\d$/.test(e)?e+"T00:00":e);isNaN(s)||(l[n][o]=t.method?s[t.method]():t.options?s.toLocaleDateString(t.locale,t.options):s.toLocaleDateString(t.locale))});break;case"sub":r(n,(n,o,e)=>{null!=t.small&&u(e)&&0!==e&&Math.abs(e)<t.small?l[n][o]=t.small_text??`<${t.small}`:null!=t.zero&&0===e?l[n][o]=t.zero:null!=t.missing&&null==e&&(l[n][o]=t.missing)});break;case"merge":{const n=t.columns;if(!n||n.length<2)break;const o=n[0];for(let e=0;e<s;e++){const s=n.map(t=>l[t]?.[e]??"");l[o][e]=m(s,t.pattern)}break}}}const a=void 0===t.missing?"—":t.missing;if(a)for(const t of e)for(let o=0;o<s;o++)null==n[t][o]&&""===l[t][o]&&(l[t][o]=a);return{display:l,nRow:s}}function y(n){!function(t){if(!1===t.sort||!t.row_group)return;const n=t.data||{},o=[].concat(t.row_group),e=h(t),s=e.length?n[e[0]].length:0;if(!s)return;const l=Array.from({length:s},(t,n)=>n),r=(t.ops||[]).find(t=>"summary"===t.type),c=new Array(s).fill(0);for(const t of r?.rows||[])c[t-1]=1;r?.grand&&(c[r.grand-1]=2),l.sort((t,e)=>{for(const s of o){const o=n[s]?.[t],l=n[s]?.[e];if(o!=l){if(null==o)return 1;if(null==l)return-1;if(o<l)return-1;if(o>l)return 1}}return c[t]-c[e]});for(const t of e)n[t]=l.map(o=>n[t][o]);const a=new Array(s);for(let t=0;t<s;t++)a[l[t]]=t+1;for(const n of t.ops||[])n.rows&&(n.rows=n.rows.map(t=>a[t-1])),n.grand&&(n.grand=a[n.grand-1])}(n),function(t){const n=t.data||(t.data={}),o=n[h(t)[0]]?.length||0;for(const e of t.ops||[])"add_col"===e.type&&e.column&&!(e.column in n)&&(n[e.column]=new Array(o).fill(e.value??""),t.columns&&!t.columns.includes(e.column)&&(t.columns=[...t.columns,e.column]))}(n);const f=n.data||{},{display:g,nRow:m}=$(n),{visible:w,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:S,rowSpans:M,styles:j,spanners:E,cellMap:L,sum:k,footnotes:A,notes:T,header:O}=function(t){const n=t.data||{},e=t.ops||[],s=h(t),l=e.find(t=>"summary"===t.type),c=(s.length?n[s[0]].length:0)-(l?.grand?1:0),a=(t,n)=>{for(const o of e)o.type===t&&n(o)};let u="string"==typeof t.row_group;const f=Array.isArray(t.row_group)?t.row_group:t.row_group?[t.row_group]:[];u||1!==f.length||!1===t.auto_sep||p(n[f[0]])||!n[f[0]]?.some(t=>(t+"").length>20)||(u=!0);const g=new Set;for(const t of f)g.add(t);a("merge",t=>{!1!==t.hide&&t.columns&&t.columns.slice(1).forEach(t=>g.add(t))}),a("hide",t=>(t.columns||[]).forEach(t=>g.add(t)));let m=s.filter(t=>!g.has(t));a("move",t=>{const n=(t.columns||[]).filter(t=>m.includes(t));if(!n.length)return;const o=m.filter(t=>!n.includes(t));if(null==t.after)m=[...n,...o];else{const e=o.indexOf(t.after);e>=0&&(m=[...o.slice(0,e+1),...n,...o.slice(e+1)])}});const w=(t,n,o)=>{const e=m.indexOf(n);e>=0&&(t[e]=o)},b=m.map(t=>p(n[t])?"right":"left");a("align",t=>{for(const n of t.columns||[])w(b,n,t.align)});const $=n=>!1===t.auto_label?n:n.replace(/[._]/g," "),y=m.map($);let _,x;a("label",t=>{for(const[n,o]of Object.entries(t.labels||{}))w(y,n,o)}),a("width",t=>{if(t.table&&(x=t.table),t.widths){_||(_=m.map(()=>""));for(const[n,o]of Object.entries(t.widths))w(_,n,o)}});const v=new Array(c).fill(0);a("indent",t=>{if(t.rows)for(const n of t.rows)v[n-1]=t.level??1});const S=t=>{const n=[];for(let o=0;o<c;){const e=i(t[o]),s=[o+1];for(;++o<c&&i(t[o])===e;)s.push(o+1);n.push({label:e,rows:s})}return n};let M=[];if(u&&f.length&&n[f[0]]){const o=r(t.html_cols,f[0]);M.push(...S(n[f[0]]).map(t=>({...t,raw:o})))}a("row_group",t=>M.push({label:t.label,rows:t.rows})),a("group_order",t=>{if(!M.length)return;const n=[],o=[];for(const o of t.order||[]){const t=M.find(t=>t.label===o);t&&n.push(t)}for(const t of M)n.includes(t)||o.push(t);M=[...n,...o]});const j=[];if(!u&&f.length)for(const t of f){const o=new Array(c).fill(0);for(const e of S(n[t]||[]))o[e.rows[0]-1]=e.rows.length;j.push({col:t,label:d(e,t),spans:o})}const E=e.filter(t=>"style"===t.type);let L=(t.spanners||[]).map(t=>{const n=t.columns.slice().sort((t,n)=>m.indexOf(t)-m.indexOf(n));return{...t,columns:n}});if(t.auto_span){const n="string"==typeof t.auto_span?new RegExp(t.auto_span):/[._]/;L=[...L];for(let t=0;t<m.length;){const o=m[t].match(n);if(!o){t++;continue}const e=m[t].slice(0,o.index);let s=t+1;for(;s<m.length;){const t=m[s].match(n);if(!t||m[s].slice(0,t.index)!==e)break;s++}if(s-t>=2){L.push({label:e,columns:m.slice(t,s)});for(let o=t;o<s;o++){const t=m[o].match(n);t&&(y[o]=$(m[o].slice(t.index+t[0].length)))}}t=s}}const k={};for(const t of e){const n=o[t.type];if(!n)continue;const e=n.resolve(t)||{};for(const t of Object.keys(e))k[t]={rnd:n,cfg:e[t]}}return{visible:m,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:M,rowSpans:j,styles:E,spanners:L,cellMap:k,sum:l&&{by:l.by,rows:l.rows||[],grand:l.grand},footnotes:t.footnotes||[],notes:t.notes||[],header:t.header||{},nRow:c}}(n),H=new Set(k?[...k.rows,k.grand]:[]),R=m-(k?.grand?1:0),N={esc:e,isNum:u,str:i},D=function(t){const n=[],o={};return t.forEach(t=>{null==o[t.text]&&(o[t.text]=n.length+1,n.push(t.text))}),{order:n,idx:o}}(A),q=((t,n)=>(o,e)=>{const s=new Set;for(const l of t){const t=l.location;t.type===o&&("title"===o?t.group===e:"column_labels"===o?t.columns.includes(e):"column_spanners"===o?t.spanners.includes(e):"row_groups"===o&&("all"===t.match||"exact"===t.match&&t.values.includes(e)||"starts_with"===t.match&&e.startsWith(t.value)))&&s.add(n[l.text])}return[...s].sort((t,n)=>t-n)})(A,D.idx),F=M.length,W=w.length+F,B=t=>r(n.html_cols,t),C=[`<table class="lt-table"${x?` style="width:${x}"`:""}>`],z=t.LT?.plugins?.interactive&&n.interactive?.pager,P=!n._viewRows&&Array.isArray(z)&&z[0]?z[0]:0,I=(t,n)=>{const o=q(t,n);return o.length?a(o):""},K=(t,n)=>g[t]?.[n-1]??"",G=(t,n)=>n?` ${t}="${n}"`:"",J=w.map((t,n)=>((0===n&&S.length?"lt-indent ":"")+({right:"al-r",center:"al-c"}[b[n]]||"")).trimEnd()),Q=(t,n,o)=>{for(let e=1;e<=m;e++)if(!t||t.includes(e))for(const t of n||w){const n=w.indexOf(t);n>=0&&o(`${e},${n}`,t,e)}},U={},V={},X={},Y=(t,n,o,e)=>{t[n]=t[n]?t[n]+e+o:o};for(const t of j){const n=t.test&&c(t.test),o=t.rows&&!t.columns&&!n;if(o&&t.css)for(const n of t.rows)Y(X,n,t.css,";");Q(t.rows,t.columns?[].concat(t.columns):null,(e,s,l)=>{n&&!n(f[s][l-1])||(t.css&&!o&&Y(U,e,t.css,";"),t.class&&Y(V,e,t.class," "))})}const Z=(t,n)=>parseInt(t.slice(n,n+2),16),tt=t=>(t/=255)<=.04045?t/12.92:((t+.055)/1.055)**2.4,nt=t=>.2126*tt(t[0])+.7152*tt(t[1])+.0722*tt(t[2]);for(const t of(n.ops||[]).filter(t=>"color"===t.type))for(const n of[].concat(t.columns)){const o=(f[n]||[]).filter((t,n)=>u(t)&&!H.has(n+1)),e=t.palette,[s,l]=t.domain||[o.reduce((t,n)=>Math.min(t,n),1/0),o.reduce((t,n)=>Math.max(t,n),-1/0)];Q(null,[n],(n,o,r)=>{const c=f[o][r-1];if(!u(c)||H.has(r))return;const a=(e.length-1)*(l>s?Math.min(1,Math.max(0,(c-s)/(l-s))):0),i=Math.min(Math.floor(a),e.length-2),p=a-i,h=[1,3,5].map(t=>Math.round(Z(e[i],t)*(1-p)+Z(e[i+1],t)*p)),d=!1===t.contrast?"":";color:"+(nt(h)<.179?"#fff":"#000");Y(U,n,`background:rgb(${h})${d}`,";")})}_&&_.some(t=>t)&&(C.push("<colgroup>"),F&&C.push("<col>".repeat(F)),_.forEach(t=>C.push(`<col${G("style",t?`width:${t}`:"")}>`)),C.push("</colgroup>"));const ot=[["title","lt-title"],["subtitle","lt-subtitle"]].filter(([t])=>null!=O[t]&&""!==O[t]).map(([t,n])=>`<div class="${n}">${s(O[t])}${I("title",t)}</div>`);if(ot.length&&C.push('<caption class="lt-caption">',...ot,"</caption>"),C.push("<thead>"),E.length){const t='<th class="lt-spanner-empty"></th>';C.push('<tr class="lt-spanner-row">'),C.push(t.repeat(F));for(let n=0;n<w.length;){const o=E.find(t=>t.columns[0]===w[n]);o?(C.push(`<th colspan="${o.columns.length}" scope="colgroup" class="lt-spanner">${s(o.label)}${I("column_spanners",o.label)}</th>`),n+=o.columns.length):(C.push(t),n++)}C.push("</tr>")}C.push("<tr>");for(const t of M)C.push(`<th scope="col" class="lt-row-group">${s(t.label)}</th>`);w.forEach((t,o)=>C.push(`<th scope="col"${G("class",J[o])}${y[o]!==t?` title="${e(t)}"`:""}>${s(y[o])}${I("column_labels",t)}${n.types?`<br><span class="lt-type">${e(n.types[t])}</span>`:""}</th>`)),C.push("</tr></thead>");const et={};for(const t of A){if("body"!==t.location.type)continue;const n=D.idx[t.text];Q(t.location.rows,t.location.columns||[],t=>{const o=et[t]||=[];o.includes(n)||o.push(n)})}const st=(t,n)=>{C.push(`<tr${G("class",H.has(t)&&"lt-summary")}${G("style",X[t])}>`);for(let o=0;o<M.length;o++){const e=M[o];let s=n?n[o]:null;if(!n){const n=e.spans[t-1],o=(e.spans[t-2]||0)-1;s=n>0?{label:!0,open:n>1}:o>0?{fill:o}:null}s&&(s.label?C.push(`<th scope="row" class="lt-row-group${s.open?" lt-row-open":""}">${l(B(e.col),K(e.col,t))}${I("row_groups",i(f[e.col][t-1]))}</th>`):C.push(`<th class="lt-row-group"${G("rowspan",s.fill>1?s.fill:0)}></th>`))}const o=v[t-1]||0;for(let n=0;n<w.length;n++){const s=`${t},${n}`,r=w[n],c=et[s],u=V[s],p=[J[n],u].filter(Boolean).join(" ");let h=U[s]||"";0===n&&o&&(h=(h?h+";":"")+`padding-left:${o+1}em`);const d=L[r];if(d){const n=[p,d.rnd.cellClass?.(d.cfg)||""].filter(Boolean).join(" ");C.push(`<td${G("class",n)}${G("style",h)}>${d.rnd.cell(d.cfg,f,t,N)}${c?a(c.sort((t,n)=>t-n)):""}</td>`);continue}const m=i(f[r][t-1]),b=g[r][t-1],$=m!==b?` title="${e(m)}"`:"";C.push(`<td${G("class",p)}${G("style",h)}${$}>${l(B(r),b)}${c?a(c.sort((t,n)=>t-n)):""}</td>`)}C.push("</tr>")},lt=(t,n)=>`<tr class="lt-row-group"><th colspan="${W}" scope="colgroup">${l(n,t)}${I("row_groups",t)}</th></tr>`;if(C.push("<tbody>"),n._viewRows){const t=M.length?(t=>{const n=t.map(()=>[]);for(let o=0;o<M.length;o++){const e=t=>M.slice(0,o+1).map(n=>i(f[n.col][t-1])).join("\0");for(let s=0;s<t.length;){let l=s+1;const r=e(t[s]);for(;l<t.length&&e(t[l])===r;)l++;const c=l-s;n[s][o]={label:!0,open:c>1},c>1&&(n[s+1][o]={fill:c-1}),s=l}}return n})(n._viewRows.filter(t=>"number"==typeof t)):null;let o=0;for(const e of n._viewRows)e&&"object"==typeof e?C.push(lt(e.label,e.raw)):st(e,t?t[o++]:null)}else if(S.length){const t={};let n=0;for(const o of S){if(P&&n>=P)break;C.push(lt(o.label,o.raw));for(const e of o.rows)if(t[e]=1,st(e),P&&++n>=P)break}for(let o=1;o<=R&&(!P||n<P);o++)t[o]||(st(o),n++)}else{const t=P?Math.min(R,P):R;for(let n=1;n<=t;n++)st(n)}C.push("</tbody>");const rt=w.map(t=>L[t]&&L[t].rnd.foot?.(L[t].cfg,N)||""),ct=rt.some(t=>t);if(D.order.length||T.length||ct||k?.grand){const t=(t,n)=>`<tr class="${t}"><td colspan="${W}">${n}</td></tr>`;C.push('<tfoot class="lt-footer">'),k?.grand&&st(k.grand,M.map(()=>({fill:1}))),ct&&(C.push('<tr class="lt-plot-foot">'),C.push("<td></td>".repeat(F)),w.forEach((t,n)=>{const o=L[t],e=rt[n]&&o&&o.rnd.cellClass?.(o.cfg)||"",s=[J[n],e].filter(Boolean).join(" ");C.push(`<td${G("class",s)}>${rt[n]}</td>`)}),C.push("</tr>")),D.order.forEach((n,o)=>C.push(t("lt-footnote",`${a(o+1)} ${s(n)}`)));for(const n of T)C.push(t("lt-source-note",s(n)));C.push("</tfoot>")}C.push("</table>"),n._cols=w,n._display=g,n._tbl={labels:y,align:b,spanners:E,header:O,notes:T},n._groups=S.length?S:null,n._sum=k||null,n._indent=v.some(t=>t)?v:null,n._rowspan=M.length?M.map(t=>t.col):null;const at=n.wrap||{},it=["lt-wrap"].concat(at.class||[]).join(" "),ut=Object.keys(at).filter(t=>"class"!==t).map(t=>G(t,e(at[t]))).join(""),ft=n.rules?`<style>@scope{:scope{${[].concat(n.rules).join("")}}}</style>`:"";return`<div${G("class",it)}${ut}>${C.join("")}${ft}</div>`}const _=t.LT?.plugins||{},x=t.LT?.onMount||[],v=(t,n)=>{t._ltSpec=n;const o=t.tHead&&[...t.tHead.rows].pop(),e=(n._rowspan||[]).length;if(o){const s=t._ltHead={};(n._cols||[]).forEach((t,n)=>s[t]=o.cells[e+n])}return(t=>{const n=(t,n)=>{t.altKey&&n.classList.toggle("lt-raw")};t.onclick=o=>{1===o.detail&&n(o,t)},t.ondblclick=o=>{n(o,t.ownerDocument.documentElement)}})(t),x.forEach(o=>o(t,n)),t},S=t.LT?.d||{},M=(t,o)=>{o.data_key&&(o.data={...S[o.data_key]}),t.insertAdjacentHTML("afterend",y(o)),v(n(t.nextElementSibling,"table"),o)},j={push:t=>M(t.s,t.d)};(t.LT?.q||[]).forEach(j.push),t.LT={build:t=>M(document.currentScript,t),render:(t,o)=>(t.innerHTML=y(o),v(n(t,"table"),o)),refresh:t=>{const o=t?._ltSpec,e=t?.closest(".lt-wrap");if(!o||!e)return;e.insertAdjacentHTML("afterend",y(o));const s=e.nextElementSibling;return e.remove(),v(n(s,"table"),o)},buildHtml:y,plugins:_,onMount:x,cells:o,q:j,d:S,$:n,$$:(t,n)=>t.querySelectorAll(n),on:(t,n,o,e)=>t.addEventListener(n,o,e),off:(t,n,o)=>t.removeEventListener(n,o),numCol:p,dateFmt:b,asFn:c}})(window);
```
