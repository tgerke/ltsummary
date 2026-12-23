# Survival table

Summarizes survival curves from
[`survival::survfit()`](https://rdrr.io/pkg/survival/man/survfit.html)
in a table: the survival probability at given `times`, or the survival
time at given quantiles (`probs`), with confidence limits. The interface
is that of
[`gtsummary::tbl_survfit()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_survfit.html),
and the survival package must be installed.

`x` can be a single `survfit` object, a list of them, or a data frame.
With a data frame, a survfit model is fit for each variable in `include`
as the stratifying variable, with `y` as the outcome, e.g.
`tbl_survfit(trial, y = Surv(ttdeath, death), include = c(trt, grade), times = 12)`.
Each model may have at most one stratifying variable; a model without
one (`~ 1`) is shown on a single row labelled "Overall".

## Usage

``` r
tbl_survfit(
  x,
  times = NULL,
  probs = NULL,
  statistic = "{estimate} ({conf.low}, {conf.high})",
  label = NULL,
  label_header = ifelse(!is.null(times), "**Time {time}**",
    "**{style_sigfig(prob, scale=100)}% Percentile**"),
  estimate_fun = ifelse(!is.null(times), label_style_percent(suffix = "%"),
    label_style_sigfig()),
  missing = "—",
  type = NULL,
  y = NULL,
  include = everything(),
  conf.level = 0.95,
  ...
)
```

## Arguments

- x:

  (`survfit`, `list` or `data.frame`)  
  A `survfit` object, a list of `survfit` objects, or a data frame.

- times:

  (`numeric`)  
  The times at which to report survival probabilities. One of `times`
  and `probs` must be given.

- probs:

  (`numeric`)  
  Probabilities in (0, 1) at which to report survival quantiles, e.g.
  `probs = 0.5` for the median survival time.

- statistic:

  (`string`)  
  The statistic shown in each cell, with statistic names in curly
  braces. Default is `"{estimate} ({conf.low}, {conf.high})"`;
  `{n.risk}` and `{std.error}` are also available with `times`.

- label:

  ([formula-list](https://tgerke.github.io/ltsummary/reference/syntax.md))  
  Labels for the stratifying variables, e.g. `list(trt = "Treatment")`,
  or a string that labels every model. The default for each is the
  `label` attribute of the variable in the model's data, or the variable
  name.

- label_header:

  (`string`)  
  The column header, with `{time}` or `{prob}` standing for the value of
  the column. Default is `"**Time {time}**"` with `times` and
  `"**{style_sigfig(prob, scale=100)}% Percentile**"` with `probs`.

- estimate_fun:

  (`function`)  
  Function that formats the estimate and its confidence limits. Default
  is `label_style_percent(suffix = "%")` for survival probabilities and
  [`label_style_sigfig()`](https://tgerke.github.io/ltsummary/reference/label_style.md)
  for survival times.

- missing:

  (`string`)  
  Text shown when an estimate cannot be computed, for example the median
  survival when fewer than half of the subjects had the event. Default
  is an em dash.

- type:

  (`string`)  
  Transformation of the survival probabilities reported with `times`,
  ignored with `probs`: `"survival"` (the default, the probability
  itself), `"risk"` (`1 - x`) or `"cumhaz"` (`-log(x)`). Not available
  for multi-state models.

- y:

  (`string` or expression)  
  With a data frame, the outcome used in every model, e.g.
  `Surv(ttdeath, death)` or `"Surv(ttdeath, death)"`.

- include:

  ([selector](https://tgerke.github.io/ltsummary/reference/select_helpers.md))  
  With a data frame, the columns to use as stratifying variables, one
  model each. Columns named in `y` are left out. Default is
  `everything()`.

- conf.level:

  (`scalar numeric`)  
  With a data frame, the confidence level of the models. Default is
  `0.95`. The models in a `survfit` object keep their own level.

- ...:

  Not used.

## Value

A table of class `c("tbl_survfit", "ltsummary")`, with the `survfit`
objects in `x$inputs$x`.

## Formula specification

[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md) and
[`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md)
re-fit from the formula and data of the
[`survfit()`](https://rdrr.io/pkg/survival/man/survfit.html) call, so
both must be evaluable where `tbl_survfit()` is called. A formula
written in the call works; with a data frame passed to `tbl_survfit()`
the models are built so that they always are. See
[tbl_survfit_errors](https://tgerke.github.io/ltsummary/reference/tbl_survfit_errors.md)
for what to do when they are not.

## Multi-state models

For a competing-risks model (a
[`Surv()`](https://rdrr.io/pkg/survival/man/Surv.html) outcome with a
factor status), the table shows the probability of the first state after
censoring, with a message naming it. `type` cannot be used, and
[`add_nevent()`](https://tgerke.github.io/ltsummary/reference/add_nevent.md)
is not available.

## Why this is not an S3 generic

gtsummary's `tbl_survfit()` is a generic with `survfit`, `list` and
`data.frame` methods. When both packages are attached, a method of the
same name in ltsummary would be found by gtsummary's generic as well
(see
[`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md)),
so ltsummary exposes one plain function that accepts the three kinds of
input.

## See also

[add_p_survfit](https://tgerke.github.io/ltsummary/reference/add_p_survfit.md),
[add_n_survfit](https://tgerke.github.io/ltsummary/reference/add_n_survfit.md)
and
[add_nevent_survfit](https://tgerke.github.io/ltsummary/reference/add_nevent_survfit.md)
for the columns that can be added, and
[`inline_text()`](https://tgerke.github.io/ltsummary/reference/inline_text.md)
for reporting cells in text.

Other survival tables:
[`add_n_survfit`](https://tgerke.github.io/ltsummary/reference/add_n_survfit.md),
[`add_nevent_survfit`](https://tgerke.github.io/ltsummary/reference/add_nevent_survfit.md),
[`add_p_survfit`](https://tgerke.github.io/ltsummary/reference/add_p_survfit.md),
[`tbl_survfit_errors`](https://tgerke.github.io/ltsummary/reference/tbl_survfit_errors.md)

Other table builders:
[`tbl_continuous()`](https://tgerke.github.io/ltsummary/reference/tbl_continuous.md),
[`tbl_cross()`](https://tgerke.github.io/ltsummary/reference/tbl_cross.md),
[`tbl_custom_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_custom_summary.md),
[`tbl_likert()`](https://tgerke.github.io/ltsummary/reference/tbl_likert.md),
[`tbl_merge()`](https://tgerke.github.io/ltsummary/reference/tbl_merge.md),
[`tbl_regression()`](https://tgerke.github.io/ltsummary/reference/tbl_regression.md),
[`tbl_rift()`](https://tgerke.github.io/ltsummary/reference/tbl_rift.md),
[`tbl_stack()`](https://tgerke.github.io/ltsummary/reference/tbl_stack.md),
[`tbl_strata()`](https://tgerke.github.io/ltsummary/reference/tbl_strata.md),
[`tbl_strata_nested_stack()`](https://tgerke.github.io/ltsummary/reference/tbl_strata_nested_stack.md),
[`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md),
[`tbl_uvregression()`](https://tgerke.github.io/ltsummary/reference/tbl_uvregression.md),
[`tbl_wide_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_wide_summary.md)

## Examples

``` r
library(survival)

# Example 1 ----------------------------------
# a single survfit object, with a header for each time
tbl_survfit(
  survfit(Surv(ttdeath, death) ~ trt, trial),
  times = c(12, 24),
  label_header = "**{time} Month**"
)


.lt-wrap{margin:1em auto;overflow-x:auto}.lt-table{--bg:4px solid transparent;--bd:1.5px solid #888;& th,& td{padding:5px}border-collapse:separate;caption-side:top;border-spacing:0;border-top:var(--bd);border-bottom:var(--bd);margin:auto;& caption{text-align:center;border-top:var(--bd);padding:.5em;& .lt-title{font-size:1.2em}& .lt-subtitle{font-size:.9em}}& th{font-weight:400}& tbody{& :not(:last-child) :is(td,th){border-bottom:1px solid #ddd}& .lt-row-group :is(td,th){border-bottom:1.5px solid #ddd}& .lt-row-group{text-align:left;&.lt-row-open{border-bottom-color:#0000}}& tr:not(:has(~tr th.lt-row-group)) th.lt-row-group{border-bottom:none}}& thead th{border-bottom:1px solid #888;&:not(:first-child){border-left:var(--bg)}&:not(:last-child){border-right:var(--bg)}}& thead{z-index:2;background:canvas;position:sticky;top:0}& .lt-type{opacity:.6;font-size:.8em}& .lt-indent{padding-left:1em}& .lt-spanner-row{& .lt-spanner{text-align:center;border-bottom:1px solid #bbb}& .lt-spanner-empty{border-bottom:none}}& .lt-summary{font-weight:700}& .lt-footer{& .lt-summary :is(td,th){border-top:1px solid #888}& .lt-footnote:not(.lt-footnote+*) td{border-top:1px solid #aaa}& .lt-source-note:first-child td{border-top:1px dashed #aaa}& .lt-source-note{font-style:italic}}& .lt-footnote,& .lt-source-note,& .lti-pager-row{font-size:.85em}& .al-r{text-align:right}& .al-c{text-align:center}& .lt-fnref{color:#06c;&:before{content:" ["}&:after{content:"]"}}}.lt-raw [title]:after{content:" (" attr(title) ")";background:#ffffe0;font-size:.85em}

((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
{
  "data": {
    "label": ["Chemotherapy Treatment", "Drug A", "Drug B"],
    "stat_1": ["", "79% (71%, 88%)", "89% (83%, 95%)"],
    "stat_2": ["", "43% (34%, 54%)", "63% (54%, 73%)"]
  },
  "ops": [
    {
      "type": "label",
      "labels": {
        "label": ["<strong>Characteristic</strong>"],
        "stat_1": ["<strong>12 Month</strong>"],
        "stat_2": ["<strong>24 Month</strong>"]
      }
    },
    {
      "type": "align",
      "columns": ["label"],
      "align": "left"
    },
    {
      "type": "align",
      "columns": ["stat_1", "stat_2"],
      "align": "center"
    },
    {
      "type": "indent",
      "rows": [2, 3],
      "level": 1
    }
  ],
  "auto_format": false,
  "auto_label": false
}
})
(t=>{"use strict";if(t.LT?.buildHtml)return;const n=(t,n)=>t.querySelector(n),o=t.LT?.cells||{},e=t=>String(t).replace(/&/g,"&amp;").replace(/[<]/g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"),s=t=>Array.isArray(t)?String(t[0]??""):e(t),l=(t,n)=>t?String(n??""):e(n),r=(t,n)=>!0===t||Array.isArray(t)&&t.includes(n),c=t=>"string"==typeof t?new Function(`return (${t})`)():t,a=t=>`<sup class="lt-fnref">${[].concat(t)}</sup>`,i=t=>t===1/0?"∞":t===-1/0?"-∞":String(t??""),u=t=>"number"==typeof t&&isFinite(t),f=t=>u(t)||Math.abs(t)===1/0,p=t=>t?.length&&"number"==typeof t.find(t=>null!=t),h=t=>(t.columns||Object.keys(t.data||{})).filter(n=>n in(t.data||{})),d=(t,n)=>{let o=n;for(const e of t)"label"===e.type&&null!=e.labels?.[n]&&(o=e.labels[n]);return o};function g(t,n,o,e){if(t===1/0)return"∞";if(t===-1/0)return"−∞";if(!u(t))return null;let s=null!=e?function(t){if(!/e/i.test(t))return t;const[,n,o,e="",s]=t.match(/^(-?)(\d+)(?:\.(\d+))?e([+-]?\d+)$/i),l=+s,r=o+e,c=o.length+l;let a;return a=c<=0?`0.${"0".repeat(-c)}${r}`:c>=r.length?r+"0".repeat(c-r.length):`${r.slice(0,c)}.${r.slice(c)}`,n+a}(t.toPrecision(e)):null!=n?t.toFixed(n):String(t);if(/^-0(\.0+)?$/.test(s)&&(s=s.slice(1)),o){const t=s.split(".");t[0]=t[0].replace(/\B(?=(\d{3})+(?!\d))/g,o),s=t.join(".")}return"-"===s[0]&&(s=`−${s.slice(1)}`),null!=n||o||null!=e?s:null}function m(t,n){if(!n)return t.filter(t=>""!==t).join(" ");let o=n,e="";for(;o;){const n=o.match(/<<(.*?)>>/);if(!n){e+=w(o,t);break}n.index>0&&(e+=w(o.slice(0,n.index),t));const s=n[1],l=[...s.matchAll(/\{(\d+)\}/g)].map(t=>+t[1]);l.length&&!l.every(n=>""!==t[n-1])||(e+=w(s,t)),o=o.slice(n.index+n[0].length)}return e}function w(t,n){return n.forEach((n,o)=>t=t.split(`{${o+1}}`).join(n)),t}const b=t=>{const n=t?.filter(t=>null!=t&&!isNaN(t));return n?.length&&n.every(t=>t instanceof Date)?t=>isNaN(t)?"":t.toLocaleString("sv"):null};function $(t){const n=t.data||{},o=t.ops||[],e=h(t),s=e.length?n[e[0]].length:0,l={};for(const t of e)l[t]=n[t].map(i);!function(t,n,o){if(!1===t.auto_format)return;const e=t.data||{},s=t.ops||[],l=h(t);for(const t of l){const o=b(e[t]);o&&e[t].forEach((e,s)=>{null!=e&&(n[t][s]=o(e))})}const r=new Set;for(const t of s)if("fmt_number"===t.type)for(const n of t.columns||l)r.add(n);for(const t of l){if(r.has(t))continue;const l=e[t];if(!p(l))continue;const c=d(s,t),a=/%|[ _](pct|percent)$/i.test(c);if(/year/i.test(c)&&l.every(t=>null==t||/^\d{4}$/.test(String(t))))continue;let i=0,h=0;for(const t of l){if(!u(t))continue;const n=Math.abs(a?100*t:t),o=n<1?0:Math.floor(Math.log10(n))+1;o>i&&(i=o);const e=String(t).match(/\.(\d+)/);if(!e)continue;const s=e[1].replace(/0+$/,"").length-(a?2:0);s>h&&(h=s)}h=Math.min(h,Math.max(4-i,0));for(let e=0;e<o;e++){const o=l[e];if(!f(o))continue;const s=g(a?100*o:o,h," ");null!=s&&(n[t][e]=s+(a?"%":""))}}}(t,l,s);const r=(t,o)=>{for(const e of t)if(n[e])for(let t=0;t<s;t++)o(e,t,n[e][t])};for(const t of o){const n=t.columns||e;switch(t.type){case"fmt_number":{const o=t.transform&&c(t.transform);r(n,(n,e,s)=>{if(!f(s))return;const r=!0===t.percent?+(100*s).toPrecision(15):s,c=t.percent?"%":"",a=g(r,t.decimals,t.big_mark??"",t.sig_digits),i=t.prefix||"",u=(t.suffix||"")+c,p=null!=a?i+a+u:i||u?i+String(r)+u:null;if(null!=p){const t=o?o(s,p):p;null!=t&&(l[n][e]=String(t))}});break}case"fmt_date":r(n,(n,o,e)=>{if(null==e)return;const s=e instanceof Date?e:new Date(/^\d{4}-\d\d-\d\d$/.test(e)?e+"T00:00":e);isNaN(s)||(l[n][o]=t.method?s[t.method]():t.options?s.toLocaleDateString(t.locale,t.options):s.toLocaleDateString(t.locale))});break;case"sub":r(n,(n,o,e)=>{null!=t.small&&u(e)&&0!==e&&Math.abs(e)<t.small?l[n][o]=t.small_text??`<${t.small}`:null!=t.zero&&0===e?l[n][o]=t.zero:null!=t.missing&&null==e&&(l[n][o]=t.missing)});break;case"merge":{const n=t.columns;if(!n||n.length<2)break;const o=n[0];for(let e=0;e<s;e++){const s=n.map(t=>l[t]?.[e]??"");l[o][e]=m(s,t.pattern)}break}}}const a=void 0===t.missing?"—":t.missing;if(a)for(const t of e)for(let o=0;o<s;o++)null==n[t][o]&&""===l[t][o]&&(l[t][o]=a);return{display:l,nRow:s}}function y(n){!function(t){if(!1===t.sort||!t.row_group)return;const n=t.data||{},o=[].concat(t.row_group),e=h(t),s=e.length?n[e[0]].length:0;if(!s)return;const l=Array.from({length:s},(t,n)=>n),r=(t.ops||[]).find(t=>"summary"===t.type),c=new Array(s).fill(0);for(const t of r?.rows||[])c[t-1]=1;r?.grand&&(c[r.grand-1]=2),l.sort((t,e)=>{for(const s of o){const o=n[s]?.[t],l=n[s]?.[e];if(o!=l){if(null==o)return 1;if(null==l)return-1;if(o<l)return-1;if(o>l)return 1}}return c[t]-c[e]});for(const t of e)n[t]=l.map(o=>n[t][o]);const a=new Array(s);for(let t=0;t<s;t++)a[l[t]]=t+1;for(const n of t.ops||[])n.rows&&(n.rows=n.rows.map(t=>a[t-1])),n.grand&&(n.grand=a[n.grand-1])}(n),function(t){const n=t.data||(t.data={}),o=n[h(t)[0]]?.length||0;for(const e of t.ops||[])"add_col"===e.type&&e.column&&!(e.column in n)&&(n[e.column]=new Array(o).fill(e.value??""),t.columns&&!t.columns.includes(e.column)&&(t.columns=[...t.columns,e.column]))}(n);const f=n.data||{},{display:g,nRow:m}=$(n),{visible:w,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:S,rowSpans:M,styles:j,spanners:E,cellMap:L,sum:k,footnotes:A,notes:T,header:O}=function(t){const n=t.data||{},e=t.ops||[],s=h(t),l=e.find(t=>"summary"===t.type),c=(s.length?n[s[0]].length:0)-(l?.grand?1:0),a=(t,n)=>{for(const o of e)o.type===t&&n(o)};let u="string"==typeof t.row_group;const f=Array.isArray(t.row_group)?t.row_group:t.row_group?[t.row_group]:[];u||1!==f.length||!1===t.auto_sep||p(n[f[0]])||!n[f[0]]?.some(t=>(t+"").length>20)||(u=!0);const g=new Set;for(const t of f)g.add(t);a("merge",t=>{!1!==t.hide&&t.columns&&t.columns.slice(1).forEach(t=>g.add(t))}),a("hide",t=>(t.columns||[]).forEach(t=>g.add(t)));let m=s.filter(t=>!g.has(t));a("move",t=>{const n=(t.columns||[]).filter(t=>m.includes(t));if(!n.length)return;const o=m.filter(t=>!n.includes(t));if(null==t.after)m=[...n,...o];else{const e=o.indexOf(t.after);e>=0&&(m=[...o.slice(0,e+1),...n,...o.slice(e+1)])}});const w=(t,n,o)=>{const e=m.indexOf(n);e>=0&&(t[e]=o)},b=m.map(t=>p(n[t])?"right":"left");a("align",t=>{for(const n of t.columns||[])w(b,n,t.align)});const $=n=>!1===t.auto_label?n:n.replace(/[._]/g," "),y=m.map($);let _,x;a("label",t=>{for(const[n,o]of Object.entries(t.labels||{}))w(y,n,o)}),a("width",t=>{if(t.table&&(x=t.table),t.widths){_||(_=m.map(()=>""));for(const[n,o]of Object.entries(t.widths))w(_,n,o)}});const v=new Array(c).fill(0);a("indent",t=>{if(t.rows)for(const n of t.rows)v[n-1]=t.level??1});const S=t=>{const n=[];for(let o=0;o<c;){const e=i(t[o]),s=[o+1];for(;++o<c&&i(t[o])===e;)s.push(o+1);n.push({label:e,rows:s})}return n};let M=[];if(u&&f.length&&n[f[0]]){const o=r(t.html_cols,f[0]);M.push(...S(n[f[0]]).map(t=>({...t,raw:o})))}a("row_group",t=>M.push({label:t.label,rows:t.rows})),a("group_order",t=>{if(!M.length)return;const n=[],o=[];for(const o of t.order||[]){const t=M.find(t=>t.label===o);t&&n.push(t)}for(const t of M)n.includes(t)||o.push(t);M=[...n,...o]});const j=[];if(!u&&f.length)for(const t of f){const o=new Array(c).fill(0);for(const e of S(n[t]||[]))o[e.rows[0]-1]=e.rows.length;j.push({col:t,label:d(e,t),spans:o})}const E=e.filter(t=>"style"===t.type);let L=(t.spanners||[]).map(t=>{const n=t.columns.slice().sort((t,n)=>m.indexOf(t)-m.indexOf(n));return{...t,columns:n}});if(t.auto_span){const n="string"==typeof t.auto_span?new RegExp(t.auto_span):/[._]/;L=[...L];for(let t=0;t<m.length;){const o=m[t].match(n);if(!o){t++;continue}const e=m[t].slice(0,o.index);let s=t+1;for(;s<m.length;){const t=m[s].match(n);if(!t||m[s].slice(0,t.index)!==e)break;s++}if(s-t>=2){L.push({label:e,columns:m.slice(t,s)});for(let o=t;o<s;o++){const t=m[o].match(n);t&&(y[o]=$(m[o].slice(t.index+t[0].length)))}}t=s}}const k={};for(const t of e){const n=o[t.type];if(!n)continue;const e=n.resolve(t)||{};for(const t of Object.keys(e))k[t]={rnd:n,cfg:e[t]}}return{visible:m,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:M,rowSpans:j,styles:E,spanners:L,cellMap:k,sum:l&&{by:l.by,rows:l.rows||[],grand:l.grand},footnotes:t.footnotes||[],notes:t.notes||[],header:t.header||{},nRow:c}}(n),H=new Set(k?[...k.rows,k.grand]:[]),R=m-(k?.grand?1:0),N={esc:e,isNum:u,str:i},D=function(t){const n=[],o={};return t.forEach(t=>{null==o[t.text]&&(o[t.text]=n.length+1,n.push(t.text))}),{order:n,idx:o}}(A),q=((t,n)=>(o,e)=>{const s=new Set;for(const l of t){const t=l.location;t.type===o&&("title"===o?t.group===e:"column_labels"===o?t.columns.includes(e):"column_spanners"===o?t.spanners.includes(e):"row_groups"===o&&("all"===t.match||"exact"===t.match&&t.values.includes(e)||"starts_with"===t.match&&e.startsWith(t.value)))&&s.add(n[l.text])}return[...s].sort((t,n)=>t-n)})(A,D.idx),F=M.length,W=w.length+F,B=t=>r(n.html_cols,t),C=[`<table class="lt-table"${x?` style="width:${x}"`:""}>`],z=t.LT?.plugins?.interactive&&n.interactive?.pager,P=!n._viewRows&&Array.isArray(z)&&z[0]?z[0]:0,I=(t,n)=>{const o=q(t,n);return o.length?a(o):""},K=(t,n)=>g[t]?.[n-1]??"",G=(t,n)=>n?` ${t}="${n}"`:"",J=w.map((t,n)=>((0===n&&S.length?"lt-indent ":"")+({right:"al-r",center:"al-c"}[b[n]]||"")).trimEnd()),Q=(t,n,o)=>{for(let e=1;e<=m;e++)if(!t||t.includes(e))for(const t of n||w){const n=w.indexOf(t);n>=0&&o(`${e},${n}`,t,e)}},U={},V={},X={},Y=(t,n,o,e)=>{t[n]=t[n]?t[n]+e+o:o};for(const t of j){const n=t.test&&c(t.test),o=t.rows&&!t.columns&&!n;if(o&&t.css)for(const n of t.rows)Y(X,n,t.css,";");Q(t.rows,t.columns?[].concat(t.columns):null,(e,s,l)=>{n&&!n(f[s][l-1])||(t.css&&!o&&Y(U,e,t.css,";"),t.class&&Y(V,e,t.class," "))})}const Z=(t,n)=>parseInt(t.slice(n,n+2),16),tt=t=>(t/=255)<=.04045?t/12.92:((t+.055)/1.055)**2.4,nt=t=>.2126*tt(t[0])+.7152*tt(t[1])+.0722*tt(t[2]);for(const t of(n.ops||[]).filter(t=>"color"===t.type))for(const n of[].concat(t.columns)){const o=(f[n]||[]).filter((t,n)=>u(t)&&!H.has(n+1)),e=t.palette,[s,l]=t.domain||[o.reduce((t,n)=>Math.min(t,n),1/0),o.reduce((t,n)=>Math.max(t,n),-1/0)];Q(null,[n],(n,o,r)=>{const c=f[o][r-1];if(!u(c)||H.has(r))return;const a=(e.length-1)*(l>s?Math.min(1,Math.max(0,(c-s)/(l-s))):0),i=Math.min(Math.floor(a),e.length-2),p=a-i,h=[1,3,5].map(t=>Math.round(Z(e[i],t)*(1-p)+Z(e[i+1],t)*p)),d=!1===t.contrast?"":";color:"+(nt(h)<.179?"#fff":"#000");Y(U,n,`background:rgb(${h})${d}`,";")})}_&&_.some(t=>t)&&(C.push("<colgroup>"),F&&C.push("<col>".repeat(F)),_.forEach(t=>C.push(`<col${G("style",t?`width:${t}`:"")}>`)),C.push("</colgroup>"));const ot=[["title","lt-title"],["subtitle","lt-subtitle"]].filter(([t])=>null!=O[t]&&""!==O[t]).map(([t,n])=>`<div class="${n}">${s(O[t])}${I("title",t)}</div>`);if(ot.length&&C.push('<caption class="lt-caption">',...ot,"</caption>"),C.push("<thead>"),E.length){const t='<th class="lt-spanner-empty"></th>';C.push('<tr class="lt-spanner-row">'),C.push(t.repeat(F));for(let n=0;n<w.length;){const o=E.find(t=>t.columns[0]===w[n]);o?(C.push(`<th colspan="${o.columns.length}" scope="colgroup" class="lt-spanner">${s(o.label)}${I("column_spanners",o.label)}</th>`),n+=o.columns.length):(C.push(t),n++)}C.push("</tr>")}C.push("<tr>");for(const t of M)C.push(`<th scope="col" class="lt-row-group">${s(t.label)}</th>`);w.forEach((t,o)=>C.push(`<th scope="col"${G("class",J[o])}${y[o]!==t?` title="${e(t)}"`:""}>${s(y[o])}${I("column_labels",t)}${n.types?`<br><span class="lt-type">${e(n.types[t])}</span>`:""}</th>`)),C.push("</tr></thead>");const et={};for(const t of A){if("body"!==t.location.type)continue;const n=D.idx[t.text];Q(t.location.rows,t.location.columns||[],t=>{const o=et[t]||=[];o.includes(n)||o.push(n)})}const st=(t,n)=>{C.push(`<tr${G("class",H.has(t)&&"lt-summary")}${G("style",X[t])}>`);for(let o=0;o<M.length;o++){const e=M[o];let s=n?n[o]:null;if(!n){const n=e.spans[t-1],o=(e.spans[t-2]||0)-1;s=n>0?{label:!0,open:n>1}:o>0?{fill:o}:null}s&&(s.label?C.push(`<th scope="row" class="lt-row-group${s.open?" lt-row-open":""}">${l(B(e.col),K(e.col,t))}${I("row_groups",i(f[e.col][t-1]))}</th>`):C.push(`<th class="lt-row-group"${G("rowspan",s.fill>1?s.fill:0)}></th>`))}const o=v[t-1]||0;for(let n=0;n<w.length;n++){const s=`${t},${n}`,r=w[n],c=et[s],u=V[s],p=[J[n],u].filter(Boolean).join(" ");let h=U[s]||"";0===n&&o&&(h=(h?h+";":"")+`padding-left:${o+1}em`);const d=L[r];if(d){const n=[p,d.rnd.cellClass?.(d.cfg)||""].filter(Boolean).join(" ");C.push(`<td${G("class",n)}${G("style",h)}>${d.rnd.cell(d.cfg,f,t,N)}${c?a(c.sort((t,n)=>t-n)):""}</td>`);continue}const m=i(f[r][t-1]),b=g[r][t-1],$=m!==b?` title="${e(m)}"`:"";C.push(`<td${G("class",p)}${G("style",h)}${$}>${l(B(r),b)}${c?a(c.sort((t,n)=>t-n)):""}</td>`)}C.push("</tr>")},lt=(t,n)=>`<tr class="lt-row-group"><th colspan="${W}" scope="colgroup">${l(n,t)}${I("row_groups",t)}</th></tr>`;if(C.push("<tbody>"),n._viewRows){const t=M.length?(t=>{const n=t.map(()=>[]);for(let o=0;o<M.length;o++){const e=t=>M.slice(0,o+1).map(n=>i(f[n.col][t-1])).join("\0");for(let s=0;s<t.length;){let l=s+1;const r=e(t[s]);for(;l<t.length&&e(t[l])===r;)l++;const c=l-s;n[s][o]={label:!0,open:c>1},c>1&&(n[s+1][o]={fill:c-1}),s=l}}return n})(n._viewRows.filter(t=>"number"==typeof t)):null;let o=0;for(const e of n._viewRows)e&&"object"==typeof e?C.push(lt(e.label,e.raw)):st(e,t?t[o++]:null)}else if(S.length){const t={};let n=0;for(const o of S){if(P&&n>=P)break;C.push(lt(o.label,o.raw));for(const e of o.rows)if(t[e]=1,st(e),P&&++n>=P)break}for(let o=1;o<=R&&(!P||n<P);o++)t[o]||(st(o),n++)}else{const t=P?Math.min(R,P):R;for(let n=1;n<=t;n++)st(n)}C.push("</tbody>");const rt=w.map(t=>L[t]&&L[t].rnd.foot?.(L[t].cfg,N)||""),ct=rt.some(t=>t);if(D.order.length||T.length||ct||k?.grand){const t=(t,n)=>`<tr class="${t}"><td colspan="${W}">${n}</td></tr>`;C.push('<tfoot class="lt-footer">'),k?.grand&&st(k.grand,M.map(()=>({fill:1}))),ct&&(C.push('<tr class="lt-plot-foot">'),C.push("<td></td>".repeat(F)),w.forEach((t,n)=>{const o=L[t],e=rt[n]&&o&&o.rnd.cellClass?.(o.cfg)||"",s=[J[n],e].filter(Boolean).join(" ");C.push(`<td${G("class",s)}>${rt[n]}</td>`)}),C.push("</tr>")),D.order.forEach((n,o)=>C.push(t("lt-footnote",`${a(o+1)} ${s(n)}`)));for(const n of T)C.push(t("lt-source-note",s(n)));C.push("</tfoot>")}C.push("</table>"),n._cols=w,n._display=g,n._tbl={labels:y,align:b,spanners:E,header:O,notes:T},n._groups=S.length?S:null,n._sum=k||null,n._indent=v.some(t=>t)?v:null,n._rowspan=M.length?M.map(t=>t.col):null;const at=n.wrap||{},it=["lt-wrap"].concat(at.class||[]).join(" "),ut=Object.keys(at).filter(t=>"class"!==t).map(t=>G(t,e(at[t]))).join(""),ft=n.rules?`<style>@scope{:scope{${[].concat(n.rules).join("")}}}</style>`:"";return`<div${G("class",it)}${ut}>${C.join("")}${ft}</div>`}const _=t.LT?.plugins||{},x=t.LT?.onMount||[],v=(t,n)=>{t._ltSpec=n;const o=t.tHead&&[...t.tHead.rows].pop(),e=(n._rowspan||[]).length;if(o){const s=t._ltHead={};(n._cols||[]).forEach((t,n)=>s[t]=o.cells[e+n])}return(t=>{const n=(t,n)=>{t.altKey&&n.classList.toggle("lt-raw")};t.onclick=o=>{1===o.detail&&n(o,t)},t.ondblclick=o=>{n(o,t.ownerDocument.documentElement)}})(t),x.forEach(o=>o(t,n)),t},S=t.LT?.d||{},M=(t,o)=>{o.data_key&&(o.data={...S[o.data_key]}),t.insertAdjacentHTML("afterend",y(o)),v(n(t.nextElementSibling,"table"),o)},j={push:t=>M(t.s,t.d)};(t.LT?.q||[]).forEach(j.push),t.LT={build:t=>M(document.currentScript,t),render:(t,o)=>(t.innerHTML=y(o),v(n(t,"table"),o)),refresh:t=>{const o=t?._ltSpec,e=t?.closest(".lt-wrap");if(!o||!e)return;e.insertAdjacentHTML("afterend",y(o));const s=e.nextElementSibling;return e.remove(),v(n(s,"table"),o)},buildHtml:y,plugins:_,onMount:x,cells:o,q:j,d:S,$:n,$$:(t,n)=>t.querySelectorAll(n),on:(t,n,o,e)=>t.addEventListener(n,o,e),off:(t,n,o)=>t.removeEventListener(n,o),numCol:p,dateFmt:b,asFn:c}})(window);



# Example 2 ----------------------------------
# a data frame: one model per variable, the median survival time
tbl_survfit(
  trial,
  y = "Surv(ttdeath, death)",
  include = c(trt, grade),
  probs = 0.5,
  label_header = "**Median Survival**"
)


.lt-wrap{margin:1em auto;overflow-x:auto}.lt-table{--bg:4px solid transparent;--bd:1.5px solid #888;& th,& td{padding:5px}border-collapse:separate;caption-side:top;border-spacing:0;border-top:var(--bd);border-bottom:var(--bd);margin:auto;& caption{text-align:center;border-top:var(--bd);padding:.5em;& .lt-title{font-size:1.2em}& .lt-subtitle{font-size:.9em}}& th{font-weight:400}& tbody{& :not(:last-child) :is(td,th){border-bottom:1px solid #ddd}& .lt-row-group :is(td,th){border-bottom:1.5px solid #ddd}& .lt-row-group{text-align:left;&.lt-row-open{border-bottom-color:#0000}}& tr:not(:has(~tr th.lt-row-group)) th.lt-row-group{border-bottom:none}}& thead th{border-bottom:1px solid #888;&:not(:first-child){border-left:var(--bg)}&:not(:last-child){border-right:var(--bg)}}& thead{z-index:2;background:canvas;position:sticky;top:0}& .lt-type{opacity:.6;font-size:.8em}& .lt-indent{padding-left:1em}& .lt-spanner-row{& .lt-spanner{text-align:center;border-bottom:1px solid #bbb}& .lt-spanner-empty{border-bottom:none}}& .lt-summary{font-weight:700}& .lt-footer{& .lt-summary :is(td,th){border-top:1px solid #888}& .lt-footnote:not(.lt-footnote+*) td{border-top:1px solid #aaa}& .lt-source-note:first-child td{border-top:1px dashed #aaa}& .lt-source-note{font-style:italic}}& .lt-footnote,& .lt-source-note,& .lti-pager-row{font-size:.85em}& .al-r{text-align:right}& .al-c{text-align:center}& .lt-fnref{color:#06c;&:before{content:" ["}&:after{content:"]"}}}.lt-raw [title]:after{content:" (" attr(title) ")";background:#ffffe0;font-size:.85em}

((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
{
  "data": {
    "label": ["Chemotherapy Treatment", "Drug A", "Drug B", "Grade", "I", "II", "III"],
    "stat_1": ["", "23 (21, —)", "— (—, —)", "", "— (—, —)", "— (23, —)", "22 (17, —)"]
  },
  "ops": [
    {
      "type": "label",
      "labels": {
        "label": ["<strong>Characteristic</strong>"],
        "stat_1": ["<strong>Median Survival</strong>"]
      }
    },
    {
      "type": "align",
      "columns": ["label"],
      "align": "left"
    },
    {
      "type": "align",
      "columns": ["stat_1"],
      "align": "center"
    },
    {
      "type": "indent",
      "rows": [2, 3, 5, 6, 7],
      "level": 1
    }
  ],
  "auto_format": false,
  "auto_label": false
}
})
(t=>{"use strict";if(t.LT?.buildHtml)return;const n=(t,n)=>t.querySelector(n),o=t.LT?.cells||{},e=t=>String(t).replace(/&/g,"&amp;").replace(/[<]/g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"),s=t=>Array.isArray(t)?String(t[0]??""):e(t),l=(t,n)=>t?String(n??""):e(n),r=(t,n)=>!0===t||Array.isArray(t)&&t.includes(n),c=t=>"string"==typeof t?new Function(`return (${t})`)():t,a=t=>`<sup class="lt-fnref">${[].concat(t)}</sup>`,i=t=>t===1/0?"∞":t===-1/0?"-∞":String(t??""),u=t=>"number"==typeof t&&isFinite(t),f=t=>u(t)||Math.abs(t)===1/0,p=t=>t?.length&&"number"==typeof t.find(t=>null!=t),h=t=>(t.columns||Object.keys(t.data||{})).filter(n=>n in(t.data||{})),d=(t,n)=>{let o=n;for(const e of t)"label"===e.type&&null!=e.labels?.[n]&&(o=e.labels[n]);return o};function g(t,n,o,e){if(t===1/0)return"∞";if(t===-1/0)return"−∞";if(!u(t))return null;let s=null!=e?function(t){if(!/e/i.test(t))return t;const[,n,o,e="",s]=t.match(/^(-?)(\d+)(?:\.(\d+))?e([+-]?\d+)$/i),l=+s,r=o+e,c=o.length+l;let a;return a=c<=0?`0.${"0".repeat(-c)}${r}`:c>=r.length?r+"0".repeat(c-r.length):`${r.slice(0,c)}.${r.slice(c)}`,n+a}(t.toPrecision(e)):null!=n?t.toFixed(n):String(t);if(/^-0(\.0+)?$/.test(s)&&(s=s.slice(1)),o){const t=s.split(".");t[0]=t[0].replace(/\B(?=(\d{3})+(?!\d))/g,o),s=t.join(".")}return"-"===s[0]&&(s=`−${s.slice(1)}`),null!=n||o||null!=e?s:null}function m(t,n){if(!n)return t.filter(t=>""!==t).join(" ");let o=n,e="";for(;o;){const n=o.match(/<<(.*?)>>/);if(!n){e+=w(o,t);break}n.index>0&&(e+=w(o.slice(0,n.index),t));const s=n[1],l=[...s.matchAll(/\{(\d+)\}/g)].map(t=>+t[1]);l.length&&!l.every(n=>""!==t[n-1])||(e+=w(s,t)),o=o.slice(n.index+n[0].length)}return e}function w(t,n){return n.forEach((n,o)=>t=t.split(`{${o+1}}`).join(n)),t}const b=t=>{const n=t?.filter(t=>null!=t&&!isNaN(t));return n?.length&&n.every(t=>t instanceof Date)?t=>isNaN(t)?"":t.toLocaleString("sv"):null};function $(t){const n=t.data||{},o=t.ops||[],e=h(t),s=e.length?n[e[0]].length:0,l={};for(const t of e)l[t]=n[t].map(i);!function(t,n,o){if(!1===t.auto_format)return;const e=t.data||{},s=t.ops||[],l=h(t);for(const t of l){const o=b(e[t]);o&&e[t].forEach((e,s)=>{null!=e&&(n[t][s]=o(e))})}const r=new Set;for(const t of s)if("fmt_number"===t.type)for(const n of t.columns||l)r.add(n);for(const t of l){if(r.has(t))continue;const l=e[t];if(!p(l))continue;const c=d(s,t),a=/%|[ _](pct|percent)$/i.test(c);if(/year/i.test(c)&&l.every(t=>null==t||/^\d{4}$/.test(String(t))))continue;let i=0,h=0;for(const t of l){if(!u(t))continue;const n=Math.abs(a?100*t:t),o=n<1?0:Math.floor(Math.log10(n))+1;o>i&&(i=o);const e=String(t).match(/\.(\d+)/);if(!e)continue;const s=e[1].replace(/0+$/,"").length-(a?2:0);s>h&&(h=s)}h=Math.min(h,Math.max(4-i,0));for(let e=0;e<o;e++){const o=l[e];if(!f(o))continue;const s=g(a?100*o:o,h," ");null!=s&&(n[t][e]=s+(a?"%":""))}}}(t,l,s);const r=(t,o)=>{for(const e of t)if(n[e])for(let t=0;t<s;t++)o(e,t,n[e][t])};for(const t of o){const n=t.columns||e;switch(t.type){case"fmt_number":{const o=t.transform&&c(t.transform);r(n,(n,e,s)=>{if(!f(s))return;const r=!0===t.percent?+(100*s).toPrecision(15):s,c=t.percent?"%":"",a=g(r,t.decimals,t.big_mark??"",t.sig_digits),i=t.prefix||"",u=(t.suffix||"")+c,p=null!=a?i+a+u:i||u?i+String(r)+u:null;if(null!=p){const t=o?o(s,p):p;null!=t&&(l[n][e]=String(t))}});break}case"fmt_date":r(n,(n,o,e)=>{if(null==e)return;const s=e instanceof Date?e:new Date(/^\d{4}-\d\d-\d\d$/.test(e)?e+"T00:00":e);isNaN(s)||(l[n][o]=t.method?s[t.method]():t.options?s.toLocaleDateString(t.locale,t.options):s.toLocaleDateString(t.locale))});break;case"sub":r(n,(n,o,e)=>{null!=t.small&&u(e)&&0!==e&&Math.abs(e)<t.small?l[n][o]=t.small_text??`<${t.small}`:null!=t.zero&&0===e?l[n][o]=t.zero:null!=t.missing&&null==e&&(l[n][o]=t.missing)});break;case"merge":{const n=t.columns;if(!n||n.length<2)break;const o=n[0];for(let e=0;e<s;e++){const s=n.map(t=>l[t]?.[e]??"");l[o][e]=m(s,t.pattern)}break}}}const a=void 0===t.missing?"—":t.missing;if(a)for(const t of e)for(let o=0;o<s;o++)null==n[t][o]&&""===l[t][o]&&(l[t][o]=a);return{display:l,nRow:s}}function y(n){!function(t){if(!1===t.sort||!t.row_group)return;const n=t.data||{},o=[].concat(t.row_group),e=h(t),s=e.length?n[e[0]].length:0;if(!s)return;const l=Array.from({length:s},(t,n)=>n),r=(t.ops||[]).find(t=>"summary"===t.type),c=new Array(s).fill(0);for(const t of r?.rows||[])c[t-1]=1;r?.grand&&(c[r.grand-1]=2),l.sort((t,e)=>{for(const s of o){const o=n[s]?.[t],l=n[s]?.[e];if(o!=l){if(null==o)return 1;if(null==l)return-1;if(o<l)return-1;if(o>l)return 1}}return c[t]-c[e]});for(const t of e)n[t]=l.map(o=>n[t][o]);const a=new Array(s);for(let t=0;t<s;t++)a[l[t]]=t+1;for(const n of t.ops||[])n.rows&&(n.rows=n.rows.map(t=>a[t-1])),n.grand&&(n.grand=a[n.grand-1])}(n),function(t){const n=t.data||(t.data={}),o=n[h(t)[0]]?.length||0;for(const e of t.ops||[])"add_col"===e.type&&e.column&&!(e.column in n)&&(n[e.column]=new Array(o).fill(e.value??""),t.columns&&!t.columns.includes(e.column)&&(t.columns=[...t.columns,e.column]))}(n);const f=n.data||{},{display:g,nRow:m}=$(n),{visible:w,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:S,rowSpans:M,styles:j,spanners:E,cellMap:L,sum:k,footnotes:A,notes:T,header:O}=function(t){const n=t.data||{},e=t.ops||[],s=h(t),l=e.find(t=>"summary"===t.type),c=(s.length?n[s[0]].length:0)-(l?.grand?1:0),a=(t,n)=>{for(const o of e)o.type===t&&n(o)};let u="string"==typeof t.row_group;const f=Array.isArray(t.row_group)?t.row_group:t.row_group?[t.row_group]:[];u||1!==f.length||!1===t.auto_sep||p(n[f[0]])||!n[f[0]]?.some(t=>(t+"").length>20)||(u=!0);const g=new Set;for(const t of f)g.add(t);a("merge",t=>{!1!==t.hide&&t.columns&&t.columns.slice(1).forEach(t=>g.add(t))}),a("hide",t=>(t.columns||[]).forEach(t=>g.add(t)));let m=s.filter(t=>!g.has(t));a("move",t=>{const n=(t.columns||[]).filter(t=>m.includes(t));if(!n.length)return;const o=m.filter(t=>!n.includes(t));if(null==t.after)m=[...n,...o];else{const e=o.indexOf(t.after);e>=0&&(m=[...o.slice(0,e+1),...n,...o.slice(e+1)])}});const w=(t,n,o)=>{const e=m.indexOf(n);e>=0&&(t[e]=o)},b=m.map(t=>p(n[t])?"right":"left");a("align",t=>{for(const n of t.columns||[])w(b,n,t.align)});const $=n=>!1===t.auto_label?n:n.replace(/[._]/g," "),y=m.map($);let _,x;a("label",t=>{for(const[n,o]of Object.entries(t.labels||{}))w(y,n,o)}),a("width",t=>{if(t.table&&(x=t.table),t.widths){_||(_=m.map(()=>""));for(const[n,o]of Object.entries(t.widths))w(_,n,o)}});const v=new Array(c).fill(0);a("indent",t=>{if(t.rows)for(const n of t.rows)v[n-1]=t.level??1});const S=t=>{const n=[];for(let o=0;o<c;){const e=i(t[o]),s=[o+1];for(;++o<c&&i(t[o])===e;)s.push(o+1);n.push({label:e,rows:s})}return n};let M=[];if(u&&f.length&&n[f[0]]){const o=r(t.html_cols,f[0]);M.push(...S(n[f[0]]).map(t=>({...t,raw:o})))}a("row_group",t=>M.push({label:t.label,rows:t.rows})),a("group_order",t=>{if(!M.length)return;const n=[],o=[];for(const o of t.order||[]){const t=M.find(t=>t.label===o);t&&n.push(t)}for(const t of M)n.includes(t)||o.push(t);M=[...n,...o]});const j=[];if(!u&&f.length)for(const t of f){const o=new Array(c).fill(0);for(const e of S(n[t]||[]))o[e.rows[0]-1]=e.rows.length;j.push({col:t,label:d(e,t),spans:o})}const E=e.filter(t=>"style"===t.type);let L=(t.spanners||[]).map(t=>{const n=t.columns.slice().sort((t,n)=>m.indexOf(t)-m.indexOf(n));return{...t,columns:n}});if(t.auto_span){const n="string"==typeof t.auto_span?new RegExp(t.auto_span):/[._]/;L=[...L];for(let t=0;t<m.length;){const o=m[t].match(n);if(!o){t++;continue}const e=m[t].slice(0,o.index);let s=t+1;for(;s<m.length;){const t=m[s].match(n);if(!t||m[s].slice(0,t.index)!==e)break;s++}if(s-t>=2){L.push({label:e,columns:m.slice(t,s)});for(let o=t;o<s;o++){const t=m[o].match(n);t&&(y[o]=$(m[o].slice(t.index+t[0].length)))}}t=s}}const k={};for(const t of e){const n=o[t.type];if(!n)continue;const e=n.resolve(t)||{};for(const t of Object.keys(e))k[t]={rnd:n,cfg:e[t]}}return{visible:m,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:M,rowSpans:j,styles:E,spanners:L,cellMap:k,sum:l&&{by:l.by,rows:l.rows||[],grand:l.grand},footnotes:t.footnotes||[],notes:t.notes||[],header:t.header||{},nRow:c}}(n),H=new Set(k?[...k.rows,k.grand]:[]),R=m-(k?.grand?1:0),N={esc:e,isNum:u,str:i},D=function(t){const n=[],o={};return t.forEach(t=>{null==o[t.text]&&(o[t.text]=n.length+1,n.push(t.text))}),{order:n,idx:o}}(A),q=((t,n)=>(o,e)=>{const s=new Set;for(const l of t){const t=l.location;t.type===o&&("title"===o?t.group===e:"column_labels"===o?t.columns.includes(e):"column_spanners"===o?t.spanners.includes(e):"row_groups"===o&&("all"===t.match||"exact"===t.match&&t.values.includes(e)||"starts_with"===t.match&&e.startsWith(t.value)))&&s.add(n[l.text])}return[...s].sort((t,n)=>t-n)})(A,D.idx),F=M.length,W=w.length+F,B=t=>r(n.html_cols,t),C=[`<table class="lt-table"${x?` style="width:${x}"`:""}>`],z=t.LT?.plugins?.interactive&&n.interactive?.pager,P=!n._viewRows&&Array.isArray(z)&&z[0]?z[0]:0,I=(t,n)=>{const o=q(t,n);return o.length?a(o):""},K=(t,n)=>g[t]?.[n-1]??"",G=(t,n)=>n?` ${t}="${n}"`:"",J=w.map((t,n)=>((0===n&&S.length?"lt-indent ":"")+({right:"al-r",center:"al-c"}[b[n]]||"")).trimEnd()),Q=(t,n,o)=>{for(let e=1;e<=m;e++)if(!t||t.includes(e))for(const t of n||w){const n=w.indexOf(t);n>=0&&o(`${e},${n}`,t,e)}},U={},V={},X={},Y=(t,n,o,e)=>{t[n]=t[n]?t[n]+e+o:o};for(const t of j){const n=t.test&&c(t.test),o=t.rows&&!t.columns&&!n;if(o&&t.css)for(const n of t.rows)Y(X,n,t.css,";");Q(t.rows,t.columns?[].concat(t.columns):null,(e,s,l)=>{n&&!n(f[s][l-1])||(t.css&&!o&&Y(U,e,t.css,";"),t.class&&Y(V,e,t.class," "))})}const Z=(t,n)=>parseInt(t.slice(n,n+2),16),tt=t=>(t/=255)<=.04045?t/12.92:((t+.055)/1.055)**2.4,nt=t=>.2126*tt(t[0])+.7152*tt(t[1])+.0722*tt(t[2]);for(const t of(n.ops||[]).filter(t=>"color"===t.type))for(const n of[].concat(t.columns)){const o=(f[n]||[]).filter((t,n)=>u(t)&&!H.has(n+1)),e=t.palette,[s,l]=t.domain||[o.reduce((t,n)=>Math.min(t,n),1/0),o.reduce((t,n)=>Math.max(t,n),-1/0)];Q(null,[n],(n,o,r)=>{const c=f[o][r-1];if(!u(c)||H.has(r))return;const a=(e.length-1)*(l>s?Math.min(1,Math.max(0,(c-s)/(l-s))):0),i=Math.min(Math.floor(a),e.length-2),p=a-i,h=[1,3,5].map(t=>Math.round(Z(e[i],t)*(1-p)+Z(e[i+1],t)*p)),d=!1===t.contrast?"":";color:"+(nt(h)<.179?"#fff":"#000");Y(U,n,`background:rgb(${h})${d}`,";")})}_&&_.some(t=>t)&&(C.push("<colgroup>"),F&&C.push("<col>".repeat(F)),_.forEach(t=>C.push(`<col${G("style",t?`width:${t}`:"")}>`)),C.push("</colgroup>"));const ot=[["title","lt-title"],["subtitle","lt-subtitle"]].filter(([t])=>null!=O[t]&&""!==O[t]).map(([t,n])=>`<div class="${n}">${s(O[t])}${I("title",t)}</div>`);if(ot.length&&C.push('<caption class="lt-caption">',...ot,"</caption>"),C.push("<thead>"),E.length){const t='<th class="lt-spanner-empty"></th>';C.push('<tr class="lt-spanner-row">'),C.push(t.repeat(F));for(let n=0;n<w.length;){const o=E.find(t=>t.columns[0]===w[n]);o?(C.push(`<th colspan="${o.columns.length}" scope="colgroup" class="lt-spanner">${s(o.label)}${I("column_spanners",o.label)}</th>`),n+=o.columns.length):(C.push(t),n++)}C.push("</tr>")}C.push("<tr>");for(const t of M)C.push(`<th scope="col" class="lt-row-group">${s(t.label)}</th>`);w.forEach((t,o)=>C.push(`<th scope="col"${G("class",J[o])}${y[o]!==t?` title="${e(t)}"`:""}>${s(y[o])}${I("column_labels",t)}${n.types?`<br><span class="lt-type">${e(n.types[t])}</span>`:""}</th>`)),C.push("</tr></thead>");const et={};for(const t of A){if("body"!==t.location.type)continue;const n=D.idx[t.text];Q(t.location.rows,t.location.columns||[],t=>{const o=et[t]||=[];o.includes(n)||o.push(n)})}const st=(t,n)=>{C.push(`<tr${G("class",H.has(t)&&"lt-summary")}${G("style",X[t])}>`);for(let o=0;o<M.length;o++){const e=M[o];let s=n?n[o]:null;if(!n){const n=e.spans[t-1],o=(e.spans[t-2]||0)-1;s=n>0?{label:!0,open:n>1}:o>0?{fill:o}:null}s&&(s.label?C.push(`<th scope="row" class="lt-row-group${s.open?" lt-row-open":""}">${l(B(e.col),K(e.col,t))}${I("row_groups",i(f[e.col][t-1]))}</th>`):C.push(`<th class="lt-row-group"${G("rowspan",s.fill>1?s.fill:0)}></th>`))}const o=v[t-1]||0;for(let n=0;n<w.length;n++){const s=`${t},${n}`,r=w[n],c=et[s],u=V[s],p=[J[n],u].filter(Boolean).join(" ");let h=U[s]||"";0===n&&o&&(h=(h?h+";":"")+`padding-left:${o+1}em`);const d=L[r];if(d){const n=[p,d.rnd.cellClass?.(d.cfg)||""].filter(Boolean).join(" ");C.push(`<td${G("class",n)}${G("style",h)}>${d.rnd.cell(d.cfg,f,t,N)}${c?a(c.sort((t,n)=>t-n)):""}</td>`);continue}const m=i(f[r][t-1]),b=g[r][t-1],$=m!==b?` title="${e(m)}"`:"";C.push(`<td${G("class",p)}${G("style",h)}${$}>${l(B(r),b)}${c?a(c.sort((t,n)=>t-n)):""}</td>`)}C.push("</tr>")},lt=(t,n)=>`<tr class="lt-row-group"><th colspan="${W}" scope="colgroup">${l(n,t)}${I("row_groups",t)}</th></tr>`;if(C.push("<tbody>"),n._viewRows){const t=M.length?(t=>{const n=t.map(()=>[]);for(let o=0;o<M.length;o++){const e=t=>M.slice(0,o+1).map(n=>i(f[n.col][t-1])).join("\0");for(let s=0;s<t.length;){let l=s+1;const r=e(t[s]);for(;l<t.length&&e(t[l])===r;)l++;const c=l-s;n[s][o]={label:!0,open:c>1},c>1&&(n[s+1][o]={fill:c-1}),s=l}}return n})(n._viewRows.filter(t=>"number"==typeof t)):null;let o=0;for(const e of n._viewRows)e&&"object"==typeof e?C.push(lt(e.label,e.raw)):st(e,t?t[o++]:null)}else if(S.length){const t={};let n=0;for(const o of S){if(P&&n>=P)break;C.push(lt(o.label,o.raw));for(const e of o.rows)if(t[e]=1,st(e),P&&++n>=P)break}for(let o=1;o<=R&&(!P||n<P);o++)t[o]||(st(o),n++)}else{const t=P?Math.min(R,P):R;for(let n=1;n<=t;n++)st(n)}C.push("</tbody>");const rt=w.map(t=>L[t]&&L[t].rnd.foot?.(L[t].cfg,N)||""),ct=rt.some(t=>t);if(D.order.length||T.length||ct||k?.grand){const t=(t,n)=>`<tr class="${t}"><td colspan="${W}">${n}</td></tr>`;C.push('<tfoot class="lt-footer">'),k?.grand&&st(k.grand,M.map(()=>({fill:1}))),ct&&(C.push('<tr class="lt-plot-foot">'),C.push("<td></td>".repeat(F)),w.forEach((t,n)=>{const o=L[t],e=rt[n]&&o&&o.rnd.cellClass?.(o.cfg)||"",s=[J[n],e].filter(Boolean).join(" ");C.push(`<td${G("class",s)}>${rt[n]}</td>`)}),C.push("</tr>")),D.order.forEach((n,o)=>C.push(t("lt-footnote",`${a(o+1)} ${s(n)}`)));for(const n of T)C.push(t("lt-source-note",s(n)));C.push("</tfoot>")}C.push("</table>"),n._cols=w,n._display=g,n._tbl={labels:y,align:b,spanners:E,header:O,notes:T},n._groups=S.length?S:null,n._sum=k||null,n._indent=v.some(t=>t)?v:null,n._rowspan=M.length?M.map(t=>t.col):null;const at=n.wrap||{},it=["lt-wrap"].concat(at.class||[]).join(" "),ut=Object.keys(at).filter(t=>"class"!==t).map(t=>G(t,e(at[t]))).join(""),ft=n.rules?`<style>@scope{:scope{${[].concat(n.rules).join("")}}}</style>`:"";return`<div${G("class",it)}${ut}>${C.join("")}${ft}</div>`}const _=t.LT?.plugins||{},x=t.LT?.onMount||[],v=(t,n)=>{t._ltSpec=n;const o=t.tHead&&[...t.tHead.rows].pop(),e=(n._rowspan||[]).length;if(o){const s=t._ltHead={};(n._cols||[]).forEach((t,n)=>s[t]=o.cells[e+n])}return(t=>{const n=(t,n)=>{t.altKey&&n.classList.toggle("lt-raw")};t.onclick=o=>{1===o.detail&&n(o,t)},t.ondblclick=o=>{n(o,t.ownerDocument.documentElement)}})(t),x.forEach(o=>o(t,n)),t},S=t.LT?.d||{},M=(t,o)=>{o.data_key&&(o.data={...S[o.data_key]}),t.insertAdjacentHTML("afterend",y(o)),v(n(t.nextElementSibling,"table"),o)},j={push:t=>M(t.s,t.d)};(t.LT?.q||[]).forEach(j.push),t.LT={build:t=>M(document.currentScript,t),render:(t,o)=>(t.innerHTML=y(o),v(n(t,"table"),o)),refresh:t=>{const o=t?._ltSpec,e=t?.closest(".lt-wrap");if(!o||!e)return;e.insertAdjacentHTML("afterend",y(o));const s=e.nextElementSibling;return e.remove(),v(n(s,"table"),o)},buildHtml:y,plugins:_,onMount:x,cells:o,q:j,d:S,$:n,$$:(t,n)=>t.querySelectorAll(n),on:(t,n,o,e)=>t.addEventListener(n,o,e),off:(t,n,o)=>t.removeEventListener(n,o),numCol:p,dateFmt:b,asFn:c}})(window);



# Example 3 ----------------------------------
# a list of survfit objects, with a p-value and the counts
list(survfit(Surv(ttdeath, death) ~ 1, trial),
     survfit(Surv(ttdeath, death) ~ trt, trial)) |>
  tbl_survfit(times = c(12, 24)) |>
  add_n() |>
  add_nevent() |>
  add_p()


.lt-wrap{margin:1em auto;overflow-x:auto}.lt-table{--bg:4px solid transparent;--bd:1.5px solid #888;& th,& td{padding:5px}border-collapse:separate;caption-side:top;border-spacing:0;border-top:var(--bd);border-bottom:var(--bd);margin:auto;& caption{text-align:center;border-top:var(--bd);padding:.5em;& .lt-title{font-size:1.2em}& .lt-subtitle{font-size:.9em}}& th{font-weight:400}& tbody{& :not(:last-child) :is(td,th){border-bottom:1px solid #ddd}& .lt-row-group :is(td,th){border-bottom:1.5px solid #ddd}& .lt-row-group{text-align:left;&.lt-row-open{border-bottom-color:#0000}}& tr:not(:has(~tr th.lt-row-group)) th.lt-row-group{border-bottom:none}}& thead th{border-bottom:1px solid #888;&:not(:first-child){border-left:var(--bg)}&:not(:last-child){border-right:var(--bg)}}& thead{z-index:2;background:canvas;position:sticky;top:0}& .lt-type{opacity:.6;font-size:.8em}& .lt-indent{padding-left:1em}& .lt-spanner-row{& .lt-spanner{text-align:center;border-bottom:1px solid #bbb}& .lt-spanner-empty{border-bottom:none}}& .lt-summary{font-weight:700}& .lt-footer{& .lt-summary :is(td,th){border-top:1px solid #888}& .lt-footnote:not(.lt-footnote+*) td{border-top:1px solid #aaa}& .lt-source-note:first-child td{border-top:1px dashed #aaa}& .lt-source-note{font-style:italic}}& .lt-footnote,& .lt-source-note,& .lti-pager-row{font-size:.85em}& .al-r{text-align:right}& .al-c{text-align:center}& .lt-fnref{color:#06c;&:before{content:" ["}&:after{content:"]"}}}.lt-raw [title]:after{content:" (" attr(title) ")";background:#ffffe0;font-size:.85em}

((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
{
  "data": {
    "label": ["Overall", "Chemotherapy Treatment", "Drug A", "Drug B"],
    "N": ["200", "200", "", ""],
    "nevent": ["93", "93", "", ""],
    "stat_1": ["84% (79%, 89%)", "", "79% (71%, 88%)", "89% (83%, 95%)"],
    "stat_2": ["54% (47%, 61%)", "", "43% (34%, 54%)", "63% (54%, 73%)"],
    "p.value": ["", "0.007", "", ""]
  },
  "ops": [
    {
      "type": "label",
      "labels": {
        "label": ["<strong>Characteristic</strong>"],
        "N": ["<strong>N</strong>"],
        "nevent": ["<strong>Event N</strong>"],
        "stat_1": ["<strong>Time 12</strong>"],
        "stat_2": ["<strong>Time 24</strong>"],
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
      "columns": ["N", "nevent", "stat_1", "stat_2", "p.value"],
      "align": "center"
    },
    {
      "type": "indent",
      "rows": [3, 4],
      "level": 1
    }
  ],
  "auto_format": false,
  "auto_label": false,
  "footnotes": [
    {
      "text": ["Log-rank test"],
      "location": {
        "type": "column_labels",
        "columns": ["p.value"]
      }
    }
  ]
}
})
(t=>{"use strict";if(t.LT?.buildHtml)return;const n=(t,n)=>t.querySelector(n),o=t.LT?.cells||{},e=t=>String(t).replace(/&/g,"&amp;").replace(/[<]/g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"),s=t=>Array.isArray(t)?String(t[0]??""):e(t),l=(t,n)=>t?String(n??""):e(n),r=(t,n)=>!0===t||Array.isArray(t)&&t.includes(n),c=t=>"string"==typeof t?new Function(`return (${t})`)():t,a=t=>`<sup class="lt-fnref">${[].concat(t)}</sup>`,i=t=>t===1/0?"∞":t===-1/0?"-∞":String(t??""),u=t=>"number"==typeof t&&isFinite(t),f=t=>u(t)||Math.abs(t)===1/0,p=t=>t?.length&&"number"==typeof t.find(t=>null!=t),h=t=>(t.columns||Object.keys(t.data||{})).filter(n=>n in(t.data||{})),d=(t,n)=>{let o=n;for(const e of t)"label"===e.type&&null!=e.labels?.[n]&&(o=e.labels[n]);return o};function g(t,n,o,e){if(t===1/0)return"∞";if(t===-1/0)return"−∞";if(!u(t))return null;let s=null!=e?function(t){if(!/e/i.test(t))return t;const[,n,o,e="",s]=t.match(/^(-?)(\d+)(?:\.(\d+))?e([+-]?\d+)$/i),l=+s,r=o+e,c=o.length+l;let a;return a=c<=0?`0.${"0".repeat(-c)}${r}`:c>=r.length?r+"0".repeat(c-r.length):`${r.slice(0,c)}.${r.slice(c)}`,n+a}(t.toPrecision(e)):null!=n?t.toFixed(n):String(t);if(/^-0(\.0+)?$/.test(s)&&(s=s.slice(1)),o){const t=s.split(".");t[0]=t[0].replace(/\B(?=(\d{3})+(?!\d))/g,o),s=t.join(".")}return"-"===s[0]&&(s=`−${s.slice(1)}`),null!=n||o||null!=e?s:null}function m(t,n){if(!n)return t.filter(t=>""!==t).join(" ");let o=n,e="";for(;o;){const n=o.match(/<<(.*?)>>/);if(!n){e+=w(o,t);break}n.index>0&&(e+=w(o.slice(0,n.index),t));const s=n[1],l=[...s.matchAll(/\{(\d+)\}/g)].map(t=>+t[1]);l.length&&!l.every(n=>""!==t[n-1])||(e+=w(s,t)),o=o.slice(n.index+n[0].length)}return e}function w(t,n){return n.forEach((n,o)=>t=t.split(`{${o+1}}`).join(n)),t}const b=t=>{const n=t?.filter(t=>null!=t&&!isNaN(t));return n?.length&&n.every(t=>t instanceof Date)?t=>isNaN(t)?"":t.toLocaleString("sv"):null};function $(t){const n=t.data||{},o=t.ops||[],e=h(t),s=e.length?n[e[0]].length:0,l={};for(const t of e)l[t]=n[t].map(i);!function(t,n,o){if(!1===t.auto_format)return;const e=t.data||{},s=t.ops||[],l=h(t);for(const t of l){const o=b(e[t]);o&&e[t].forEach((e,s)=>{null!=e&&(n[t][s]=o(e))})}const r=new Set;for(const t of s)if("fmt_number"===t.type)for(const n of t.columns||l)r.add(n);for(const t of l){if(r.has(t))continue;const l=e[t];if(!p(l))continue;const c=d(s,t),a=/%|[ _](pct|percent)$/i.test(c);if(/year/i.test(c)&&l.every(t=>null==t||/^\d{4}$/.test(String(t))))continue;let i=0,h=0;for(const t of l){if(!u(t))continue;const n=Math.abs(a?100*t:t),o=n<1?0:Math.floor(Math.log10(n))+1;o>i&&(i=o);const e=String(t).match(/\.(\d+)/);if(!e)continue;const s=e[1].replace(/0+$/,"").length-(a?2:0);s>h&&(h=s)}h=Math.min(h,Math.max(4-i,0));for(let e=0;e<o;e++){const o=l[e];if(!f(o))continue;const s=g(a?100*o:o,h," ");null!=s&&(n[t][e]=s+(a?"%":""))}}}(t,l,s);const r=(t,o)=>{for(const e of t)if(n[e])for(let t=0;t<s;t++)o(e,t,n[e][t])};for(const t of o){const n=t.columns||e;switch(t.type){case"fmt_number":{const o=t.transform&&c(t.transform);r(n,(n,e,s)=>{if(!f(s))return;const r=!0===t.percent?+(100*s).toPrecision(15):s,c=t.percent?"%":"",a=g(r,t.decimals,t.big_mark??"",t.sig_digits),i=t.prefix||"",u=(t.suffix||"")+c,p=null!=a?i+a+u:i||u?i+String(r)+u:null;if(null!=p){const t=o?o(s,p):p;null!=t&&(l[n][e]=String(t))}});break}case"fmt_date":r(n,(n,o,e)=>{if(null==e)return;const s=e instanceof Date?e:new Date(/^\d{4}-\d\d-\d\d$/.test(e)?e+"T00:00":e);isNaN(s)||(l[n][o]=t.method?s[t.method]():t.options?s.toLocaleDateString(t.locale,t.options):s.toLocaleDateString(t.locale))});break;case"sub":r(n,(n,o,e)=>{null!=t.small&&u(e)&&0!==e&&Math.abs(e)<t.small?l[n][o]=t.small_text??`<${t.small}`:null!=t.zero&&0===e?l[n][o]=t.zero:null!=t.missing&&null==e&&(l[n][o]=t.missing)});break;case"merge":{const n=t.columns;if(!n||n.length<2)break;const o=n[0];for(let e=0;e<s;e++){const s=n.map(t=>l[t]?.[e]??"");l[o][e]=m(s,t.pattern)}break}}}const a=void 0===t.missing?"—":t.missing;if(a)for(const t of e)for(let o=0;o<s;o++)null==n[t][o]&&""===l[t][o]&&(l[t][o]=a);return{display:l,nRow:s}}function y(n){!function(t){if(!1===t.sort||!t.row_group)return;const n=t.data||{},o=[].concat(t.row_group),e=h(t),s=e.length?n[e[0]].length:0;if(!s)return;const l=Array.from({length:s},(t,n)=>n),r=(t.ops||[]).find(t=>"summary"===t.type),c=new Array(s).fill(0);for(const t of r?.rows||[])c[t-1]=1;r?.grand&&(c[r.grand-1]=2),l.sort((t,e)=>{for(const s of o){const o=n[s]?.[t],l=n[s]?.[e];if(o!=l){if(null==o)return 1;if(null==l)return-1;if(o<l)return-1;if(o>l)return 1}}return c[t]-c[e]});for(const t of e)n[t]=l.map(o=>n[t][o]);const a=new Array(s);for(let t=0;t<s;t++)a[l[t]]=t+1;for(const n of t.ops||[])n.rows&&(n.rows=n.rows.map(t=>a[t-1])),n.grand&&(n.grand=a[n.grand-1])}(n),function(t){const n=t.data||(t.data={}),o=n[h(t)[0]]?.length||0;for(const e of t.ops||[])"add_col"===e.type&&e.column&&!(e.column in n)&&(n[e.column]=new Array(o).fill(e.value??""),t.columns&&!t.columns.includes(e.column)&&(t.columns=[...t.columns,e.column]))}(n);const f=n.data||{},{display:g,nRow:m}=$(n),{visible:w,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:S,rowSpans:M,styles:j,spanners:E,cellMap:L,sum:k,footnotes:A,notes:T,header:O}=function(t){const n=t.data||{},e=t.ops||[],s=h(t),l=e.find(t=>"summary"===t.type),c=(s.length?n[s[0]].length:0)-(l?.grand?1:0),a=(t,n)=>{for(const o of e)o.type===t&&n(o)};let u="string"==typeof t.row_group;const f=Array.isArray(t.row_group)?t.row_group:t.row_group?[t.row_group]:[];u||1!==f.length||!1===t.auto_sep||p(n[f[0]])||!n[f[0]]?.some(t=>(t+"").length>20)||(u=!0);const g=new Set;for(const t of f)g.add(t);a("merge",t=>{!1!==t.hide&&t.columns&&t.columns.slice(1).forEach(t=>g.add(t))}),a("hide",t=>(t.columns||[]).forEach(t=>g.add(t)));let m=s.filter(t=>!g.has(t));a("move",t=>{const n=(t.columns||[]).filter(t=>m.includes(t));if(!n.length)return;const o=m.filter(t=>!n.includes(t));if(null==t.after)m=[...n,...o];else{const e=o.indexOf(t.after);e>=0&&(m=[...o.slice(0,e+1),...n,...o.slice(e+1)])}});const w=(t,n,o)=>{const e=m.indexOf(n);e>=0&&(t[e]=o)},b=m.map(t=>p(n[t])?"right":"left");a("align",t=>{for(const n of t.columns||[])w(b,n,t.align)});const $=n=>!1===t.auto_label?n:n.replace(/[._]/g," "),y=m.map($);let _,x;a("label",t=>{for(const[n,o]of Object.entries(t.labels||{}))w(y,n,o)}),a("width",t=>{if(t.table&&(x=t.table),t.widths){_||(_=m.map(()=>""));for(const[n,o]of Object.entries(t.widths))w(_,n,o)}});const v=new Array(c).fill(0);a("indent",t=>{if(t.rows)for(const n of t.rows)v[n-1]=t.level??1});const S=t=>{const n=[];for(let o=0;o<c;){const e=i(t[o]),s=[o+1];for(;++o<c&&i(t[o])===e;)s.push(o+1);n.push({label:e,rows:s})}return n};let M=[];if(u&&f.length&&n[f[0]]){const o=r(t.html_cols,f[0]);M.push(...S(n[f[0]]).map(t=>({...t,raw:o})))}a("row_group",t=>M.push({label:t.label,rows:t.rows})),a("group_order",t=>{if(!M.length)return;const n=[],o=[];for(const o of t.order||[]){const t=M.find(t=>t.label===o);t&&n.push(t)}for(const t of M)n.includes(t)||o.push(t);M=[...n,...o]});const j=[];if(!u&&f.length)for(const t of f){const o=new Array(c).fill(0);for(const e of S(n[t]||[]))o[e.rows[0]-1]=e.rows.length;j.push({col:t,label:d(e,t),spans:o})}const E=e.filter(t=>"style"===t.type);let L=(t.spanners||[]).map(t=>{const n=t.columns.slice().sort((t,n)=>m.indexOf(t)-m.indexOf(n));return{...t,columns:n}});if(t.auto_span){const n="string"==typeof t.auto_span?new RegExp(t.auto_span):/[._]/;L=[...L];for(let t=0;t<m.length;){const o=m[t].match(n);if(!o){t++;continue}const e=m[t].slice(0,o.index);let s=t+1;for(;s<m.length;){const t=m[s].match(n);if(!t||m[s].slice(0,t.index)!==e)break;s++}if(s-t>=2){L.push({label:e,columns:m.slice(t,s)});for(let o=t;o<s;o++){const t=m[o].match(n);t&&(y[o]=$(m[o].slice(t.index+t[0].length)))}}t=s}}const k={};for(const t of e){const n=o[t.type];if(!n)continue;const e=n.resolve(t)||{};for(const t of Object.keys(e))k[t]={rnd:n,cfg:e[t]}}return{visible:m,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:M,rowSpans:j,styles:E,spanners:L,cellMap:k,sum:l&&{by:l.by,rows:l.rows||[],grand:l.grand},footnotes:t.footnotes||[],notes:t.notes||[],header:t.header||{},nRow:c}}(n),H=new Set(k?[...k.rows,k.grand]:[]),R=m-(k?.grand?1:0),N={esc:e,isNum:u,str:i},D=function(t){const n=[],o={};return t.forEach(t=>{null==o[t.text]&&(o[t.text]=n.length+1,n.push(t.text))}),{order:n,idx:o}}(A),q=((t,n)=>(o,e)=>{const s=new Set;for(const l of t){const t=l.location;t.type===o&&("title"===o?t.group===e:"column_labels"===o?t.columns.includes(e):"column_spanners"===o?t.spanners.includes(e):"row_groups"===o&&("all"===t.match||"exact"===t.match&&t.values.includes(e)||"starts_with"===t.match&&e.startsWith(t.value)))&&s.add(n[l.text])}return[...s].sort((t,n)=>t-n)})(A,D.idx),F=M.length,W=w.length+F,B=t=>r(n.html_cols,t),C=[`<table class="lt-table"${x?` style="width:${x}"`:""}>`],z=t.LT?.plugins?.interactive&&n.interactive?.pager,P=!n._viewRows&&Array.isArray(z)&&z[0]?z[0]:0,I=(t,n)=>{const o=q(t,n);return o.length?a(o):""},K=(t,n)=>g[t]?.[n-1]??"",G=(t,n)=>n?` ${t}="${n}"`:"",J=w.map((t,n)=>((0===n&&S.length?"lt-indent ":"")+({right:"al-r",center:"al-c"}[b[n]]||"")).trimEnd()),Q=(t,n,o)=>{for(let e=1;e<=m;e++)if(!t||t.includes(e))for(const t of n||w){const n=w.indexOf(t);n>=0&&o(`${e},${n}`,t,e)}},U={},V={},X={},Y=(t,n,o,e)=>{t[n]=t[n]?t[n]+e+o:o};for(const t of j){const n=t.test&&c(t.test),o=t.rows&&!t.columns&&!n;if(o&&t.css)for(const n of t.rows)Y(X,n,t.css,";");Q(t.rows,t.columns?[].concat(t.columns):null,(e,s,l)=>{n&&!n(f[s][l-1])||(t.css&&!o&&Y(U,e,t.css,";"),t.class&&Y(V,e,t.class," "))})}const Z=(t,n)=>parseInt(t.slice(n,n+2),16),tt=t=>(t/=255)<=.04045?t/12.92:((t+.055)/1.055)**2.4,nt=t=>.2126*tt(t[0])+.7152*tt(t[1])+.0722*tt(t[2]);for(const t of(n.ops||[]).filter(t=>"color"===t.type))for(const n of[].concat(t.columns)){const o=(f[n]||[]).filter((t,n)=>u(t)&&!H.has(n+1)),e=t.palette,[s,l]=t.domain||[o.reduce((t,n)=>Math.min(t,n),1/0),o.reduce((t,n)=>Math.max(t,n),-1/0)];Q(null,[n],(n,o,r)=>{const c=f[o][r-1];if(!u(c)||H.has(r))return;const a=(e.length-1)*(l>s?Math.min(1,Math.max(0,(c-s)/(l-s))):0),i=Math.min(Math.floor(a),e.length-2),p=a-i,h=[1,3,5].map(t=>Math.round(Z(e[i],t)*(1-p)+Z(e[i+1],t)*p)),d=!1===t.contrast?"":";color:"+(nt(h)<.179?"#fff":"#000");Y(U,n,`background:rgb(${h})${d}`,";")})}_&&_.some(t=>t)&&(C.push("<colgroup>"),F&&C.push("<col>".repeat(F)),_.forEach(t=>C.push(`<col${G("style",t?`width:${t}`:"")}>`)),C.push("</colgroup>"));const ot=[["title","lt-title"],["subtitle","lt-subtitle"]].filter(([t])=>null!=O[t]&&""!==O[t]).map(([t,n])=>`<div class="${n}">${s(O[t])}${I("title",t)}</div>`);if(ot.length&&C.push('<caption class="lt-caption">',...ot,"</caption>"),C.push("<thead>"),E.length){const t='<th class="lt-spanner-empty"></th>';C.push('<tr class="lt-spanner-row">'),C.push(t.repeat(F));for(let n=0;n<w.length;){const o=E.find(t=>t.columns[0]===w[n]);o?(C.push(`<th colspan="${o.columns.length}" scope="colgroup" class="lt-spanner">${s(o.label)}${I("column_spanners",o.label)}</th>`),n+=o.columns.length):(C.push(t),n++)}C.push("</tr>")}C.push("<tr>");for(const t of M)C.push(`<th scope="col" class="lt-row-group">${s(t.label)}</th>`);w.forEach((t,o)=>C.push(`<th scope="col"${G("class",J[o])}${y[o]!==t?` title="${e(t)}"`:""}>${s(y[o])}${I("column_labels",t)}${n.types?`<br><span class="lt-type">${e(n.types[t])}</span>`:""}</th>`)),C.push("</tr></thead>");const et={};for(const t of A){if("body"!==t.location.type)continue;const n=D.idx[t.text];Q(t.location.rows,t.location.columns||[],t=>{const o=et[t]||=[];o.includes(n)||o.push(n)})}const st=(t,n)=>{C.push(`<tr${G("class",H.has(t)&&"lt-summary")}${G("style",X[t])}>`);for(let o=0;o<M.length;o++){const e=M[o];let s=n?n[o]:null;if(!n){const n=e.spans[t-1],o=(e.spans[t-2]||0)-1;s=n>0?{label:!0,open:n>1}:o>0?{fill:o}:null}s&&(s.label?C.push(`<th scope="row" class="lt-row-group${s.open?" lt-row-open":""}">${l(B(e.col),K(e.col,t))}${I("row_groups",i(f[e.col][t-1]))}</th>`):C.push(`<th class="lt-row-group"${G("rowspan",s.fill>1?s.fill:0)}></th>`))}const o=v[t-1]||0;for(let n=0;n<w.length;n++){const s=`${t},${n}`,r=w[n],c=et[s],u=V[s],p=[J[n],u].filter(Boolean).join(" ");let h=U[s]||"";0===n&&o&&(h=(h?h+";":"")+`padding-left:${o+1}em`);const d=L[r];if(d){const n=[p,d.rnd.cellClass?.(d.cfg)||""].filter(Boolean).join(" ");C.push(`<td${G("class",n)}${G("style",h)}>${d.rnd.cell(d.cfg,f,t,N)}${c?a(c.sort((t,n)=>t-n)):""}</td>`);continue}const m=i(f[r][t-1]),b=g[r][t-1],$=m!==b?` title="${e(m)}"`:"";C.push(`<td${G("class",p)}${G("style",h)}${$}>${l(B(r),b)}${c?a(c.sort((t,n)=>t-n)):""}</td>`)}C.push("</tr>")},lt=(t,n)=>`<tr class="lt-row-group"><th colspan="${W}" scope="colgroup">${l(n,t)}${I("row_groups",t)}</th></tr>`;if(C.push("<tbody>"),n._viewRows){const t=M.length?(t=>{const n=t.map(()=>[]);for(let o=0;o<M.length;o++){const e=t=>M.slice(0,o+1).map(n=>i(f[n.col][t-1])).join("\0");for(let s=0;s<t.length;){let l=s+1;const r=e(t[s]);for(;l<t.length&&e(t[l])===r;)l++;const c=l-s;n[s][o]={label:!0,open:c>1},c>1&&(n[s+1][o]={fill:c-1}),s=l}}return n})(n._viewRows.filter(t=>"number"==typeof t)):null;let o=0;for(const e of n._viewRows)e&&"object"==typeof e?C.push(lt(e.label,e.raw)):st(e,t?t[o++]:null)}else if(S.length){const t={};let n=0;for(const o of S){if(P&&n>=P)break;C.push(lt(o.label,o.raw));for(const e of o.rows)if(t[e]=1,st(e),P&&++n>=P)break}for(let o=1;o<=R&&(!P||n<P);o++)t[o]||(st(o),n++)}else{const t=P?Math.min(R,P):R;for(let n=1;n<=t;n++)st(n)}C.push("</tbody>");const rt=w.map(t=>L[t]&&L[t].rnd.foot?.(L[t].cfg,N)||""),ct=rt.some(t=>t);if(D.order.length||T.length||ct||k?.grand){const t=(t,n)=>`<tr class="${t}"><td colspan="${W}">${n}</td></tr>`;C.push('<tfoot class="lt-footer">'),k?.grand&&st(k.grand,M.map(()=>({fill:1}))),ct&&(C.push('<tr class="lt-plot-foot">'),C.push("<td></td>".repeat(F)),w.forEach((t,n)=>{const o=L[t],e=rt[n]&&o&&o.rnd.cellClass?.(o.cfg)||"",s=[J[n],e].filter(Boolean).join(" ");C.push(`<td${G("class",s)}>${rt[n]}</td>`)}),C.push("</tr>")),D.order.forEach((n,o)=>C.push(t("lt-footnote",`${a(o+1)} ${s(n)}`)));for(const n of T)C.push(t("lt-source-note",s(n)));C.push("</tfoot>")}C.push("</table>"),n._cols=w,n._display=g,n._tbl={labels:y,align:b,spanners:E,header:O,notes:T},n._groups=S.length?S:null,n._sum=k||null,n._indent=v.some(t=>t)?v:null,n._rowspan=M.length?M.map(t=>t.col):null;const at=n.wrap||{},it=["lt-wrap"].concat(at.class||[]).join(" "),ut=Object.keys(at).filter(t=>"class"!==t).map(t=>G(t,e(at[t]))).join(""),ft=n.rules?`<style>@scope{:scope{${[].concat(n.rules).join("")}}}</style>`:"";return`<div${G("class",it)}${ut}>${C.join("")}${ft}</div>`}const _=t.LT?.plugins||{},x=t.LT?.onMount||[],v=(t,n)=>{t._ltSpec=n;const o=t.tHead&&[...t.tHead.rows].pop(),e=(n._rowspan||[]).length;if(o){const s=t._ltHead={};(n._cols||[]).forEach((t,n)=>s[t]=o.cells[e+n])}return(t=>{const n=(t,n)=>{t.altKey&&n.classList.toggle("lt-raw")};t.onclick=o=>{1===o.detail&&n(o,t)},t.ondblclick=o=>{n(o,t.ownerDocument.documentElement)}})(t),x.forEach(o=>o(t,n)),t},S=t.LT?.d||{},M=(t,o)=>{o.data_key&&(o.data={...S[o.data_key]}),t.insertAdjacentHTML("afterend",y(o)),v(n(t.nextElementSibling,"table"),o)},j={push:t=>M(t.s,t.d)};(t.LT?.q||[]).forEach(j.push),t.LT={build:t=>M(document.currentScript,t),render:(t,o)=>(t.innerHTML=y(o),v(n(t,"table"),o)),refresh:t=>{const o=t?._ltSpec,e=t?.closest(".lt-wrap");if(!o||!e)return;e.insertAdjacentHTML("afterend",y(o));const s=e.nextElementSibling;return e.remove(),v(n(s,"table"),o)},buildHtml:y,plugins:_,onMount:x,cells:o,q:j,d:S,$:n,$$:(t,n)=>t.querySelectorAll(n),on:(t,n,o,e)=>t.addEventListener(n,o,e),off:(t,n,o)=>t.removeEventListener(n,o),numCol:p,dateFmt:b,asFn:c}})(window);



# Example 4 ----------------------------------
# a competing-risks model: the probability of death from cancer
set.seed(1123)
trial2 <- trial
trial2$death_cr <- factor(ifelse(
  trial2$death == 0, "censor",
  ifelse(runif(nrow(trial2)) < 0.5, "death from cancer", "death other causes")
))
survfit(Surv(ttdeath, death_cr) ~ grade, data = trial2) |>
  tbl_survfit(times = c(12, 24), label = "Tumor Grade")
#> Multi-state model detected. Showing probabilities into state 'death from cancer'.


.lt-wrap{margin:1em auto;overflow-x:auto}.lt-table{--bg:4px solid transparent;--bd:1.5px solid #888;& th,& td{padding:5px}border-collapse:separate;caption-side:top;border-spacing:0;border-top:var(--bd);border-bottom:var(--bd);margin:auto;& caption{text-align:center;border-top:var(--bd);padding:.5em;& .lt-title{font-size:1.2em}& .lt-subtitle{font-size:.9em}}& th{font-weight:400}& tbody{& :not(:last-child) :is(td,th){border-bottom:1px solid #ddd}& .lt-row-group :is(td,th){border-bottom:1.5px solid #ddd}& .lt-row-group{text-align:left;&.lt-row-open{border-bottom-color:#0000}}& tr:not(:has(~tr th.lt-row-group)) th.lt-row-group{border-bottom:none}}& thead th{border-bottom:1px solid #888;&:not(:first-child){border-left:var(--bg)}&:not(:last-child){border-right:var(--bg)}}& thead{z-index:2;background:canvas;position:sticky;top:0}& .lt-type{opacity:.6;font-size:.8em}& .lt-indent{padding-left:1em}& .lt-spanner-row{& .lt-spanner{text-align:center;border-bottom:1px solid #bbb}& .lt-spanner-empty{border-bottom:none}}& .lt-summary{font-weight:700}& .lt-footer{& .lt-summary :is(td,th){border-top:1px solid #888}& .lt-footnote:not(.lt-footnote+*) td{border-top:1px solid #aaa}& .lt-source-note:first-child td{border-top:1px dashed #aaa}& .lt-source-note{font-style:italic}}& .lt-footnote,& .lt-source-note,& .lti-pager-row{font-size:.85em}& .al-r{text-align:right}& .al-c{text-align:center}& .lt-fnref{color:#06c;&:before{content:" ["}&:after{content:"]"}}}.lt-raw [title]:after{content:" (" attr(title) ")";background:#ffffe0;font-size:.85em}

((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
{
  "data": {
    "label": ["Tumor Grade", "I", "II", "III"],
    "stat_1": ["", "9.7% (4.5%, 21%)", "3.6% (1.2%, 11%)", "13% (6.4%, 25%)"],
    "stat_2": ["", "13% (6.8%, 25%)", "22% (14%, 33%)", "31% (21%, 46%)"]
  },
  "ops": [
    {
      "type": "label",
      "labels": {
        "label": ["<strong>Characteristic</strong>"],
        "stat_1": ["<strong>Time 12</strong>"],
        "stat_2": ["<strong>Time 24</strong>"]
      }
    },
    {
      "type": "align",
      "columns": ["label"],
      "align": "left"
    },
    {
      "type": "align",
      "columns": ["stat_1", "stat_2"],
      "align": "center"
    },
    {
      "type": "indent",
      "rows": [2, 3, 4],
      "level": 1
    }
  ],
  "auto_format": false,
  "auto_label": false
}
})
(t=>{"use strict";if(t.LT?.buildHtml)return;const n=(t,n)=>t.querySelector(n),o=t.LT?.cells||{},e=t=>String(t).replace(/&/g,"&amp;").replace(/[<]/g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"),s=t=>Array.isArray(t)?String(t[0]??""):e(t),l=(t,n)=>t?String(n??""):e(n),r=(t,n)=>!0===t||Array.isArray(t)&&t.includes(n),c=t=>"string"==typeof t?new Function(`return (${t})`)():t,a=t=>`<sup class="lt-fnref">${[].concat(t)}</sup>`,i=t=>t===1/0?"∞":t===-1/0?"-∞":String(t??""),u=t=>"number"==typeof t&&isFinite(t),f=t=>u(t)||Math.abs(t)===1/0,p=t=>t?.length&&"number"==typeof t.find(t=>null!=t),h=t=>(t.columns||Object.keys(t.data||{})).filter(n=>n in(t.data||{})),d=(t,n)=>{let o=n;for(const e of t)"label"===e.type&&null!=e.labels?.[n]&&(o=e.labels[n]);return o};function g(t,n,o,e){if(t===1/0)return"∞";if(t===-1/0)return"−∞";if(!u(t))return null;let s=null!=e?function(t){if(!/e/i.test(t))return t;const[,n,o,e="",s]=t.match(/^(-?)(\d+)(?:\.(\d+))?e([+-]?\d+)$/i),l=+s,r=o+e,c=o.length+l;let a;return a=c<=0?`0.${"0".repeat(-c)}${r}`:c>=r.length?r+"0".repeat(c-r.length):`${r.slice(0,c)}.${r.slice(c)}`,n+a}(t.toPrecision(e)):null!=n?t.toFixed(n):String(t);if(/^-0(\.0+)?$/.test(s)&&(s=s.slice(1)),o){const t=s.split(".");t[0]=t[0].replace(/\B(?=(\d{3})+(?!\d))/g,o),s=t.join(".")}return"-"===s[0]&&(s=`−${s.slice(1)}`),null!=n||o||null!=e?s:null}function m(t,n){if(!n)return t.filter(t=>""!==t).join(" ");let o=n,e="";for(;o;){const n=o.match(/<<(.*?)>>/);if(!n){e+=w(o,t);break}n.index>0&&(e+=w(o.slice(0,n.index),t));const s=n[1],l=[...s.matchAll(/\{(\d+)\}/g)].map(t=>+t[1]);l.length&&!l.every(n=>""!==t[n-1])||(e+=w(s,t)),o=o.slice(n.index+n[0].length)}return e}function w(t,n){return n.forEach((n,o)=>t=t.split(`{${o+1}}`).join(n)),t}const b=t=>{const n=t?.filter(t=>null!=t&&!isNaN(t));return n?.length&&n.every(t=>t instanceof Date)?t=>isNaN(t)?"":t.toLocaleString("sv"):null};function $(t){const n=t.data||{},o=t.ops||[],e=h(t),s=e.length?n[e[0]].length:0,l={};for(const t of e)l[t]=n[t].map(i);!function(t,n,o){if(!1===t.auto_format)return;const e=t.data||{},s=t.ops||[],l=h(t);for(const t of l){const o=b(e[t]);o&&e[t].forEach((e,s)=>{null!=e&&(n[t][s]=o(e))})}const r=new Set;for(const t of s)if("fmt_number"===t.type)for(const n of t.columns||l)r.add(n);for(const t of l){if(r.has(t))continue;const l=e[t];if(!p(l))continue;const c=d(s,t),a=/%|[ _](pct|percent)$/i.test(c);if(/year/i.test(c)&&l.every(t=>null==t||/^\d{4}$/.test(String(t))))continue;let i=0,h=0;for(const t of l){if(!u(t))continue;const n=Math.abs(a?100*t:t),o=n<1?0:Math.floor(Math.log10(n))+1;o>i&&(i=o);const e=String(t).match(/\.(\d+)/);if(!e)continue;const s=e[1].replace(/0+$/,"").length-(a?2:0);s>h&&(h=s)}h=Math.min(h,Math.max(4-i,0));for(let e=0;e<o;e++){const o=l[e];if(!f(o))continue;const s=g(a?100*o:o,h," ");null!=s&&(n[t][e]=s+(a?"%":""))}}}(t,l,s);const r=(t,o)=>{for(const e of t)if(n[e])for(let t=0;t<s;t++)o(e,t,n[e][t])};for(const t of o){const n=t.columns||e;switch(t.type){case"fmt_number":{const o=t.transform&&c(t.transform);r(n,(n,e,s)=>{if(!f(s))return;const r=!0===t.percent?+(100*s).toPrecision(15):s,c=t.percent?"%":"",a=g(r,t.decimals,t.big_mark??"",t.sig_digits),i=t.prefix||"",u=(t.suffix||"")+c,p=null!=a?i+a+u:i||u?i+String(r)+u:null;if(null!=p){const t=o?o(s,p):p;null!=t&&(l[n][e]=String(t))}});break}case"fmt_date":r(n,(n,o,e)=>{if(null==e)return;const s=e instanceof Date?e:new Date(/^\d{4}-\d\d-\d\d$/.test(e)?e+"T00:00":e);isNaN(s)||(l[n][o]=t.method?s[t.method]():t.options?s.toLocaleDateString(t.locale,t.options):s.toLocaleDateString(t.locale))});break;case"sub":r(n,(n,o,e)=>{null!=t.small&&u(e)&&0!==e&&Math.abs(e)<t.small?l[n][o]=t.small_text??`<${t.small}`:null!=t.zero&&0===e?l[n][o]=t.zero:null!=t.missing&&null==e&&(l[n][o]=t.missing)});break;case"merge":{const n=t.columns;if(!n||n.length<2)break;const o=n[0];for(let e=0;e<s;e++){const s=n.map(t=>l[t]?.[e]??"");l[o][e]=m(s,t.pattern)}break}}}const a=void 0===t.missing?"—":t.missing;if(a)for(const t of e)for(let o=0;o<s;o++)null==n[t][o]&&""===l[t][o]&&(l[t][o]=a);return{display:l,nRow:s}}function y(n){!function(t){if(!1===t.sort||!t.row_group)return;const n=t.data||{},o=[].concat(t.row_group),e=h(t),s=e.length?n[e[0]].length:0;if(!s)return;const l=Array.from({length:s},(t,n)=>n),r=(t.ops||[]).find(t=>"summary"===t.type),c=new Array(s).fill(0);for(const t of r?.rows||[])c[t-1]=1;r?.grand&&(c[r.grand-1]=2),l.sort((t,e)=>{for(const s of o){const o=n[s]?.[t],l=n[s]?.[e];if(o!=l){if(null==o)return 1;if(null==l)return-1;if(o<l)return-1;if(o>l)return 1}}return c[t]-c[e]});for(const t of e)n[t]=l.map(o=>n[t][o]);const a=new Array(s);for(let t=0;t<s;t++)a[l[t]]=t+1;for(const n of t.ops||[])n.rows&&(n.rows=n.rows.map(t=>a[t-1])),n.grand&&(n.grand=a[n.grand-1])}(n),function(t){const n=t.data||(t.data={}),o=n[h(t)[0]]?.length||0;for(const e of t.ops||[])"add_col"===e.type&&e.column&&!(e.column in n)&&(n[e.column]=new Array(o).fill(e.value??""),t.columns&&!t.columns.includes(e.column)&&(t.columns=[...t.columns,e.column]))}(n);const f=n.data||{},{display:g,nRow:m}=$(n),{visible:w,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:S,rowSpans:M,styles:j,spanners:E,cellMap:L,sum:k,footnotes:A,notes:T,header:O}=function(t){const n=t.data||{},e=t.ops||[],s=h(t),l=e.find(t=>"summary"===t.type),c=(s.length?n[s[0]].length:0)-(l?.grand?1:0),a=(t,n)=>{for(const o of e)o.type===t&&n(o)};let u="string"==typeof t.row_group;const f=Array.isArray(t.row_group)?t.row_group:t.row_group?[t.row_group]:[];u||1!==f.length||!1===t.auto_sep||p(n[f[0]])||!n[f[0]]?.some(t=>(t+"").length>20)||(u=!0);const g=new Set;for(const t of f)g.add(t);a("merge",t=>{!1!==t.hide&&t.columns&&t.columns.slice(1).forEach(t=>g.add(t))}),a("hide",t=>(t.columns||[]).forEach(t=>g.add(t)));let m=s.filter(t=>!g.has(t));a("move",t=>{const n=(t.columns||[]).filter(t=>m.includes(t));if(!n.length)return;const o=m.filter(t=>!n.includes(t));if(null==t.after)m=[...n,...o];else{const e=o.indexOf(t.after);e>=0&&(m=[...o.slice(0,e+1),...n,...o.slice(e+1)])}});const w=(t,n,o)=>{const e=m.indexOf(n);e>=0&&(t[e]=o)},b=m.map(t=>p(n[t])?"right":"left");a("align",t=>{for(const n of t.columns||[])w(b,n,t.align)});const $=n=>!1===t.auto_label?n:n.replace(/[._]/g," "),y=m.map($);let _,x;a("label",t=>{for(const[n,o]of Object.entries(t.labels||{}))w(y,n,o)}),a("width",t=>{if(t.table&&(x=t.table),t.widths){_||(_=m.map(()=>""));for(const[n,o]of Object.entries(t.widths))w(_,n,o)}});const v=new Array(c).fill(0);a("indent",t=>{if(t.rows)for(const n of t.rows)v[n-1]=t.level??1});const S=t=>{const n=[];for(let o=0;o<c;){const e=i(t[o]),s=[o+1];for(;++o<c&&i(t[o])===e;)s.push(o+1);n.push({label:e,rows:s})}return n};let M=[];if(u&&f.length&&n[f[0]]){const o=r(t.html_cols,f[0]);M.push(...S(n[f[0]]).map(t=>({...t,raw:o})))}a("row_group",t=>M.push({label:t.label,rows:t.rows})),a("group_order",t=>{if(!M.length)return;const n=[],o=[];for(const o of t.order||[]){const t=M.find(t=>t.label===o);t&&n.push(t)}for(const t of M)n.includes(t)||o.push(t);M=[...n,...o]});const j=[];if(!u&&f.length)for(const t of f){const o=new Array(c).fill(0);for(const e of S(n[t]||[]))o[e.rows[0]-1]=e.rows.length;j.push({col:t,label:d(e,t),spans:o})}const E=e.filter(t=>"style"===t.type);let L=(t.spanners||[]).map(t=>{const n=t.columns.slice().sort((t,n)=>m.indexOf(t)-m.indexOf(n));return{...t,columns:n}});if(t.auto_span){const n="string"==typeof t.auto_span?new RegExp(t.auto_span):/[._]/;L=[...L];for(let t=0;t<m.length;){const o=m[t].match(n);if(!o){t++;continue}const e=m[t].slice(0,o.index);let s=t+1;for(;s<m.length;){const t=m[s].match(n);if(!t||m[s].slice(0,t.index)!==e)break;s++}if(s-t>=2){L.push({label:e,columns:m.slice(t,s)});for(let o=t;o<s;o++){const t=m[o].match(n);t&&(y[o]=$(m[o].slice(t.index+t[0].length)))}}t=s}}const k={};for(const t of e){const n=o[t.type];if(!n)continue;const e=n.resolve(t)||{};for(const t of Object.keys(e))k[t]={rnd:n,cfg:e[t]}}return{visible:m,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:M,rowSpans:j,styles:E,spanners:L,cellMap:k,sum:l&&{by:l.by,rows:l.rows||[],grand:l.grand},footnotes:t.footnotes||[],notes:t.notes||[],header:t.header||{},nRow:c}}(n),H=new Set(k?[...k.rows,k.grand]:[]),R=m-(k?.grand?1:0),N={esc:e,isNum:u,str:i},D=function(t){const n=[],o={};return t.forEach(t=>{null==o[t.text]&&(o[t.text]=n.length+1,n.push(t.text))}),{order:n,idx:o}}(A),q=((t,n)=>(o,e)=>{const s=new Set;for(const l of t){const t=l.location;t.type===o&&("title"===o?t.group===e:"column_labels"===o?t.columns.includes(e):"column_spanners"===o?t.spanners.includes(e):"row_groups"===o&&("all"===t.match||"exact"===t.match&&t.values.includes(e)||"starts_with"===t.match&&e.startsWith(t.value)))&&s.add(n[l.text])}return[...s].sort((t,n)=>t-n)})(A,D.idx),F=M.length,W=w.length+F,B=t=>r(n.html_cols,t),C=[`<table class="lt-table"${x?` style="width:${x}"`:""}>`],z=t.LT?.plugins?.interactive&&n.interactive?.pager,P=!n._viewRows&&Array.isArray(z)&&z[0]?z[0]:0,I=(t,n)=>{const o=q(t,n);return o.length?a(o):""},K=(t,n)=>g[t]?.[n-1]??"",G=(t,n)=>n?` ${t}="${n}"`:"",J=w.map((t,n)=>((0===n&&S.length?"lt-indent ":"")+({right:"al-r",center:"al-c"}[b[n]]||"")).trimEnd()),Q=(t,n,o)=>{for(let e=1;e<=m;e++)if(!t||t.includes(e))for(const t of n||w){const n=w.indexOf(t);n>=0&&o(`${e},${n}`,t,e)}},U={},V={},X={},Y=(t,n,o,e)=>{t[n]=t[n]?t[n]+e+o:o};for(const t of j){const n=t.test&&c(t.test),o=t.rows&&!t.columns&&!n;if(o&&t.css)for(const n of t.rows)Y(X,n,t.css,";");Q(t.rows,t.columns?[].concat(t.columns):null,(e,s,l)=>{n&&!n(f[s][l-1])||(t.css&&!o&&Y(U,e,t.css,";"),t.class&&Y(V,e,t.class," "))})}const Z=(t,n)=>parseInt(t.slice(n,n+2),16),tt=t=>(t/=255)<=.04045?t/12.92:((t+.055)/1.055)**2.4,nt=t=>.2126*tt(t[0])+.7152*tt(t[1])+.0722*tt(t[2]);for(const t of(n.ops||[]).filter(t=>"color"===t.type))for(const n of[].concat(t.columns)){const o=(f[n]||[]).filter((t,n)=>u(t)&&!H.has(n+1)),e=t.palette,[s,l]=t.domain||[o.reduce((t,n)=>Math.min(t,n),1/0),o.reduce((t,n)=>Math.max(t,n),-1/0)];Q(null,[n],(n,o,r)=>{const c=f[o][r-1];if(!u(c)||H.has(r))return;const a=(e.length-1)*(l>s?Math.min(1,Math.max(0,(c-s)/(l-s))):0),i=Math.min(Math.floor(a),e.length-2),p=a-i,h=[1,3,5].map(t=>Math.round(Z(e[i],t)*(1-p)+Z(e[i+1],t)*p)),d=!1===t.contrast?"":";color:"+(nt(h)<.179?"#fff":"#000");Y(U,n,`background:rgb(${h})${d}`,";")})}_&&_.some(t=>t)&&(C.push("<colgroup>"),F&&C.push("<col>".repeat(F)),_.forEach(t=>C.push(`<col${G("style",t?`width:${t}`:"")}>`)),C.push("</colgroup>"));const ot=[["title","lt-title"],["subtitle","lt-subtitle"]].filter(([t])=>null!=O[t]&&""!==O[t]).map(([t,n])=>`<div class="${n}">${s(O[t])}${I("title",t)}</div>`);if(ot.length&&C.push('<caption class="lt-caption">',...ot,"</caption>"),C.push("<thead>"),E.length){const t='<th class="lt-spanner-empty"></th>';C.push('<tr class="lt-spanner-row">'),C.push(t.repeat(F));for(let n=0;n<w.length;){const o=E.find(t=>t.columns[0]===w[n]);o?(C.push(`<th colspan="${o.columns.length}" scope="colgroup" class="lt-spanner">${s(o.label)}${I("column_spanners",o.label)}</th>`),n+=o.columns.length):(C.push(t),n++)}C.push("</tr>")}C.push("<tr>");for(const t of M)C.push(`<th scope="col" class="lt-row-group">${s(t.label)}</th>`);w.forEach((t,o)=>C.push(`<th scope="col"${G("class",J[o])}${y[o]!==t?` title="${e(t)}"`:""}>${s(y[o])}${I("column_labels",t)}${n.types?`<br><span class="lt-type">${e(n.types[t])}</span>`:""}</th>`)),C.push("</tr></thead>");const et={};for(const t of A){if("body"!==t.location.type)continue;const n=D.idx[t.text];Q(t.location.rows,t.location.columns||[],t=>{const o=et[t]||=[];o.includes(n)||o.push(n)})}const st=(t,n)=>{C.push(`<tr${G("class",H.has(t)&&"lt-summary")}${G("style",X[t])}>`);for(let o=0;o<M.length;o++){const e=M[o];let s=n?n[o]:null;if(!n){const n=e.spans[t-1],o=(e.spans[t-2]||0)-1;s=n>0?{label:!0,open:n>1}:o>0?{fill:o}:null}s&&(s.label?C.push(`<th scope="row" class="lt-row-group${s.open?" lt-row-open":""}">${l(B(e.col),K(e.col,t))}${I("row_groups",i(f[e.col][t-1]))}</th>`):C.push(`<th class="lt-row-group"${G("rowspan",s.fill>1?s.fill:0)}></th>`))}const o=v[t-1]||0;for(let n=0;n<w.length;n++){const s=`${t},${n}`,r=w[n],c=et[s],u=V[s],p=[J[n],u].filter(Boolean).join(" ");let h=U[s]||"";0===n&&o&&(h=(h?h+";":"")+`padding-left:${o+1}em`);const d=L[r];if(d){const n=[p,d.rnd.cellClass?.(d.cfg)||""].filter(Boolean).join(" ");C.push(`<td${G("class",n)}${G("style",h)}>${d.rnd.cell(d.cfg,f,t,N)}${c?a(c.sort((t,n)=>t-n)):""}</td>`);continue}const m=i(f[r][t-1]),b=g[r][t-1],$=m!==b?` title="${e(m)}"`:"";C.push(`<td${G("class",p)}${G("style",h)}${$}>${l(B(r),b)}${c?a(c.sort((t,n)=>t-n)):""}</td>`)}C.push("</tr>")},lt=(t,n)=>`<tr class="lt-row-group"><th colspan="${W}" scope="colgroup">${l(n,t)}${I("row_groups",t)}</th></tr>`;if(C.push("<tbody>"),n._viewRows){const t=M.length?(t=>{const n=t.map(()=>[]);for(let o=0;o<M.length;o++){const e=t=>M.slice(0,o+1).map(n=>i(f[n.col][t-1])).join("\0");for(let s=0;s<t.length;){let l=s+1;const r=e(t[s]);for(;l<t.length&&e(t[l])===r;)l++;const c=l-s;n[s][o]={label:!0,open:c>1},c>1&&(n[s+1][o]={fill:c-1}),s=l}}return n})(n._viewRows.filter(t=>"number"==typeof t)):null;let o=0;for(const e of n._viewRows)e&&"object"==typeof e?C.push(lt(e.label,e.raw)):st(e,t?t[o++]:null)}else if(S.length){const t={};let n=0;for(const o of S){if(P&&n>=P)break;C.push(lt(o.label,o.raw));for(const e of o.rows)if(t[e]=1,st(e),P&&++n>=P)break}for(let o=1;o<=R&&(!P||n<P);o++)t[o]||(st(o),n++)}else{const t=P?Math.min(R,P):R;for(let n=1;n<=t;n++)st(n)}C.push("</tbody>");const rt=w.map(t=>L[t]&&L[t].rnd.foot?.(L[t].cfg,N)||""),ct=rt.some(t=>t);if(D.order.length||T.length||ct||k?.grand){const t=(t,n)=>`<tr class="${t}"><td colspan="${W}">${n}</td></tr>`;C.push('<tfoot class="lt-footer">'),k?.grand&&st(k.grand,M.map(()=>({fill:1}))),ct&&(C.push('<tr class="lt-plot-foot">'),C.push("<td></td>".repeat(F)),w.forEach((t,n)=>{const o=L[t],e=rt[n]&&o&&o.rnd.cellClass?.(o.cfg)||"",s=[J[n],e].filter(Boolean).join(" ");C.push(`<td${G("class",s)}>${rt[n]}</td>`)}),C.push("</tr>")),D.order.forEach((n,o)=>C.push(t("lt-footnote",`${a(o+1)} ${s(n)}`)));for(const n of T)C.push(t("lt-source-note",s(n)));C.push("</tfoot>")}C.push("</table>"),n._cols=w,n._display=g,n._tbl={labels:y,align:b,spanners:E,header:O,notes:T},n._groups=S.length?S:null,n._sum=k||null,n._indent=v.some(t=>t)?v:null,n._rowspan=M.length?M.map(t=>t.col):null;const at=n.wrap||{},it=["lt-wrap"].concat(at.class||[]).join(" "),ut=Object.keys(at).filter(t=>"class"!==t).map(t=>G(t,e(at[t]))).join(""),ft=n.rules?`<style>@scope{:scope{${[].concat(n.rules).join("")}}}</style>`:"";return`<div${G("class",it)}${ut}>${C.join("")}${ft}</div>`}const _=t.LT?.plugins||{},x=t.LT?.onMount||[],v=(t,n)=>{t._ltSpec=n;const o=t.tHead&&[...t.tHead.rows].pop(),e=(n._rowspan||[]).length;if(o){const s=t._ltHead={};(n._cols||[]).forEach((t,n)=>s[t]=o.cells[e+n])}return(t=>{const n=(t,n)=>{t.altKey&&n.classList.toggle("lt-raw")};t.onclick=o=>{1===o.detail&&n(o,t)},t.ondblclick=o=>{n(o,t.ownerDocument.documentElement)}})(t),x.forEach(o=>o(t,n)),t},S=t.LT?.d||{},M=(t,o)=>{o.data_key&&(o.data={...S[o.data_key]}),t.insertAdjacentHTML("afterend",y(o)),v(n(t.nextElementSibling,"table"),o)},j={push:t=>M(t.s,t.d)};(t.LT?.q||[]).forEach(j.push),t.LT={build:t=>M(document.currentScript,t),render:(t,o)=>(t.innerHTML=y(o),v(n(t,"table"),o)),refresh:t=>{const o=t?._ltSpec,e=t?.closest(".lt-wrap");if(!o||!e)return;e.insertAdjacentHTML("afterend",y(o));const s=e.nextElementSibling;return e.remove(),v(n(s,"table"),o)},buildHtml:y,plugins:_,onMount:x,cells:o,q:j,d:S,$:n,$$:(t,n)=>t.querySelectorAll(n),on:(t,n,o,e)=>t.addEventListener(n,o,e),off:(t,n,o)=>t.removeEventListener(n,o),numCol:p,dateFmt:b,asFn:c}})(window);
```
