# Add differences between groups

Adds the difference between the two groups of a table created with
`tbl_summary(by =)`, with its confidence interval and a p-value when the
method provides one: the difference in means for continuous variables,
the difference in proportions for dichotomous variables, and the
standardized mean difference for categorical variables.

## Usage

``` r
add_difference(
  x,
  test = NULL,
  group = NULL,
  adj.vars = NULL,
  test.args = NULL,
  conf.level = 0.95,
  levels = NULL,
  include = everything(),
  pvalue_fun = label_style_pvalue(digits = 1),
  estimate_fun = list(c(all_continuous(), all_categorical(FALSE)) ~ label_style_sigfig(),
    all_dichotomous() ~ label_style_sigfig(scale = 100, suffix = "%"), all_tests("smd")
    ~ label_style_sigfig()),
  ...
)
```

## Arguments

- x:

  (`tbl_summary`)  
  A table created with
  [`tbl_summary()`](https://tgerke.github.io/ltsummary/reference/tbl_summary.md)
  with a `by` variable: two levels, or more when `levels` names the two
  compared.

- test:

  ([formula-list](https://tgerke.github.io/ltsummary/reference/syntax.md))  
  The method for each variable, e.g.
  `list(all_continuous() ~ "t.test", all_dichotomous() ~ "prop.test", all_categorical(FALSE) ~ "smd")`.
  See the section below for the defaults and
  [?tests](https://tgerke.github.io/ltsummary/reference/tests.md) for
  the available methods and how to write your own.

- group:

  ([selector](https://tgerke.github.io/ltsummary/reference/select_helpers.md))  
  Column identifying the pairs or groups of correlated observations,
  used by the paired tests. Default is `NULL`. See
  [tests](https://tgerke.github.io/ltsummary/reference/tests.md) for the
  methods that use it.

- adj.vars:

  ([selector](https://tgerke.github.io/ltsummary/reference/select_helpers.md))  
  Variables to adjust for in an ANCOVA. With `adj.vars`, the default
  method for continuous variables is `"ancova"` and the estimate is
  headed "Adjusted Difference". Default is `NULL`.

- test.args:

  ([formula-list](https://tgerke.github.io/ltsummary/reference/syntax.md))  
  Additional arguments passed to the tests, as a named list per
  variable. To assume equal variances in every t-test, use
  `test.args = all_tests("t.test") ~ list(var.equal = TRUE)`.

- conf.level:

  (`scalar numeric`)  
  Confidence level of the interval. Default is `0.95`.

- levels:

  (`vector`)  
  The two `by` levels to compare, the difference being `levels[1]` minus
  `levels[2]`. Required when `by` has more than two levels; with two
  levels it can flip the direction. Default is `NULL`, the two levels in
  their order.

- include:

  ([selector](https://tgerke.github.io/ltsummary/reference/select_helpers.md))  
  Variables to compute a difference for. Default is `everything()`.

- pvalue_fun:

  (`function`)  
  Function that rounds and formats the p-values. Default is
  [`label_style_pvalue()`](https://tgerke.github.io/ltsummary/reference/label_style.md).
  The function takes a numeric vector and returns a character vector,
  e.g. `pvalue_fun = label_style_pvalue(digits = 2)`.

- estimate_fun:

  ([formula-list](https://tgerke.github.io/ltsummary/reference/syntax.md))  
  Functions that format the difference and its confidence limits, per
  variable. The default formats differences in proportions as
  percentages and everything else with
  [`label_style_sigfig()`](https://tgerke.github.io/ltsummary/reference/label_style.md).
  A single function is not accepted; use a formula, e.g.
  `estimate_fun = everything() ~ label_style_number(digits = 2)`.

- ...:

  Not used.

## Value

A table of class `c("tbl_summary", "ltsummary")` with `estimate`,
`conf.low` and `p.value` columns; `conf.low` shows the merged interval.
The other statistics the method returns (`std.error`, `statistic`,
`parameter`, `conf.high`) are stored as hidden columns.

## Details

On a
[`tbl_hierarchical()`](https://tgerke.github.io/ltsummary/reference/tbl_hierarchical.md)
table, `add_difference()` adds the difference between the event rates of
two `by` levels instead; see
[add_difference_hierarchical](https://tgerke.github.io/ltsummary/reference/add_difference_hierarchical.md).

## test argument

The default method depends on the summary type of the variable:

- `"t.test"` for continuous variables, or `"ancova"` when `adj.vars` is
  given;

- `"prop.test"` for dichotomous variables;

- `"smd"` for categorical variables.

There is no default for paired data. When `group` is specified, name the
method for every variable, e.g. `test = everything() ~ "paired.t.test"`.
See [?tests](https://tgerke.github.io/ltsummary/reference/tests.md) for
the methods available in `add_difference()` and what each computes.

## See also

[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md) for
p-values alone,
[`add_ci()`](https://tgerke.github.io/ltsummary/reference/add_ci.md) for
an interval around each statistic,
[tests](https://tgerke.github.io/ltsummary/reference/tests.md) for the
methods.

Other add statistics:
[`add_ci()`](https://tgerke.github.io/ltsummary/reference/add_ci.md),
[`add_difference_row()`](https://tgerke.github.io/ltsummary/reference/add_difference_row.md),
[`add_n()`](https://tgerke.github.io/ltsummary/reference/add_n.md),
[`add_overall()`](https://tgerke.github.io/ltsummary/reference/add_overall.md),
[`add_p()`](https://tgerke.github.io/ltsummary/reference/add_p.md),
[`add_p_continuous`](https://tgerke.github.io/ltsummary/reference/add_p_continuous.md),
[`add_q()`](https://tgerke.github.io/ltsummary/reference/add_q.md),
[`add_stat()`](https://tgerke.github.io/ltsummary/reference/add_stat.md),
[`add_stat_label()`](https://tgerke.github.io/ltsummary/reference/add_stat_label.md),
[`tests`](https://tgerke.github.io/ltsummary/reference/tests.md)

## Examples

``` r
# Example 1 ----------------------------------
trial |>
  tbl_summary(
    by = trt,
    include = c(age, marker, response, death),
    statistic = list(
      all_continuous() ~ "{mean} ({sd})",
      all_dichotomous() ~ "{p}%"
    ),
    missing = "no"
  ) |>
  add_n() |>
  add_difference()


.lt-wrap{margin:1em auto;overflow-x:auto}.lt-table{--bg:4px solid transparent;--bd:1.5px solid #888;& th,& td{padding:5px}border-collapse:separate;caption-side:top;border-spacing:0;border-top:var(--bd);border-bottom:var(--bd);margin:auto;& caption{text-align:center;border-top:var(--bd);padding:.5em;& .lt-title{font-size:1.2em}& .lt-subtitle{font-size:.9em}}& th{font-weight:400}& tbody{& :not(:last-child) :is(td,th){border-bottom:1px solid #ddd}& .lt-row-group :is(td,th){border-bottom:1.5px solid #ddd}& .lt-row-group{text-align:left;&.lt-row-open{border-bottom-color:#0000}}& tr:not(:has(~tr th.lt-row-group)) th.lt-row-group{border-bottom:none}}& thead th{border-bottom:1px solid #888;&:not(:first-child){border-left:var(--bg)}&:not(:last-child){border-right:var(--bg)}}& thead{z-index:2;background:canvas;position:sticky;top:0}& .lt-type{opacity:.6;font-size:.8em}& .lt-indent{padding-left:1em}& .lt-spanner-row{& .lt-spanner{text-align:center;border-bottom:1px solid #bbb}& .lt-spanner-empty{border-bottom:none}}& .lt-summary{font-weight:700}& .lt-footer{& .lt-summary :is(td,th){border-top:1px solid #888}& .lt-footnote:not(.lt-footnote+*) td{border-top:1px solid #aaa}& .lt-source-note:first-child td{border-top:1px dashed #aaa}& .lt-source-note{font-style:italic}}& .lt-footnote,& .lt-source-note,& .lti-pager-row{font-size:.85em}& .al-r{text-align:right}& .al-c{text-align:center}& .lt-fnref{color:#06c;&:before{content:" ["}&:after{content:"]"}}}.lt-raw [title]:after{content:" (" attr(title) ")";background:#ffffe0;font-size:.85em}

((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
{
  "data": {
    "label": ["Age", "Marker Level (ng/mL)", "Tumor Response", "Patient Died"],
    "n": ["189", "190", "193", "200"],
    "stat_1": ["59 (11)", "1.06 (1.07)", "24%", "57%"],
    "stat_2": ["62 (12)", "0.96 (0.93)", "24%", "37%"],
    "estimate": ["-3.4", "0.10", "-0.34%", "20%"],
    "conf.low": ["-6.7, -0.14", "-0.19, 0.39", "-13%, 12%", "5.1%, 34%"],
    "p.value": ["0.041", "0.5", ">0.9", "0.008"]
  },
  "ops": [
    {
      "type": "label",
      "labels": {
        "label": ["<strong>Characteristic</strong>"],
        "n": ["<strong>N</strong>"],
        "stat_1": ["<strong>Drug A</strong><br>N = 95"],
        "stat_2": ["<strong>Drug B</strong><br>N = 105"],
        "estimate": ["<strong>Difference</strong>"],
        "conf.low": ["<strong>95% CI</strong>"],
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
      "columns": ["n", "stat_1", "stat_2", "estimate", "conf.low", "p.value"],
      "align": "center"
    }
  ],
  "auto_format": false,
  "auto_label": false,
  "footnotes": [
    {
      "text": ["Mean (SD); %"],
      "location": {
        "type": "column_labels",
        "columns": ["stat_1", "stat_2"]
      }
    },
    {
      "text": ["Welch Two Sample t-test; 2-sample test for equality of proportions with continuity correction"],
      "location": {
        "type": "column_labels",
        "columns": ["estimate", "conf.low", "p.value"]
      }
    }
  ],
  "notes": [
    ["Abbreviation: CI = Confidence Interval"]
  ]
}
})
(t=>{"use strict";if(t.LT?.buildHtml)return;const n=(t,n)=>t.querySelector(n),o=t.LT?.cells||{},e=t=>String(t).replace(/&/g,"&amp;").replace(/[<]/g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"),s=t=>Array.isArray(t)?String(t[0]??""):e(t),l=(t,n)=>t?String(n??""):e(n),r=(t,n)=>!0===t||Array.isArray(t)&&t.includes(n),c=t=>"string"==typeof t?new Function(`return (${t})`)():t,a=t=>`<sup class="lt-fnref">${[].concat(t)}</sup>`,i=t=>t===1/0?"∞":t===-1/0?"-∞":String(t??""),u=t=>"number"==typeof t&&isFinite(t),f=t=>u(t)||Math.abs(t)===1/0,p=t=>t?.length&&"number"==typeof t.find(t=>null!=t),h=t=>(t.columns||Object.keys(t.data||{})).filter(n=>n in(t.data||{})),d=(t,n)=>{let o=n;for(const e of t)"label"===e.type&&null!=e.labels?.[n]&&(o=e.labels[n]);return o};function g(t,n,o,e){if(t===1/0)return"∞";if(t===-1/0)return"−∞";if(!u(t))return null;let s=null!=e?function(t){if(!/e/i.test(t))return t;const[,n,o,e="",s]=t.match(/^(-?)(\d+)(?:\.(\d+))?e([+-]?\d+)$/i),l=+s,r=o+e,c=o.length+l;let a;return a=c<=0?`0.${"0".repeat(-c)}${r}`:c>=r.length?r+"0".repeat(c-r.length):`${r.slice(0,c)}.${r.slice(c)}`,n+a}(t.toPrecision(e)):null!=n?t.toFixed(n):String(t);if(/^-0(\.0+)?$/.test(s)&&(s=s.slice(1)),o){const t=s.split(".");t[0]=t[0].replace(/\B(?=(\d{3})+(?!\d))/g,o),s=t.join(".")}return"-"===s[0]&&(s=`−${s.slice(1)}`),null!=n||o||null!=e?s:null}function m(t,n){if(!n)return t.filter(t=>""!==t).join(" ");let o=n,e="";for(;o;){const n=o.match(/<<(.*?)>>/);if(!n){e+=w(o,t);break}n.index>0&&(e+=w(o.slice(0,n.index),t));const s=n[1],l=[...s.matchAll(/\{(\d+)\}/g)].map(t=>+t[1]);l.length&&!l.every(n=>""!==t[n-1])||(e+=w(s,t)),o=o.slice(n.index+n[0].length)}return e}function w(t,n){return n.forEach((n,o)=>t=t.split(`{${o+1}}`).join(n)),t}const b=t=>{const n=t?.filter(t=>null!=t&&!isNaN(t));return n?.length&&n.every(t=>t instanceof Date)?t=>isNaN(t)?"":t.toLocaleString("sv"):null};function $(t){const n=t.data||{},o=t.ops||[],e=h(t),s=e.length?n[e[0]].length:0,l={};for(const t of e)l[t]=n[t].map(i);!function(t,n,o){if(!1===t.auto_format)return;const e=t.data||{},s=t.ops||[],l=h(t);for(const t of l){const o=b(e[t]);o&&e[t].forEach((e,s)=>{null!=e&&(n[t][s]=o(e))})}const r=new Set;for(const t of s)if("fmt_number"===t.type)for(const n of t.columns||l)r.add(n);for(const t of l){if(r.has(t))continue;const l=e[t];if(!p(l))continue;const c=d(s,t),a=/%|[ _](pct|percent)$/i.test(c);if(/year/i.test(c)&&l.every(t=>null==t||/^\d{4}$/.test(String(t))))continue;let i=0,h=0;for(const t of l){if(!u(t))continue;const n=Math.abs(a?100*t:t),o=n<1?0:Math.floor(Math.log10(n))+1;o>i&&(i=o);const e=String(t).match(/\.(\d+)/);if(!e)continue;const s=e[1].replace(/0+$/,"").length-(a?2:0);s>h&&(h=s)}h=Math.min(h,Math.max(4-i,0));for(let e=0;e<o;e++){const o=l[e];if(!f(o))continue;const s=g(a?100*o:o,h," ");null!=s&&(n[t][e]=s+(a?"%":""))}}}(t,l,s);const r=(t,o)=>{for(const e of t)if(n[e])for(let t=0;t<s;t++)o(e,t,n[e][t])};for(const t of o){const n=t.columns||e;switch(t.type){case"fmt_number":{const o=t.transform&&c(t.transform);r(n,(n,e,s)=>{if(!f(s))return;const r=!0===t.percent?+(100*s).toPrecision(15):s,c=t.percent?"%":"",a=g(r,t.decimals,t.big_mark??"",t.sig_digits),i=t.prefix||"",u=(t.suffix||"")+c,p=null!=a?i+a+u:i||u?i+String(r)+u:null;if(null!=p){const t=o?o(s,p):p;null!=t&&(l[n][e]=String(t))}});break}case"fmt_date":r(n,(n,o,e)=>{if(null==e)return;const s=e instanceof Date?e:new Date(/^\d{4}-\d\d-\d\d$/.test(e)?e+"T00:00":e);isNaN(s)||(l[n][o]=t.method?s[t.method]():t.options?s.toLocaleDateString(t.locale,t.options):s.toLocaleDateString(t.locale))});break;case"sub":r(n,(n,o,e)=>{null!=t.small&&u(e)&&0!==e&&Math.abs(e)<t.small?l[n][o]=t.small_text??`<${t.small}`:null!=t.zero&&0===e?l[n][o]=t.zero:null!=t.missing&&null==e&&(l[n][o]=t.missing)});break;case"merge":{const n=t.columns;if(!n||n.length<2)break;const o=n[0];for(let e=0;e<s;e++){const s=n.map(t=>l[t]?.[e]??"");l[o][e]=m(s,t.pattern)}break}}}const a=void 0===t.missing?"—":t.missing;if(a)for(const t of e)for(let o=0;o<s;o++)null==n[t][o]&&""===l[t][o]&&(l[t][o]=a);return{display:l,nRow:s}}function y(n){!function(t){if(!1===t.sort||!t.row_group)return;const n=t.data||{},o=[].concat(t.row_group),e=h(t),s=e.length?n[e[0]].length:0;if(!s)return;const l=Array.from({length:s},(t,n)=>n),r=(t.ops||[]).find(t=>"summary"===t.type),c=new Array(s).fill(0);for(const t of r?.rows||[])c[t-1]=1;r?.grand&&(c[r.grand-1]=2),l.sort((t,e)=>{for(const s of o){const o=n[s]?.[t],l=n[s]?.[e];if(o!=l){if(null==o)return 1;if(null==l)return-1;if(o<l)return-1;if(o>l)return 1}}return c[t]-c[e]});for(const t of e)n[t]=l.map(o=>n[t][o]);const a=new Array(s);for(let t=0;t<s;t++)a[l[t]]=t+1;for(const n of t.ops||[])n.rows&&(n.rows=n.rows.map(t=>a[t-1])),n.grand&&(n.grand=a[n.grand-1])}(n),function(t){const n=t.data||(t.data={}),o=n[h(t)[0]]?.length||0;for(const e of t.ops||[])"add_col"===e.type&&e.column&&!(e.column in n)&&(n[e.column]=new Array(o).fill(e.value??""),t.columns&&!t.columns.includes(e.column)&&(t.columns=[...t.columns,e.column]))}(n);const f=n.data||{},{display:g,nRow:m}=$(n),{visible:w,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:S,rowSpans:M,styles:j,spanners:E,cellMap:L,sum:k,footnotes:A,notes:T,header:O}=function(t){const n=t.data||{},e=t.ops||[],s=h(t),l=e.find(t=>"summary"===t.type),c=(s.length?n[s[0]].length:0)-(l?.grand?1:0),a=(t,n)=>{for(const o of e)o.type===t&&n(o)};let u="string"==typeof t.row_group;const f=Array.isArray(t.row_group)?t.row_group:t.row_group?[t.row_group]:[];u||1!==f.length||!1===t.auto_sep||p(n[f[0]])||!n[f[0]]?.some(t=>(t+"").length>20)||(u=!0);const g=new Set;for(const t of f)g.add(t);a("merge",t=>{!1!==t.hide&&t.columns&&t.columns.slice(1).forEach(t=>g.add(t))}),a("hide",t=>(t.columns||[]).forEach(t=>g.add(t)));let m=s.filter(t=>!g.has(t));a("move",t=>{const n=(t.columns||[]).filter(t=>m.includes(t));if(!n.length)return;const o=m.filter(t=>!n.includes(t));if(null==t.after)m=[...n,...o];else{const e=o.indexOf(t.after);e>=0&&(m=[...o.slice(0,e+1),...n,...o.slice(e+1)])}});const w=(t,n,o)=>{const e=m.indexOf(n);e>=0&&(t[e]=o)},b=m.map(t=>p(n[t])?"right":"left");a("align",t=>{for(const n of t.columns||[])w(b,n,t.align)});const $=n=>!1===t.auto_label?n:n.replace(/[._]/g," "),y=m.map($);let _,x;a("label",t=>{for(const[n,o]of Object.entries(t.labels||{}))w(y,n,o)}),a("width",t=>{if(t.table&&(x=t.table),t.widths){_||(_=m.map(()=>""));for(const[n,o]of Object.entries(t.widths))w(_,n,o)}});const v=new Array(c).fill(0);a("indent",t=>{if(t.rows)for(const n of t.rows)v[n-1]=t.level??1});const S=t=>{const n=[];for(let o=0;o<c;){const e=i(t[o]),s=[o+1];for(;++o<c&&i(t[o])===e;)s.push(o+1);n.push({label:e,rows:s})}return n};let M=[];if(u&&f.length&&n[f[0]]){const o=r(t.html_cols,f[0]);M.push(...S(n[f[0]]).map(t=>({...t,raw:o})))}a("row_group",t=>M.push({label:t.label,rows:t.rows})),a("group_order",t=>{if(!M.length)return;const n=[],o=[];for(const o of t.order||[]){const t=M.find(t=>t.label===o);t&&n.push(t)}for(const t of M)n.includes(t)||o.push(t);M=[...n,...o]});const j=[];if(!u&&f.length)for(const t of f){const o=new Array(c).fill(0);for(const e of S(n[t]||[]))o[e.rows[0]-1]=e.rows.length;j.push({col:t,label:d(e,t),spans:o})}const E=e.filter(t=>"style"===t.type);let L=(t.spanners||[]).map(t=>{const n=t.columns.slice().sort((t,n)=>m.indexOf(t)-m.indexOf(n));return{...t,columns:n}});if(t.auto_span){const n="string"==typeof t.auto_span?new RegExp(t.auto_span):/[._]/;L=[...L];for(let t=0;t<m.length;){const o=m[t].match(n);if(!o){t++;continue}const e=m[t].slice(0,o.index);let s=t+1;for(;s<m.length;){const t=m[s].match(n);if(!t||m[s].slice(0,t.index)!==e)break;s++}if(s-t>=2){L.push({label:e,columns:m.slice(t,s)});for(let o=t;o<s;o++){const t=m[o].match(n);t&&(y[o]=$(m[o].slice(t.index+t[0].length)))}}t=s}}const k={};for(const t of e){const n=o[t.type];if(!n)continue;const e=n.resolve(t)||{};for(const t of Object.keys(e))k[t]={rnd:n,cfg:e[t]}}return{visible:m,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:M,rowSpans:j,styles:E,spanners:L,cellMap:k,sum:l&&{by:l.by,rows:l.rows||[],grand:l.grand},footnotes:t.footnotes||[],notes:t.notes||[],header:t.header||{},nRow:c}}(n),H=new Set(k?[...k.rows,k.grand]:[]),R=m-(k?.grand?1:0),N={esc:e,isNum:u,str:i},D=function(t){const n=[],o={};return t.forEach(t=>{null==o[t.text]&&(o[t.text]=n.length+1,n.push(t.text))}),{order:n,idx:o}}(A),q=((t,n)=>(o,e)=>{const s=new Set;for(const l of t){const t=l.location;t.type===o&&("title"===o?t.group===e:"column_labels"===o?t.columns.includes(e):"column_spanners"===o?t.spanners.includes(e):"row_groups"===o&&("all"===t.match||"exact"===t.match&&t.values.includes(e)||"starts_with"===t.match&&e.startsWith(t.value)))&&s.add(n[l.text])}return[...s].sort((t,n)=>t-n)})(A,D.idx),F=M.length,W=w.length+F,B=t=>r(n.html_cols,t),C=[`<table class="lt-table"${x?` style="width:${x}"`:""}>`],z=t.LT?.plugins?.interactive&&n.interactive?.pager,P=!n._viewRows&&Array.isArray(z)&&z[0]?z[0]:0,I=(t,n)=>{const o=q(t,n);return o.length?a(o):""},K=(t,n)=>g[t]?.[n-1]??"",G=(t,n)=>n?` ${t}="${n}"`:"",J=w.map((t,n)=>((0===n&&S.length?"lt-indent ":"")+({right:"al-r",center:"al-c"}[b[n]]||"")).trimEnd()),Q=(t,n,o)=>{for(let e=1;e<=m;e++)if(!t||t.includes(e))for(const t of n||w){const n=w.indexOf(t);n>=0&&o(`${e},${n}`,t,e)}},U={},V={},X={},Y=(t,n,o,e)=>{t[n]=t[n]?t[n]+e+o:o};for(const t of j){const n=t.test&&c(t.test),o=t.rows&&!t.columns&&!n;if(o&&t.css)for(const n of t.rows)Y(X,n,t.css,";");Q(t.rows,t.columns?[].concat(t.columns):null,(e,s,l)=>{n&&!n(f[s][l-1])||(t.css&&!o&&Y(U,e,t.css,";"),t.class&&Y(V,e,t.class," "))})}const Z=(t,n)=>parseInt(t.slice(n,n+2),16),tt=t=>(t/=255)<=.04045?t/12.92:((t+.055)/1.055)**2.4,nt=t=>.2126*tt(t[0])+.7152*tt(t[1])+.0722*tt(t[2]);for(const t of(n.ops||[]).filter(t=>"color"===t.type))for(const n of[].concat(t.columns)){const o=(f[n]||[]).filter((t,n)=>u(t)&&!H.has(n+1)),e=t.palette,[s,l]=t.domain||[o.reduce((t,n)=>Math.min(t,n),1/0),o.reduce((t,n)=>Math.max(t,n),-1/0)];Q(null,[n],(n,o,r)=>{const c=f[o][r-1];if(!u(c)||H.has(r))return;const a=(e.length-1)*(l>s?Math.min(1,Math.max(0,(c-s)/(l-s))):0),i=Math.min(Math.floor(a),e.length-2),p=a-i,h=[1,3,5].map(t=>Math.round(Z(e[i],t)*(1-p)+Z(e[i+1],t)*p)),d=!1===t.contrast?"":";color:"+(nt(h)<.179?"#fff":"#000");Y(U,n,`background:rgb(${h})${d}`,";")})}_&&_.some(t=>t)&&(C.push("<colgroup>"),F&&C.push("<col>".repeat(F)),_.forEach(t=>C.push(`<col${G("style",t?`width:${t}`:"")}>`)),C.push("</colgroup>"));const ot=[["title","lt-title"],["subtitle","lt-subtitle"]].filter(([t])=>null!=O[t]&&""!==O[t]).map(([t,n])=>`<div class="${n}">${s(O[t])}${I("title",t)}</div>`);if(ot.length&&C.push('<caption class="lt-caption">',...ot,"</caption>"),C.push("<thead>"),E.length){const t='<th class="lt-spanner-empty"></th>';C.push('<tr class="lt-spanner-row">'),C.push(t.repeat(F));for(let n=0;n<w.length;){const o=E.find(t=>t.columns[0]===w[n]);o?(C.push(`<th colspan="${o.columns.length}" scope="colgroup" class="lt-spanner">${s(o.label)}${I("column_spanners",o.label)}</th>`),n+=o.columns.length):(C.push(t),n++)}C.push("</tr>")}C.push("<tr>");for(const t of M)C.push(`<th scope="col" class="lt-row-group">${s(t.label)}</th>`);w.forEach((t,o)=>C.push(`<th scope="col"${G("class",J[o])}${y[o]!==t?` title="${e(t)}"`:""}>${s(y[o])}${I("column_labels",t)}${n.types?`<br><span class="lt-type">${e(n.types[t])}</span>`:""}</th>`)),C.push("</tr></thead>");const et={};for(const t of A){if("body"!==t.location.type)continue;const n=D.idx[t.text];Q(t.location.rows,t.location.columns||[],t=>{const o=et[t]||=[];o.includes(n)||o.push(n)})}const st=(t,n)=>{C.push(`<tr${G("class",H.has(t)&&"lt-summary")}${G("style",X[t])}>`);for(let o=0;o<M.length;o++){const e=M[o];let s=n?n[o]:null;if(!n){const n=e.spans[t-1],o=(e.spans[t-2]||0)-1;s=n>0?{label:!0,open:n>1}:o>0?{fill:o}:null}s&&(s.label?C.push(`<th scope="row" class="lt-row-group${s.open?" lt-row-open":""}">${l(B(e.col),K(e.col,t))}${I("row_groups",i(f[e.col][t-1]))}</th>`):C.push(`<th class="lt-row-group"${G("rowspan",s.fill>1?s.fill:0)}></th>`))}const o=v[t-1]||0;for(let n=0;n<w.length;n++){const s=`${t},${n}`,r=w[n],c=et[s],u=V[s],p=[J[n],u].filter(Boolean).join(" ");let h=U[s]||"";0===n&&o&&(h=(h?h+";":"")+`padding-left:${o+1}em`);const d=L[r];if(d){const n=[p,d.rnd.cellClass?.(d.cfg)||""].filter(Boolean).join(" ");C.push(`<td${G("class",n)}${G("style",h)}>${d.rnd.cell(d.cfg,f,t,N)}${c?a(c.sort((t,n)=>t-n)):""}</td>`);continue}const m=i(f[r][t-1]),b=g[r][t-1],$=m!==b?` title="${e(m)}"`:"";C.push(`<td${G("class",p)}${G("style",h)}${$}>${l(B(r),b)}${c?a(c.sort((t,n)=>t-n)):""}</td>`)}C.push("</tr>")},lt=(t,n)=>`<tr class="lt-row-group"><th colspan="${W}" scope="colgroup">${l(n,t)}${I("row_groups",t)}</th></tr>`;if(C.push("<tbody>"),n._viewRows){const t=M.length?(t=>{const n=t.map(()=>[]);for(let o=0;o<M.length;o++){const e=t=>M.slice(0,o+1).map(n=>i(f[n.col][t-1])).join("\0");for(let s=0;s<t.length;){let l=s+1;const r=e(t[s]);for(;l<t.length&&e(t[l])===r;)l++;const c=l-s;n[s][o]={label:!0,open:c>1},c>1&&(n[s+1][o]={fill:c-1}),s=l}}return n})(n._viewRows.filter(t=>"number"==typeof t)):null;let o=0;for(const e of n._viewRows)e&&"object"==typeof e?C.push(lt(e.label,e.raw)):st(e,t?t[o++]:null)}else if(S.length){const t={};let n=0;for(const o of S){if(P&&n>=P)break;C.push(lt(o.label,o.raw));for(const e of o.rows)if(t[e]=1,st(e),P&&++n>=P)break}for(let o=1;o<=R&&(!P||n<P);o++)t[o]||(st(o),n++)}else{const t=P?Math.min(R,P):R;for(let n=1;n<=t;n++)st(n)}C.push("</tbody>");const rt=w.map(t=>L[t]&&L[t].rnd.foot?.(L[t].cfg,N)||""),ct=rt.some(t=>t);if(D.order.length||T.length||ct||k?.grand){const t=(t,n)=>`<tr class="${t}"><td colspan="${W}">${n}</td></tr>`;C.push('<tfoot class="lt-footer">'),k?.grand&&st(k.grand,M.map(()=>({fill:1}))),ct&&(C.push('<tr class="lt-plot-foot">'),C.push("<td></td>".repeat(F)),w.forEach((t,n)=>{const o=L[t],e=rt[n]&&o&&o.rnd.cellClass?.(o.cfg)||"",s=[J[n],e].filter(Boolean).join(" ");C.push(`<td${G("class",s)}>${rt[n]}</td>`)}),C.push("</tr>")),D.order.forEach((n,o)=>C.push(t("lt-footnote",`${a(o+1)} ${s(n)}`)));for(const n of T)C.push(t("lt-source-note",s(n)));C.push("</tfoot>")}C.push("</table>"),n._cols=w,n._display=g,n._tbl={labels:y,align:b,spanners:E,header:O,notes:T},n._groups=S.length?S:null,n._sum=k||null,n._indent=v.some(t=>t)?v:null,n._rowspan=M.length?M.map(t=>t.col):null;const at=n.wrap||{},it=["lt-wrap"].concat(at.class||[]).join(" "),ut=Object.keys(at).filter(t=>"class"!==t).map(t=>G(t,e(at[t]))).join(""),ft=n.rules?`<style>@scope{:scope{${[].concat(n.rules).join("")}}}</style>`:"";return`<div${G("class",it)}${ut}>${C.join("")}${ft}</div>`}const _=t.LT?.plugins||{},x=t.LT?.onMount||[],v=(t,n)=>{t._ltSpec=n;const o=t.tHead&&[...t.tHead.rows].pop(),e=(n._rowspan||[]).length;if(o){const s=t._ltHead={};(n._cols||[]).forEach((t,n)=>s[t]=o.cells[e+n])}return(t=>{const n=(t,n)=>{t.altKey&&n.classList.toggle("lt-raw")};t.onclick=o=>{1===o.detail&&n(o,t)},t.ondblclick=o=>{n(o,t.ownerDocument.documentElement)}})(t),x.forEach(o=>o(t,n)),t},S=t.LT?.d||{},M=(t,o)=>{o.data_key&&(o.data={...S[o.data_key]}),t.insertAdjacentHTML("afterend",y(o)),v(n(t.nextElementSibling,"table"),o)},j={push:t=>M(t.s,t.d)};(t.LT?.q||[]).forEach(j.push),t.LT={build:t=>M(document.currentScript,t),render:(t,o)=>(t.innerHTML=y(o),v(n(t,"table"),o)),refresh:t=>{const o=t?._ltSpec,e=t?.closest(".lt-wrap");if(!o||!e)return;e.insertAdjacentHTML("afterend",y(o));const s=e.nextElementSibling;return e.remove(),v(n(s,"table"),o)},buildHtml:y,plugins:_,onMount:x,cells:o,q:j,d:S,$:n,$$:(t,n)=>t.querySelectorAll(n),on:(t,n,o,e)=>t.addEventListener(n,o,e),off:(t,n,o)=>t.removeEventListener(n,o),numCol:p,dateFmt:b,asFn:c}})(window);



# Example 2 ----------------------------------
# ANCOVA adjusted for grade and stage
trial |>
  tbl_summary(
    by = trt,
    include = c(age, marker),
    statistic = list(all_continuous() ~ "{mean} ({sd})"),
    missing = "no"
  ) |>
  add_n() |>
  add_difference(adj.vars = c(grade, stage))


.lt-wrap{margin:1em auto;overflow-x:auto}.lt-table{--bg:4px solid transparent;--bd:1.5px solid #888;& th,& td{padding:5px}border-collapse:separate;caption-side:top;border-spacing:0;border-top:var(--bd);border-bottom:var(--bd);margin:auto;& caption{text-align:center;border-top:var(--bd);padding:.5em;& .lt-title{font-size:1.2em}& .lt-subtitle{font-size:.9em}}& th{font-weight:400}& tbody{& :not(:last-child) :is(td,th){border-bottom:1px solid #ddd}& .lt-row-group :is(td,th){border-bottom:1.5px solid #ddd}& .lt-row-group{text-align:left;&.lt-row-open{border-bottom-color:#0000}}& tr:not(:has(~tr th.lt-row-group)) th.lt-row-group{border-bottom:none}}& thead th{border-bottom:1px solid #888;&:not(:first-child){border-left:var(--bg)}&:not(:last-child){border-right:var(--bg)}}& thead{z-index:2;background:canvas;position:sticky;top:0}& .lt-type{opacity:.6;font-size:.8em}& .lt-indent{padding-left:1em}& .lt-spanner-row{& .lt-spanner{text-align:center;border-bottom:1px solid #bbb}& .lt-spanner-empty{border-bottom:none}}& .lt-summary{font-weight:700}& .lt-footer{& .lt-summary :is(td,th){border-top:1px solid #888}& .lt-footnote:not(.lt-footnote+*) td{border-top:1px solid #aaa}& .lt-source-note:first-child td{border-top:1px dashed #aaa}& .lt-source-note{font-style:italic}}& .lt-footnote,& .lt-source-note,& .lti-pager-row{font-size:.85em}& .al-r{text-align:right}& .al-c{text-align:center}& .lt-fnref{color:#06c;&:before{content:" ["}&:after{content:"]"}}}.lt-raw [title]:after{content:" (" attr(title) ")";background:#ffffe0;font-size:.85em}

((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
{
  "data": {
    "label": ["Age", "Marker Level (ng/mL)"],
    "n": ["189", "190"],
    "stat_1": ["59 (11)", "1.06 (1.07)"],
    "stat_2": ["62 (12)", "0.96 (0.93)"],
    "estimate": ["-3.5", "0.06"],
    "conf.low": ["-6.9, -0.09", "-0.23, 0.35"],
    "p.value": ["0.044", "0.7"]
  },
  "ops": [
    {
      "type": "label",
      "labels": {
        "label": ["<strong>Characteristic</strong>"],
        "n": ["<strong>N</strong>"],
        "stat_1": ["<strong>Drug A</strong><br>N = 95"],
        "stat_2": ["<strong>Drug B</strong><br>N = 105"],
        "estimate": ["<strong>Adjusted Difference</strong>"],
        "conf.low": ["<strong>95% CI</strong>"],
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
      "columns": ["n", "stat_1", "stat_2", "estimate", "conf.low", "p.value"],
      "align": "center"
    }
  ],
  "auto_format": false,
  "auto_label": false,
  "footnotes": [
    {
      "text": ["Mean (SD)"],
      "location": {
        "type": "column_labels",
        "columns": ["stat_1", "stat_2"]
      }
    },
    {
      "text": ["ANCOVA"],
      "location": {
        "type": "column_labels",
        "columns": ["estimate", "conf.low", "p.value"]
      }
    }
  ],
  "notes": [
    ["Abbreviation: CI = Confidence Interval"]
  ]
}
})
(t=>{"use strict";if(t.LT?.buildHtml)return;const n=(t,n)=>t.querySelector(n),o=t.LT?.cells||{},e=t=>String(t).replace(/&/g,"&amp;").replace(/[<]/g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"),s=t=>Array.isArray(t)?String(t[0]??""):e(t),l=(t,n)=>t?String(n??""):e(n),r=(t,n)=>!0===t||Array.isArray(t)&&t.includes(n),c=t=>"string"==typeof t?new Function(`return (${t})`)():t,a=t=>`<sup class="lt-fnref">${[].concat(t)}</sup>`,i=t=>t===1/0?"∞":t===-1/0?"-∞":String(t??""),u=t=>"number"==typeof t&&isFinite(t),f=t=>u(t)||Math.abs(t)===1/0,p=t=>t?.length&&"number"==typeof t.find(t=>null!=t),h=t=>(t.columns||Object.keys(t.data||{})).filter(n=>n in(t.data||{})),d=(t,n)=>{let o=n;for(const e of t)"label"===e.type&&null!=e.labels?.[n]&&(o=e.labels[n]);return o};function g(t,n,o,e){if(t===1/0)return"∞";if(t===-1/0)return"−∞";if(!u(t))return null;let s=null!=e?function(t){if(!/e/i.test(t))return t;const[,n,o,e="",s]=t.match(/^(-?)(\d+)(?:\.(\d+))?e([+-]?\d+)$/i),l=+s,r=o+e,c=o.length+l;let a;return a=c<=0?`0.${"0".repeat(-c)}${r}`:c>=r.length?r+"0".repeat(c-r.length):`${r.slice(0,c)}.${r.slice(c)}`,n+a}(t.toPrecision(e)):null!=n?t.toFixed(n):String(t);if(/^-0(\.0+)?$/.test(s)&&(s=s.slice(1)),o){const t=s.split(".");t[0]=t[0].replace(/\B(?=(\d{3})+(?!\d))/g,o),s=t.join(".")}return"-"===s[0]&&(s=`−${s.slice(1)}`),null!=n||o||null!=e?s:null}function m(t,n){if(!n)return t.filter(t=>""!==t).join(" ");let o=n,e="";for(;o;){const n=o.match(/<<(.*?)>>/);if(!n){e+=w(o,t);break}n.index>0&&(e+=w(o.slice(0,n.index),t));const s=n[1],l=[...s.matchAll(/\{(\d+)\}/g)].map(t=>+t[1]);l.length&&!l.every(n=>""!==t[n-1])||(e+=w(s,t)),o=o.slice(n.index+n[0].length)}return e}function w(t,n){return n.forEach((n,o)=>t=t.split(`{${o+1}}`).join(n)),t}const b=t=>{const n=t?.filter(t=>null!=t&&!isNaN(t));return n?.length&&n.every(t=>t instanceof Date)?t=>isNaN(t)?"":t.toLocaleString("sv"):null};function $(t){const n=t.data||{},o=t.ops||[],e=h(t),s=e.length?n[e[0]].length:0,l={};for(const t of e)l[t]=n[t].map(i);!function(t,n,o){if(!1===t.auto_format)return;const e=t.data||{},s=t.ops||[],l=h(t);for(const t of l){const o=b(e[t]);o&&e[t].forEach((e,s)=>{null!=e&&(n[t][s]=o(e))})}const r=new Set;for(const t of s)if("fmt_number"===t.type)for(const n of t.columns||l)r.add(n);for(const t of l){if(r.has(t))continue;const l=e[t];if(!p(l))continue;const c=d(s,t),a=/%|[ _](pct|percent)$/i.test(c);if(/year/i.test(c)&&l.every(t=>null==t||/^\d{4}$/.test(String(t))))continue;let i=0,h=0;for(const t of l){if(!u(t))continue;const n=Math.abs(a?100*t:t),o=n<1?0:Math.floor(Math.log10(n))+1;o>i&&(i=o);const e=String(t).match(/\.(\d+)/);if(!e)continue;const s=e[1].replace(/0+$/,"").length-(a?2:0);s>h&&(h=s)}h=Math.min(h,Math.max(4-i,0));for(let e=0;e<o;e++){const o=l[e];if(!f(o))continue;const s=g(a?100*o:o,h," ");null!=s&&(n[t][e]=s+(a?"%":""))}}}(t,l,s);const r=(t,o)=>{for(const e of t)if(n[e])for(let t=0;t<s;t++)o(e,t,n[e][t])};for(const t of o){const n=t.columns||e;switch(t.type){case"fmt_number":{const o=t.transform&&c(t.transform);r(n,(n,e,s)=>{if(!f(s))return;const r=!0===t.percent?+(100*s).toPrecision(15):s,c=t.percent?"%":"",a=g(r,t.decimals,t.big_mark??"",t.sig_digits),i=t.prefix||"",u=(t.suffix||"")+c,p=null!=a?i+a+u:i||u?i+String(r)+u:null;if(null!=p){const t=o?o(s,p):p;null!=t&&(l[n][e]=String(t))}});break}case"fmt_date":r(n,(n,o,e)=>{if(null==e)return;const s=e instanceof Date?e:new Date(/^\d{4}-\d\d-\d\d$/.test(e)?e+"T00:00":e);isNaN(s)||(l[n][o]=t.method?s[t.method]():t.options?s.toLocaleDateString(t.locale,t.options):s.toLocaleDateString(t.locale))});break;case"sub":r(n,(n,o,e)=>{null!=t.small&&u(e)&&0!==e&&Math.abs(e)<t.small?l[n][o]=t.small_text??`<${t.small}`:null!=t.zero&&0===e?l[n][o]=t.zero:null!=t.missing&&null==e&&(l[n][o]=t.missing)});break;case"merge":{const n=t.columns;if(!n||n.length<2)break;const o=n[0];for(let e=0;e<s;e++){const s=n.map(t=>l[t]?.[e]??"");l[o][e]=m(s,t.pattern)}break}}}const a=void 0===t.missing?"—":t.missing;if(a)for(const t of e)for(let o=0;o<s;o++)null==n[t][o]&&""===l[t][o]&&(l[t][o]=a);return{display:l,nRow:s}}function y(n){!function(t){if(!1===t.sort||!t.row_group)return;const n=t.data||{},o=[].concat(t.row_group),e=h(t),s=e.length?n[e[0]].length:0;if(!s)return;const l=Array.from({length:s},(t,n)=>n),r=(t.ops||[]).find(t=>"summary"===t.type),c=new Array(s).fill(0);for(const t of r?.rows||[])c[t-1]=1;r?.grand&&(c[r.grand-1]=2),l.sort((t,e)=>{for(const s of o){const o=n[s]?.[t],l=n[s]?.[e];if(o!=l){if(null==o)return 1;if(null==l)return-1;if(o<l)return-1;if(o>l)return 1}}return c[t]-c[e]});for(const t of e)n[t]=l.map(o=>n[t][o]);const a=new Array(s);for(let t=0;t<s;t++)a[l[t]]=t+1;for(const n of t.ops||[])n.rows&&(n.rows=n.rows.map(t=>a[t-1])),n.grand&&(n.grand=a[n.grand-1])}(n),function(t){const n=t.data||(t.data={}),o=n[h(t)[0]]?.length||0;for(const e of t.ops||[])"add_col"===e.type&&e.column&&!(e.column in n)&&(n[e.column]=new Array(o).fill(e.value??""),t.columns&&!t.columns.includes(e.column)&&(t.columns=[...t.columns,e.column]))}(n);const f=n.data||{},{display:g,nRow:m}=$(n),{visible:w,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:S,rowSpans:M,styles:j,spanners:E,cellMap:L,sum:k,footnotes:A,notes:T,header:O}=function(t){const n=t.data||{},e=t.ops||[],s=h(t),l=e.find(t=>"summary"===t.type),c=(s.length?n[s[0]].length:0)-(l?.grand?1:0),a=(t,n)=>{for(const o of e)o.type===t&&n(o)};let u="string"==typeof t.row_group;const f=Array.isArray(t.row_group)?t.row_group:t.row_group?[t.row_group]:[];u||1!==f.length||!1===t.auto_sep||p(n[f[0]])||!n[f[0]]?.some(t=>(t+"").length>20)||(u=!0);const g=new Set;for(const t of f)g.add(t);a("merge",t=>{!1!==t.hide&&t.columns&&t.columns.slice(1).forEach(t=>g.add(t))}),a("hide",t=>(t.columns||[]).forEach(t=>g.add(t)));let m=s.filter(t=>!g.has(t));a("move",t=>{const n=(t.columns||[]).filter(t=>m.includes(t));if(!n.length)return;const o=m.filter(t=>!n.includes(t));if(null==t.after)m=[...n,...o];else{const e=o.indexOf(t.after);e>=0&&(m=[...o.slice(0,e+1),...n,...o.slice(e+1)])}});const w=(t,n,o)=>{const e=m.indexOf(n);e>=0&&(t[e]=o)},b=m.map(t=>p(n[t])?"right":"left");a("align",t=>{for(const n of t.columns||[])w(b,n,t.align)});const $=n=>!1===t.auto_label?n:n.replace(/[._]/g," "),y=m.map($);let _,x;a("label",t=>{for(const[n,o]of Object.entries(t.labels||{}))w(y,n,o)}),a("width",t=>{if(t.table&&(x=t.table),t.widths){_||(_=m.map(()=>""));for(const[n,o]of Object.entries(t.widths))w(_,n,o)}});const v=new Array(c).fill(0);a("indent",t=>{if(t.rows)for(const n of t.rows)v[n-1]=t.level??1});const S=t=>{const n=[];for(let o=0;o<c;){const e=i(t[o]),s=[o+1];for(;++o<c&&i(t[o])===e;)s.push(o+1);n.push({label:e,rows:s})}return n};let M=[];if(u&&f.length&&n[f[0]]){const o=r(t.html_cols,f[0]);M.push(...S(n[f[0]]).map(t=>({...t,raw:o})))}a("row_group",t=>M.push({label:t.label,rows:t.rows})),a("group_order",t=>{if(!M.length)return;const n=[],o=[];for(const o of t.order||[]){const t=M.find(t=>t.label===o);t&&n.push(t)}for(const t of M)n.includes(t)||o.push(t);M=[...n,...o]});const j=[];if(!u&&f.length)for(const t of f){const o=new Array(c).fill(0);for(const e of S(n[t]||[]))o[e.rows[0]-1]=e.rows.length;j.push({col:t,label:d(e,t),spans:o})}const E=e.filter(t=>"style"===t.type);let L=(t.spanners||[]).map(t=>{const n=t.columns.slice().sort((t,n)=>m.indexOf(t)-m.indexOf(n));return{...t,columns:n}});if(t.auto_span){const n="string"==typeof t.auto_span?new RegExp(t.auto_span):/[._]/;L=[...L];for(let t=0;t<m.length;){const o=m[t].match(n);if(!o){t++;continue}const e=m[t].slice(0,o.index);let s=t+1;for(;s<m.length;){const t=m[s].match(n);if(!t||m[s].slice(0,t.index)!==e)break;s++}if(s-t>=2){L.push({label:e,columns:m.slice(t,s)});for(let o=t;o<s;o++){const t=m[o].match(n);t&&(y[o]=$(m[o].slice(t.index+t[0].length)))}}t=s}}const k={};for(const t of e){const n=o[t.type];if(!n)continue;const e=n.resolve(t)||{};for(const t of Object.keys(e))k[t]={rnd:n,cfg:e[t]}}return{visible:m,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:M,rowSpans:j,styles:E,spanners:L,cellMap:k,sum:l&&{by:l.by,rows:l.rows||[],grand:l.grand},footnotes:t.footnotes||[],notes:t.notes||[],header:t.header||{},nRow:c}}(n),H=new Set(k?[...k.rows,k.grand]:[]),R=m-(k?.grand?1:0),N={esc:e,isNum:u,str:i},D=function(t){const n=[],o={};return t.forEach(t=>{null==o[t.text]&&(o[t.text]=n.length+1,n.push(t.text))}),{order:n,idx:o}}(A),q=((t,n)=>(o,e)=>{const s=new Set;for(const l of t){const t=l.location;t.type===o&&("title"===o?t.group===e:"column_labels"===o?t.columns.includes(e):"column_spanners"===o?t.spanners.includes(e):"row_groups"===o&&("all"===t.match||"exact"===t.match&&t.values.includes(e)||"starts_with"===t.match&&e.startsWith(t.value)))&&s.add(n[l.text])}return[...s].sort((t,n)=>t-n)})(A,D.idx),F=M.length,W=w.length+F,B=t=>r(n.html_cols,t),C=[`<table class="lt-table"${x?` style="width:${x}"`:""}>`],z=t.LT?.plugins?.interactive&&n.interactive?.pager,P=!n._viewRows&&Array.isArray(z)&&z[0]?z[0]:0,I=(t,n)=>{const o=q(t,n);return o.length?a(o):""},K=(t,n)=>g[t]?.[n-1]??"",G=(t,n)=>n?` ${t}="${n}"`:"",J=w.map((t,n)=>((0===n&&S.length?"lt-indent ":"")+({right:"al-r",center:"al-c"}[b[n]]||"")).trimEnd()),Q=(t,n,o)=>{for(let e=1;e<=m;e++)if(!t||t.includes(e))for(const t of n||w){const n=w.indexOf(t);n>=0&&o(`${e},${n}`,t,e)}},U={},V={},X={},Y=(t,n,o,e)=>{t[n]=t[n]?t[n]+e+o:o};for(const t of j){const n=t.test&&c(t.test),o=t.rows&&!t.columns&&!n;if(o&&t.css)for(const n of t.rows)Y(X,n,t.css,";");Q(t.rows,t.columns?[].concat(t.columns):null,(e,s,l)=>{n&&!n(f[s][l-1])||(t.css&&!o&&Y(U,e,t.css,";"),t.class&&Y(V,e,t.class," "))})}const Z=(t,n)=>parseInt(t.slice(n,n+2),16),tt=t=>(t/=255)<=.04045?t/12.92:((t+.055)/1.055)**2.4,nt=t=>.2126*tt(t[0])+.7152*tt(t[1])+.0722*tt(t[2]);for(const t of(n.ops||[]).filter(t=>"color"===t.type))for(const n of[].concat(t.columns)){const o=(f[n]||[]).filter((t,n)=>u(t)&&!H.has(n+1)),e=t.palette,[s,l]=t.domain||[o.reduce((t,n)=>Math.min(t,n),1/0),o.reduce((t,n)=>Math.max(t,n),-1/0)];Q(null,[n],(n,o,r)=>{const c=f[o][r-1];if(!u(c)||H.has(r))return;const a=(e.length-1)*(l>s?Math.min(1,Math.max(0,(c-s)/(l-s))):0),i=Math.min(Math.floor(a),e.length-2),p=a-i,h=[1,3,5].map(t=>Math.round(Z(e[i],t)*(1-p)+Z(e[i+1],t)*p)),d=!1===t.contrast?"":";color:"+(nt(h)<.179?"#fff":"#000");Y(U,n,`background:rgb(${h})${d}`,";")})}_&&_.some(t=>t)&&(C.push("<colgroup>"),F&&C.push("<col>".repeat(F)),_.forEach(t=>C.push(`<col${G("style",t?`width:${t}`:"")}>`)),C.push("</colgroup>"));const ot=[["title","lt-title"],["subtitle","lt-subtitle"]].filter(([t])=>null!=O[t]&&""!==O[t]).map(([t,n])=>`<div class="${n}">${s(O[t])}${I("title",t)}</div>`);if(ot.length&&C.push('<caption class="lt-caption">',...ot,"</caption>"),C.push("<thead>"),E.length){const t='<th class="lt-spanner-empty"></th>';C.push('<tr class="lt-spanner-row">'),C.push(t.repeat(F));for(let n=0;n<w.length;){const o=E.find(t=>t.columns[0]===w[n]);o?(C.push(`<th colspan="${o.columns.length}" scope="colgroup" class="lt-spanner">${s(o.label)}${I("column_spanners",o.label)}</th>`),n+=o.columns.length):(C.push(t),n++)}C.push("</tr>")}C.push("<tr>");for(const t of M)C.push(`<th scope="col" class="lt-row-group">${s(t.label)}</th>`);w.forEach((t,o)=>C.push(`<th scope="col"${G("class",J[o])}${y[o]!==t?` title="${e(t)}"`:""}>${s(y[o])}${I("column_labels",t)}${n.types?`<br><span class="lt-type">${e(n.types[t])}</span>`:""}</th>`)),C.push("</tr></thead>");const et={};for(const t of A){if("body"!==t.location.type)continue;const n=D.idx[t.text];Q(t.location.rows,t.location.columns||[],t=>{const o=et[t]||=[];o.includes(n)||o.push(n)})}const st=(t,n)=>{C.push(`<tr${G("class",H.has(t)&&"lt-summary")}${G("style",X[t])}>`);for(let o=0;o<M.length;o++){const e=M[o];let s=n?n[o]:null;if(!n){const n=e.spans[t-1],o=(e.spans[t-2]||0)-1;s=n>0?{label:!0,open:n>1}:o>0?{fill:o}:null}s&&(s.label?C.push(`<th scope="row" class="lt-row-group${s.open?" lt-row-open":""}">${l(B(e.col),K(e.col,t))}${I("row_groups",i(f[e.col][t-1]))}</th>`):C.push(`<th class="lt-row-group"${G("rowspan",s.fill>1?s.fill:0)}></th>`))}const o=v[t-1]||0;for(let n=0;n<w.length;n++){const s=`${t},${n}`,r=w[n],c=et[s],u=V[s],p=[J[n],u].filter(Boolean).join(" ");let h=U[s]||"";0===n&&o&&(h=(h?h+";":"")+`padding-left:${o+1}em`);const d=L[r];if(d){const n=[p,d.rnd.cellClass?.(d.cfg)||""].filter(Boolean).join(" ");C.push(`<td${G("class",n)}${G("style",h)}>${d.rnd.cell(d.cfg,f,t,N)}${c?a(c.sort((t,n)=>t-n)):""}</td>`);continue}const m=i(f[r][t-1]),b=g[r][t-1],$=m!==b?` title="${e(m)}"`:"";C.push(`<td${G("class",p)}${G("style",h)}${$}>${l(B(r),b)}${c?a(c.sort((t,n)=>t-n)):""}</td>`)}C.push("</tr>")},lt=(t,n)=>`<tr class="lt-row-group"><th colspan="${W}" scope="colgroup">${l(n,t)}${I("row_groups",t)}</th></tr>`;if(C.push("<tbody>"),n._viewRows){const t=M.length?(t=>{const n=t.map(()=>[]);for(let o=0;o<M.length;o++){const e=t=>M.slice(0,o+1).map(n=>i(f[n.col][t-1])).join("\0");for(let s=0;s<t.length;){let l=s+1;const r=e(t[s]);for(;l<t.length&&e(t[l])===r;)l++;const c=l-s;n[s][o]={label:!0,open:c>1},c>1&&(n[s+1][o]={fill:c-1}),s=l}}return n})(n._viewRows.filter(t=>"number"==typeof t)):null;let o=0;for(const e of n._viewRows)e&&"object"==typeof e?C.push(lt(e.label,e.raw)):st(e,t?t[o++]:null)}else if(S.length){const t={};let n=0;for(const o of S){if(P&&n>=P)break;C.push(lt(o.label,o.raw));for(const e of o.rows)if(t[e]=1,st(e),P&&++n>=P)break}for(let o=1;o<=R&&(!P||n<P);o++)t[o]||(st(o),n++)}else{const t=P?Math.min(R,P):R;for(let n=1;n<=t;n++)st(n)}C.push("</tbody>");const rt=w.map(t=>L[t]&&L[t].rnd.foot?.(L[t].cfg,N)||""),ct=rt.some(t=>t);if(D.order.length||T.length||ct||k?.grand){const t=(t,n)=>`<tr class="${t}"><td colspan="${W}">${n}</td></tr>`;C.push('<tfoot class="lt-footer">'),k?.grand&&st(k.grand,M.map(()=>({fill:1}))),ct&&(C.push('<tr class="lt-plot-foot">'),C.push("<td></td>".repeat(F)),w.forEach((t,n)=>{const o=L[t],e=rt[n]&&o&&o.rnd.cellClass?.(o.cfg)||"",s=[J[n],e].filter(Boolean).join(" ");C.push(`<td${G("class",s)}>${rt[n]}</td>`)}),C.push("</tr>")),D.order.forEach((n,o)=>C.push(t("lt-footnote",`${a(o+1)} ${s(n)}`)));for(const n of T)C.push(t("lt-source-note",s(n)));C.push("</tfoot>")}C.push("</table>"),n._cols=w,n._display=g,n._tbl={labels:y,align:b,spanners:E,header:O,notes:T},n._groups=S.length?S:null,n._sum=k||null,n._indent=v.some(t=>t)?v:null,n._rowspan=M.length?M.map(t=>t.col):null;const at=n.wrap||{},it=["lt-wrap"].concat(at.class||[]).join(" "),ut=Object.keys(at).filter(t=>"class"!==t).map(t=>G(t,e(at[t]))).join(""),ft=n.rules?`<style>@scope{:scope{${[].concat(n.rules).join("")}}}</style>`:"";return`<div${G("class",it)}${ut}>${C.join("")}${ft}</div>`}const _=t.LT?.plugins||{},x=t.LT?.onMount||[],v=(t,n)=>{t._ltSpec=n;const o=t.tHead&&[...t.tHead.rows].pop(),e=(n._rowspan||[]).length;if(o){const s=t._ltHead={};(n._cols||[]).forEach((t,n)=>s[t]=o.cells[e+n])}return(t=>{const n=(t,n)=>{t.altKey&&n.classList.toggle("lt-raw")};t.onclick=o=>{1===o.detail&&n(o,t)},t.ondblclick=o=>{n(o,t.ownerDocument.documentElement)}})(t),x.forEach(o=>o(t,n)),t},S=t.LT?.d||{},M=(t,o)=>{o.data_key&&(o.data={...S[o.data_key]}),t.insertAdjacentHTML("afterend",y(o)),v(n(t.nextElementSibling,"table"),o)},j={push:t=>M(t.s,t.d)};(t.LT?.q||[]).forEach(j.push),t.LT={build:t=>M(document.currentScript,t),render:(t,o)=>(t.innerHTML=y(o),v(n(t,"table"),o)),refresh:t=>{const o=t?._ltSpec,e=t?.closest(".lt-wrap");if(!o||!e)return;e.insertAdjacentHTML("afterend",y(o));const s=e.nextElementSibling;return e.remove(),v(n(s,"table"),o)},buildHtml:y,plugins:_,onMount:x,cells:o,q:j,d:S,$:n,$$:(t,n)=>t.querySelectorAll(n),on:(t,n,o,e)=>t.addEventListener(n,o,e),off:(t,n,o)=>t.removeEventListener(n,o),numCol:p,dateFmt:b,asFn:c}})(window);



# Example 3 ----------------------------------
# the Hodges-Lehmann difference in location, and a standardized mean
# difference for a dichotomous variable
trial |>
  tbl_summary(by = trt, include = c(age, marker, response), missing = "no") |>
  add_difference(
    test = list(all_continuous() ~ "wilcox.test", response ~ "smd"),
    estimate_fun = all_continuous() ~ label_style_number(digits = 2),
    conf.level = 0.9
  )


.lt-wrap{margin:1em auto;overflow-x:auto}.lt-table{--bg:4px solid transparent;--bd:1.5px solid #888;& th,& td{padding:5px}border-collapse:separate;caption-side:top;border-spacing:0;border-top:var(--bd);border-bottom:var(--bd);margin:auto;& caption{text-align:center;border-top:var(--bd);padding:.5em;& .lt-title{font-size:1.2em}& .lt-subtitle{font-size:.9em}}& th{font-weight:400}& tbody{& :not(:last-child) :is(td,th){border-bottom:1px solid #ddd}& .lt-row-group :is(td,th){border-bottom:1.5px solid #ddd}& .lt-row-group{text-align:left;&.lt-row-open{border-bottom-color:#0000}}& tr:not(:has(~tr th.lt-row-group)) th.lt-row-group{border-bottom:none}}& thead th{border-bottom:1px solid #888;&:not(:first-child){border-left:var(--bg)}&:not(:last-child){border-right:var(--bg)}}& thead{z-index:2;background:canvas;position:sticky;top:0}& .lt-type{opacity:.6;font-size:.8em}& .lt-indent{padding-left:1em}& .lt-spanner-row{& .lt-spanner{text-align:center;border-bottom:1px solid #bbb}& .lt-spanner-empty{border-bottom:none}}& .lt-summary{font-weight:700}& .lt-footer{& .lt-summary :is(td,th){border-top:1px solid #888}& .lt-footnote:not(.lt-footnote+*) td{border-top:1px solid #aaa}& .lt-source-note:first-child td{border-top:1px dashed #aaa}& .lt-source-note{font-style:italic}}& .lt-footnote,& .lt-source-note,& .lti-pager-row{font-size:.85em}& .al-r{text-align:right}& .al-c{text-align:center}& .lt-fnref{color:#06c;&:before{content:" ["}&:after{content:"]"}}}.lt-raw [title]:after{content:" (" attr(title) ")";background:#ffffe0;font-size:.85em}

((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
{
  "data": {
    "label": ["Age", "Marker Level (ng/mL)", "Tumor Response"],
    "stat_1": ["59 (51, 66)", "0.72 (0.39, 1.19)", "22 (24%)"],
    "stat_2": ["62 (54, 71)", "0.68 (0.29, 1.25)", "24 (24%)"],
    "estimate": ["-3.00", "0.06", "-0.01"],
    "conf.low": ["-6.00, -1.00", "-0.08, 0.18", "-0.25, 0.23"],
    "p.value": ["0.043", "0.5", ""]
  },
  "ops": [
    {
      "type": "label",
      "labels": {
        "label": ["<strong>Characteristic</strong>"],
        "stat_1": ["<strong>Drug A</strong><br>N = 95"],
        "stat_2": ["<strong>Drug B</strong><br>N = 105"],
        "estimate": ["<strong>Difference</strong>"],
        "conf.low": ["<strong>90% CI</strong>"],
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
      "columns": ["stat_1", "stat_2", "estimate", "conf.low", "p.value"],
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
      "text": ["Wilcoxon rank sum test; Standardized Mean Difference"],
      "location": {
        "type": "column_labels",
        "columns": ["estimate", "conf.low", "p.value"]
      }
    }
  ],
  "notes": [
    ["Abbreviation: CI = Confidence Interval"]
  ]
}
})
(t=>{"use strict";if(t.LT?.buildHtml)return;const n=(t,n)=>t.querySelector(n),o=t.LT?.cells||{},e=t=>String(t).replace(/&/g,"&amp;").replace(/[<]/g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"),s=t=>Array.isArray(t)?String(t[0]??""):e(t),l=(t,n)=>t?String(n??""):e(n),r=(t,n)=>!0===t||Array.isArray(t)&&t.includes(n),c=t=>"string"==typeof t?new Function(`return (${t})`)():t,a=t=>`<sup class="lt-fnref">${[].concat(t)}</sup>`,i=t=>t===1/0?"∞":t===-1/0?"-∞":String(t??""),u=t=>"number"==typeof t&&isFinite(t),f=t=>u(t)||Math.abs(t)===1/0,p=t=>t?.length&&"number"==typeof t.find(t=>null!=t),h=t=>(t.columns||Object.keys(t.data||{})).filter(n=>n in(t.data||{})),d=(t,n)=>{let o=n;for(const e of t)"label"===e.type&&null!=e.labels?.[n]&&(o=e.labels[n]);return o};function g(t,n,o,e){if(t===1/0)return"∞";if(t===-1/0)return"−∞";if(!u(t))return null;let s=null!=e?function(t){if(!/e/i.test(t))return t;const[,n,o,e="",s]=t.match(/^(-?)(\d+)(?:\.(\d+))?e([+-]?\d+)$/i),l=+s,r=o+e,c=o.length+l;let a;return a=c<=0?`0.${"0".repeat(-c)}${r}`:c>=r.length?r+"0".repeat(c-r.length):`${r.slice(0,c)}.${r.slice(c)}`,n+a}(t.toPrecision(e)):null!=n?t.toFixed(n):String(t);if(/^-0(\.0+)?$/.test(s)&&(s=s.slice(1)),o){const t=s.split(".");t[0]=t[0].replace(/\B(?=(\d{3})+(?!\d))/g,o),s=t.join(".")}return"-"===s[0]&&(s=`−${s.slice(1)}`),null!=n||o||null!=e?s:null}function m(t,n){if(!n)return t.filter(t=>""!==t).join(" ");let o=n,e="";for(;o;){const n=o.match(/<<(.*?)>>/);if(!n){e+=w(o,t);break}n.index>0&&(e+=w(o.slice(0,n.index),t));const s=n[1],l=[...s.matchAll(/\{(\d+)\}/g)].map(t=>+t[1]);l.length&&!l.every(n=>""!==t[n-1])||(e+=w(s,t)),o=o.slice(n.index+n[0].length)}return e}function w(t,n){return n.forEach((n,o)=>t=t.split(`{${o+1}}`).join(n)),t}const b=t=>{const n=t?.filter(t=>null!=t&&!isNaN(t));return n?.length&&n.every(t=>t instanceof Date)?t=>isNaN(t)?"":t.toLocaleString("sv"):null};function $(t){const n=t.data||{},o=t.ops||[],e=h(t),s=e.length?n[e[0]].length:0,l={};for(const t of e)l[t]=n[t].map(i);!function(t,n,o){if(!1===t.auto_format)return;const e=t.data||{},s=t.ops||[],l=h(t);for(const t of l){const o=b(e[t]);o&&e[t].forEach((e,s)=>{null!=e&&(n[t][s]=o(e))})}const r=new Set;for(const t of s)if("fmt_number"===t.type)for(const n of t.columns||l)r.add(n);for(const t of l){if(r.has(t))continue;const l=e[t];if(!p(l))continue;const c=d(s,t),a=/%|[ _](pct|percent)$/i.test(c);if(/year/i.test(c)&&l.every(t=>null==t||/^\d{4}$/.test(String(t))))continue;let i=0,h=0;for(const t of l){if(!u(t))continue;const n=Math.abs(a?100*t:t),o=n<1?0:Math.floor(Math.log10(n))+1;o>i&&(i=o);const e=String(t).match(/\.(\d+)/);if(!e)continue;const s=e[1].replace(/0+$/,"").length-(a?2:0);s>h&&(h=s)}h=Math.min(h,Math.max(4-i,0));for(let e=0;e<o;e++){const o=l[e];if(!f(o))continue;const s=g(a?100*o:o,h," ");null!=s&&(n[t][e]=s+(a?"%":""))}}}(t,l,s);const r=(t,o)=>{for(const e of t)if(n[e])for(let t=0;t<s;t++)o(e,t,n[e][t])};for(const t of o){const n=t.columns||e;switch(t.type){case"fmt_number":{const o=t.transform&&c(t.transform);r(n,(n,e,s)=>{if(!f(s))return;const r=!0===t.percent?+(100*s).toPrecision(15):s,c=t.percent?"%":"",a=g(r,t.decimals,t.big_mark??"",t.sig_digits),i=t.prefix||"",u=(t.suffix||"")+c,p=null!=a?i+a+u:i||u?i+String(r)+u:null;if(null!=p){const t=o?o(s,p):p;null!=t&&(l[n][e]=String(t))}});break}case"fmt_date":r(n,(n,o,e)=>{if(null==e)return;const s=e instanceof Date?e:new Date(/^\d{4}-\d\d-\d\d$/.test(e)?e+"T00:00":e);isNaN(s)||(l[n][o]=t.method?s[t.method]():t.options?s.toLocaleDateString(t.locale,t.options):s.toLocaleDateString(t.locale))});break;case"sub":r(n,(n,o,e)=>{null!=t.small&&u(e)&&0!==e&&Math.abs(e)<t.small?l[n][o]=t.small_text??`<${t.small}`:null!=t.zero&&0===e?l[n][o]=t.zero:null!=t.missing&&null==e&&(l[n][o]=t.missing)});break;case"merge":{const n=t.columns;if(!n||n.length<2)break;const o=n[0];for(let e=0;e<s;e++){const s=n.map(t=>l[t]?.[e]??"");l[o][e]=m(s,t.pattern)}break}}}const a=void 0===t.missing?"—":t.missing;if(a)for(const t of e)for(let o=0;o<s;o++)null==n[t][o]&&""===l[t][o]&&(l[t][o]=a);return{display:l,nRow:s}}function y(n){!function(t){if(!1===t.sort||!t.row_group)return;const n=t.data||{},o=[].concat(t.row_group),e=h(t),s=e.length?n[e[0]].length:0;if(!s)return;const l=Array.from({length:s},(t,n)=>n),r=(t.ops||[]).find(t=>"summary"===t.type),c=new Array(s).fill(0);for(const t of r?.rows||[])c[t-1]=1;r?.grand&&(c[r.grand-1]=2),l.sort((t,e)=>{for(const s of o){const o=n[s]?.[t],l=n[s]?.[e];if(o!=l){if(null==o)return 1;if(null==l)return-1;if(o<l)return-1;if(o>l)return 1}}return c[t]-c[e]});for(const t of e)n[t]=l.map(o=>n[t][o]);const a=new Array(s);for(let t=0;t<s;t++)a[l[t]]=t+1;for(const n of t.ops||[])n.rows&&(n.rows=n.rows.map(t=>a[t-1])),n.grand&&(n.grand=a[n.grand-1])}(n),function(t){const n=t.data||(t.data={}),o=n[h(t)[0]]?.length||0;for(const e of t.ops||[])"add_col"===e.type&&e.column&&!(e.column in n)&&(n[e.column]=new Array(o).fill(e.value??""),t.columns&&!t.columns.includes(e.column)&&(t.columns=[...t.columns,e.column]))}(n);const f=n.data||{},{display:g,nRow:m}=$(n),{visible:w,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:S,rowSpans:M,styles:j,spanners:E,cellMap:L,sum:k,footnotes:A,notes:T,header:O}=function(t){const n=t.data||{},e=t.ops||[],s=h(t),l=e.find(t=>"summary"===t.type),c=(s.length?n[s[0]].length:0)-(l?.grand?1:0),a=(t,n)=>{for(const o of e)o.type===t&&n(o)};let u="string"==typeof t.row_group;const f=Array.isArray(t.row_group)?t.row_group:t.row_group?[t.row_group]:[];u||1!==f.length||!1===t.auto_sep||p(n[f[0]])||!n[f[0]]?.some(t=>(t+"").length>20)||(u=!0);const g=new Set;for(const t of f)g.add(t);a("merge",t=>{!1!==t.hide&&t.columns&&t.columns.slice(1).forEach(t=>g.add(t))}),a("hide",t=>(t.columns||[]).forEach(t=>g.add(t)));let m=s.filter(t=>!g.has(t));a("move",t=>{const n=(t.columns||[]).filter(t=>m.includes(t));if(!n.length)return;const o=m.filter(t=>!n.includes(t));if(null==t.after)m=[...n,...o];else{const e=o.indexOf(t.after);e>=0&&(m=[...o.slice(0,e+1),...n,...o.slice(e+1)])}});const w=(t,n,o)=>{const e=m.indexOf(n);e>=0&&(t[e]=o)},b=m.map(t=>p(n[t])?"right":"left");a("align",t=>{for(const n of t.columns||[])w(b,n,t.align)});const $=n=>!1===t.auto_label?n:n.replace(/[._]/g," "),y=m.map($);let _,x;a("label",t=>{for(const[n,o]of Object.entries(t.labels||{}))w(y,n,o)}),a("width",t=>{if(t.table&&(x=t.table),t.widths){_||(_=m.map(()=>""));for(const[n,o]of Object.entries(t.widths))w(_,n,o)}});const v=new Array(c).fill(0);a("indent",t=>{if(t.rows)for(const n of t.rows)v[n-1]=t.level??1});const S=t=>{const n=[];for(let o=0;o<c;){const e=i(t[o]),s=[o+1];for(;++o<c&&i(t[o])===e;)s.push(o+1);n.push({label:e,rows:s})}return n};let M=[];if(u&&f.length&&n[f[0]]){const o=r(t.html_cols,f[0]);M.push(...S(n[f[0]]).map(t=>({...t,raw:o})))}a("row_group",t=>M.push({label:t.label,rows:t.rows})),a("group_order",t=>{if(!M.length)return;const n=[],o=[];for(const o of t.order||[]){const t=M.find(t=>t.label===o);t&&n.push(t)}for(const t of M)n.includes(t)||o.push(t);M=[...n,...o]});const j=[];if(!u&&f.length)for(const t of f){const o=new Array(c).fill(0);for(const e of S(n[t]||[]))o[e.rows[0]-1]=e.rows.length;j.push({col:t,label:d(e,t),spans:o})}const E=e.filter(t=>"style"===t.type);let L=(t.spanners||[]).map(t=>{const n=t.columns.slice().sort((t,n)=>m.indexOf(t)-m.indexOf(n));return{...t,columns:n}});if(t.auto_span){const n="string"==typeof t.auto_span?new RegExp(t.auto_span):/[._]/;L=[...L];for(let t=0;t<m.length;){const o=m[t].match(n);if(!o){t++;continue}const e=m[t].slice(0,o.index);let s=t+1;for(;s<m.length;){const t=m[s].match(n);if(!t||m[s].slice(0,t.index)!==e)break;s++}if(s-t>=2){L.push({label:e,columns:m.slice(t,s)});for(let o=t;o<s;o++){const t=m[o].match(n);t&&(y[o]=$(m[o].slice(t.index+t[0].length)))}}t=s}}const k={};for(const t of e){const n=o[t.type];if(!n)continue;const e=n.resolve(t)||{};for(const t of Object.keys(e))k[t]={rnd:n,cfg:e[t]}}return{visible:m,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:M,rowSpans:j,styles:E,spanners:L,cellMap:k,sum:l&&{by:l.by,rows:l.rows||[],grand:l.grand},footnotes:t.footnotes||[],notes:t.notes||[],header:t.header||{},nRow:c}}(n),H=new Set(k?[...k.rows,k.grand]:[]),R=m-(k?.grand?1:0),N={esc:e,isNum:u,str:i},D=function(t){const n=[],o={};return t.forEach(t=>{null==o[t.text]&&(o[t.text]=n.length+1,n.push(t.text))}),{order:n,idx:o}}(A),q=((t,n)=>(o,e)=>{const s=new Set;for(const l of t){const t=l.location;t.type===o&&("title"===o?t.group===e:"column_labels"===o?t.columns.includes(e):"column_spanners"===o?t.spanners.includes(e):"row_groups"===o&&("all"===t.match||"exact"===t.match&&t.values.includes(e)||"starts_with"===t.match&&e.startsWith(t.value)))&&s.add(n[l.text])}return[...s].sort((t,n)=>t-n)})(A,D.idx),F=M.length,W=w.length+F,B=t=>r(n.html_cols,t),C=[`<table class="lt-table"${x?` style="width:${x}"`:""}>`],z=t.LT?.plugins?.interactive&&n.interactive?.pager,P=!n._viewRows&&Array.isArray(z)&&z[0]?z[0]:0,I=(t,n)=>{const o=q(t,n);return o.length?a(o):""},K=(t,n)=>g[t]?.[n-1]??"",G=(t,n)=>n?` ${t}="${n}"`:"",J=w.map((t,n)=>((0===n&&S.length?"lt-indent ":"")+({right:"al-r",center:"al-c"}[b[n]]||"")).trimEnd()),Q=(t,n,o)=>{for(let e=1;e<=m;e++)if(!t||t.includes(e))for(const t of n||w){const n=w.indexOf(t);n>=0&&o(`${e},${n}`,t,e)}},U={},V={},X={},Y=(t,n,o,e)=>{t[n]=t[n]?t[n]+e+o:o};for(const t of j){const n=t.test&&c(t.test),o=t.rows&&!t.columns&&!n;if(o&&t.css)for(const n of t.rows)Y(X,n,t.css,";");Q(t.rows,t.columns?[].concat(t.columns):null,(e,s,l)=>{n&&!n(f[s][l-1])||(t.css&&!o&&Y(U,e,t.css,";"),t.class&&Y(V,e,t.class," "))})}const Z=(t,n)=>parseInt(t.slice(n,n+2),16),tt=t=>(t/=255)<=.04045?t/12.92:((t+.055)/1.055)**2.4,nt=t=>.2126*tt(t[0])+.7152*tt(t[1])+.0722*tt(t[2]);for(const t of(n.ops||[]).filter(t=>"color"===t.type))for(const n of[].concat(t.columns)){const o=(f[n]||[]).filter((t,n)=>u(t)&&!H.has(n+1)),e=t.palette,[s,l]=t.domain||[o.reduce((t,n)=>Math.min(t,n),1/0),o.reduce((t,n)=>Math.max(t,n),-1/0)];Q(null,[n],(n,o,r)=>{const c=f[o][r-1];if(!u(c)||H.has(r))return;const a=(e.length-1)*(l>s?Math.min(1,Math.max(0,(c-s)/(l-s))):0),i=Math.min(Math.floor(a),e.length-2),p=a-i,h=[1,3,5].map(t=>Math.round(Z(e[i],t)*(1-p)+Z(e[i+1],t)*p)),d=!1===t.contrast?"":";color:"+(nt(h)<.179?"#fff":"#000");Y(U,n,`background:rgb(${h})${d}`,";")})}_&&_.some(t=>t)&&(C.push("<colgroup>"),F&&C.push("<col>".repeat(F)),_.forEach(t=>C.push(`<col${G("style",t?`width:${t}`:"")}>`)),C.push("</colgroup>"));const ot=[["title","lt-title"],["subtitle","lt-subtitle"]].filter(([t])=>null!=O[t]&&""!==O[t]).map(([t,n])=>`<div class="${n}">${s(O[t])}${I("title",t)}</div>`);if(ot.length&&C.push('<caption class="lt-caption">',...ot,"</caption>"),C.push("<thead>"),E.length){const t='<th class="lt-spanner-empty"></th>';C.push('<tr class="lt-spanner-row">'),C.push(t.repeat(F));for(let n=0;n<w.length;){const o=E.find(t=>t.columns[0]===w[n]);o?(C.push(`<th colspan="${o.columns.length}" scope="colgroup" class="lt-spanner">${s(o.label)}${I("column_spanners",o.label)}</th>`),n+=o.columns.length):(C.push(t),n++)}C.push("</tr>")}C.push("<tr>");for(const t of M)C.push(`<th scope="col" class="lt-row-group">${s(t.label)}</th>`);w.forEach((t,o)=>C.push(`<th scope="col"${G("class",J[o])}${y[o]!==t?` title="${e(t)}"`:""}>${s(y[o])}${I("column_labels",t)}${n.types?`<br><span class="lt-type">${e(n.types[t])}</span>`:""}</th>`)),C.push("</tr></thead>");const et={};for(const t of A){if("body"!==t.location.type)continue;const n=D.idx[t.text];Q(t.location.rows,t.location.columns||[],t=>{const o=et[t]||=[];o.includes(n)||o.push(n)})}const st=(t,n)=>{C.push(`<tr${G("class",H.has(t)&&"lt-summary")}${G("style",X[t])}>`);for(let o=0;o<M.length;o++){const e=M[o];let s=n?n[o]:null;if(!n){const n=e.spans[t-1],o=(e.spans[t-2]||0)-1;s=n>0?{label:!0,open:n>1}:o>0?{fill:o}:null}s&&(s.label?C.push(`<th scope="row" class="lt-row-group${s.open?" lt-row-open":""}">${l(B(e.col),K(e.col,t))}${I("row_groups",i(f[e.col][t-1]))}</th>`):C.push(`<th class="lt-row-group"${G("rowspan",s.fill>1?s.fill:0)}></th>`))}const o=v[t-1]||0;for(let n=0;n<w.length;n++){const s=`${t},${n}`,r=w[n],c=et[s],u=V[s],p=[J[n],u].filter(Boolean).join(" ");let h=U[s]||"";0===n&&o&&(h=(h?h+";":"")+`padding-left:${o+1}em`);const d=L[r];if(d){const n=[p,d.rnd.cellClass?.(d.cfg)||""].filter(Boolean).join(" ");C.push(`<td${G("class",n)}${G("style",h)}>${d.rnd.cell(d.cfg,f,t,N)}${c?a(c.sort((t,n)=>t-n)):""}</td>`);continue}const m=i(f[r][t-1]),b=g[r][t-1],$=m!==b?` title="${e(m)}"`:"";C.push(`<td${G("class",p)}${G("style",h)}${$}>${l(B(r),b)}${c?a(c.sort((t,n)=>t-n)):""}</td>`)}C.push("</tr>")},lt=(t,n)=>`<tr class="lt-row-group"><th colspan="${W}" scope="colgroup">${l(n,t)}${I("row_groups",t)}</th></tr>`;if(C.push("<tbody>"),n._viewRows){const t=M.length?(t=>{const n=t.map(()=>[]);for(let o=0;o<M.length;o++){const e=t=>M.slice(0,o+1).map(n=>i(f[n.col][t-1])).join("\0");for(let s=0;s<t.length;){let l=s+1;const r=e(t[s]);for(;l<t.length&&e(t[l])===r;)l++;const c=l-s;n[s][o]={label:!0,open:c>1},c>1&&(n[s+1][o]={fill:c-1}),s=l}}return n})(n._viewRows.filter(t=>"number"==typeof t)):null;let o=0;for(const e of n._viewRows)e&&"object"==typeof e?C.push(lt(e.label,e.raw)):st(e,t?t[o++]:null)}else if(S.length){const t={};let n=0;for(const o of S){if(P&&n>=P)break;C.push(lt(o.label,o.raw));for(const e of o.rows)if(t[e]=1,st(e),P&&++n>=P)break}for(let o=1;o<=R&&(!P||n<P);o++)t[o]||(st(o),n++)}else{const t=P?Math.min(R,P):R;for(let n=1;n<=t;n++)st(n)}C.push("</tbody>");const rt=w.map(t=>L[t]&&L[t].rnd.foot?.(L[t].cfg,N)||""),ct=rt.some(t=>t);if(D.order.length||T.length||ct||k?.grand){const t=(t,n)=>`<tr class="${t}"><td colspan="${W}">${n}</td></tr>`;C.push('<tfoot class="lt-footer">'),k?.grand&&st(k.grand,M.map(()=>({fill:1}))),ct&&(C.push('<tr class="lt-plot-foot">'),C.push("<td></td>".repeat(F)),w.forEach((t,n)=>{const o=L[t],e=rt[n]&&o&&o.rnd.cellClass?.(o.cfg)||"",s=[J[n],e].filter(Boolean).join(" ");C.push(`<td${G("class",s)}>${rt[n]}</td>`)}),C.push("</tr>")),D.order.forEach((n,o)=>C.push(t("lt-footnote",`${a(o+1)} ${s(n)}`)));for(const n of T)C.push(t("lt-source-note",s(n)));C.push("</tfoot>")}C.push("</table>"),n._cols=w,n._display=g,n._tbl={labels:y,align:b,spanners:E,header:O,notes:T},n._groups=S.length?S:null,n._sum=k||null,n._indent=v.some(t=>t)?v:null,n._rowspan=M.length?M.map(t=>t.col):null;const at=n.wrap||{},it=["lt-wrap"].concat(at.class||[]).join(" "),ut=Object.keys(at).filter(t=>"class"!==t).map(t=>G(t,e(at[t]))).join(""),ft=n.rules?`<style>@scope{:scope{${[].concat(n.rules).join("")}}}</style>`:"";return`<div${G("class",it)}${ut}>${C.join("")}${ft}</div>`}const _=t.LT?.plugins||{},x=t.LT?.onMount||[],v=(t,n)=>{t._ltSpec=n;const o=t.tHead&&[...t.tHead.rows].pop(),e=(n._rowspan||[]).length;if(o){const s=t._ltHead={};(n._cols||[]).forEach((t,n)=>s[t]=o.cells[e+n])}return(t=>{const n=(t,n)=>{t.altKey&&n.classList.toggle("lt-raw")};t.onclick=o=>{1===o.detail&&n(o,t)},t.ondblclick=o=>{n(o,t.ownerDocument.documentElement)}})(t),x.forEach(o=>o(t,n)),t},S=t.LT?.d||{},M=(t,o)=>{o.data_key&&(o.data={...S[o.data_key]}),t.insertAdjacentHTML("afterend",y(o)),v(n(t.nextElementSibling,"table"),o)},j={push:t=>M(t.s,t.d)};(t.LT?.q||[]).forEach(j.push),t.LT={build:t=>M(document.currentScript,t),render:(t,o)=>(t.innerHTML=y(o),v(n(t,"table"),o)),refresh:t=>{const o=t?._ltSpec,e=t?.closest(".lt-wrap");if(!o||!e)return;e.insertAdjacentHTML("afterend",y(o));const s=e.nextElementSibling;return e.remove(),v(n(s,"table"),o)},buildHtml:y,plugins:_,onMount:x,cells:o,q:j,d:S,$:n,$$:(t,n)=>t.querySelectorAll(n),on:(t,n,o,e)=>t.addEventListener(n,o,e),off:(t,n,o)=>t.removeEventListener(n,o),numCol:p,dateFmt:b,asFn:c}})(window);



# Example 4 ----------------------------------
# two of three groups, in the order given
trial |>
  tbl_summary(
    by = grade,
    include = c(age, marker),
    statistic = all_continuous() ~ "{mean} ({sd})",
    missing = "no"
  ) |>
  add_difference(levels = c("I", "III"))


.lt-wrap{margin:1em auto;overflow-x:auto}.lt-table{--bg:4px solid transparent;--bd:1.5px solid #888;& th,& td{padding:5px}border-collapse:separate;caption-side:top;border-spacing:0;border-top:var(--bd);border-bottom:var(--bd);margin:auto;& caption{text-align:center;border-top:var(--bd);padding:.5em;& .lt-title{font-size:1.2em}& .lt-subtitle{font-size:.9em}}& th{font-weight:400}& tbody{& :not(:last-child) :is(td,th){border-bottom:1px solid #ddd}& .lt-row-group :is(td,th){border-bottom:1.5px solid #ddd}& .lt-row-group{text-align:left;&.lt-row-open{border-bottom-color:#0000}}& tr:not(:has(~tr th.lt-row-group)) th.lt-row-group{border-bottom:none}}& thead th{border-bottom:1px solid #888;&:not(:first-child){border-left:var(--bg)}&:not(:last-child){border-right:var(--bg)}}& thead{z-index:2;background:canvas;position:sticky;top:0}& .lt-type{opacity:.6;font-size:.8em}& .lt-indent{padding-left:1em}& .lt-spanner-row{& .lt-spanner{text-align:center;border-bottom:1px solid #bbb}& .lt-spanner-empty{border-bottom:none}}& .lt-summary{font-weight:700}& .lt-footer{& .lt-summary :is(td,th){border-top:1px solid #888}& .lt-footnote:not(.lt-footnote+*) td{border-top:1px solid #aaa}& .lt-source-note:first-child td{border-top:1px dashed #aaa}& .lt-source-note{font-style:italic}}& .lt-footnote,& .lt-source-note,& .lti-pager-row{font-size:.85em}& .al-r{text-align:right}& .al-c{text-align:center}& .lt-fnref{color:#06c;&:before{content:" ["}&:after{content:"]"}}}.lt-raw [title]:after{content:" (" attr(title) ")";background:#ffffe0;font-size:.85em}

((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
{
  "data": {
    "label": ["Age", "Marker Level (ng/mL)"],
    "stat_1": ["62 (12)", "0.96 (0.96)"],
    "stat_2": ["61 (11)", "1.01 (0.97)"],
    "stat_3": ["60 (12)", "1.06 (1.07)"],
    "estimate": ["1.8", "-0.10"],
    "conf.low": ["-2.7, 6.3", "-0.49, 0.29"],
    "p.value": ["0.4", "0.6"]
  },
  "ops": [
    {
      "type": "label",
      "labels": {
        "label": ["<strong>Characteristic</strong>"],
        "stat_1": ["<strong>I</strong><br>N = 62"],
        "stat_2": ["<strong>II</strong><br>N = 83"],
        "stat_3": ["<strong>III</strong><br>N = 55"],
        "estimate": ["<strong>Difference</strong>"],
        "conf.low": ["<strong>95% CI</strong>"],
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
      "columns": ["stat_1", "stat_2", "stat_3", "estimate", "conf.low", "p.value"],
      "align": "center"
    }
  ],
  "auto_format": false,
  "auto_label": false,
  "footnotes": [
    {
      "text": ["Mean (SD)"],
      "location": {
        "type": "column_labels",
        "columns": ["stat_1", "stat_2", "stat_3"]
      }
    },
    {
      "text": ["Welch Two Sample t-test"],
      "location": {
        "type": "column_labels",
        "columns": ["estimate", "conf.low", "p.value"]
      }
    },
    {
      "text": ["Difference: I - III"],
      "location": {
        "type": "column_labels",
        "columns": ["estimate", "conf.low", "p.value"]
      }
    }
  ],
  "notes": [
    ["Abbreviation: CI = Confidence Interval"]
  ]
}
})
(t=>{"use strict";if(t.LT?.buildHtml)return;const n=(t,n)=>t.querySelector(n),o=t.LT?.cells||{},e=t=>String(t).replace(/&/g,"&amp;").replace(/[<]/g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"),s=t=>Array.isArray(t)?String(t[0]??""):e(t),l=(t,n)=>t?String(n??""):e(n),r=(t,n)=>!0===t||Array.isArray(t)&&t.includes(n),c=t=>"string"==typeof t?new Function(`return (${t})`)():t,a=t=>`<sup class="lt-fnref">${[].concat(t)}</sup>`,i=t=>t===1/0?"∞":t===-1/0?"-∞":String(t??""),u=t=>"number"==typeof t&&isFinite(t),f=t=>u(t)||Math.abs(t)===1/0,p=t=>t?.length&&"number"==typeof t.find(t=>null!=t),h=t=>(t.columns||Object.keys(t.data||{})).filter(n=>n in(t.data||{})),d=(t,n)=>{let o=n;for(const e of t)"label"===e.type&&null!=e.labels?.[n]&&(o=e.labels[n]);return o};function g(t,n,o,e){if(t===1/0)return"∞";if(t===-1/0)return"−∞";if(!u(t))return null;let s=null!=e?function(t){if(!/e/i.test(t))return t;const[,n,o,e="",s]=t.match(/^(-?)(\d+)(?:\.(\d+))?e([+-]?\d+)$/i),l=+s,r=o+e,c=o.length+l;let a;return a=c<=0?`0.${"0".repeat(-c)}${r}`:c>=r.length?r+"0".repeat(c-r.length):`${r.slice(0,c)}.${r.slice(c)}`,n+a}(t.toPrecision(e)):null!=n?t.toFixed(n):String(t);if(/^-0(\.0+)?$/.test(s)&&(s=s.slice(1)),o){const t=s.split(".");t[0]=t[0].replace(/\B(?=(\d{3})+(?!\d))/g,o),s=t.join(".")}return"-"===s[0]&&(s=`−${s.slice(1)}`),null!=n||o||null!=e?s:null}function m(t,n){if(!n)return t.filter(t=>""!==t).join(" ");let o=n,e="";for(;o;){const n=o.match(/<<(.*?)>>/);if(!n){e+=w(o,t);break}n.index>0&&(e+=w(o.slice(0,n.index),t));const s=n[1],l=[...s.matchAll(/\{(\d+)\}/g)].map(t=>+t[1]);l.length&&!l.every(n=>""!==t[n-1])||(e+=w(s,t)),o=o.slice(n.index+n[0].length)}return e}function w(t,n){return n.forEach((n,o)=>t=t.split(`{${o+1}}`).join(n)),t}const b=t=>{const n=t?.filter(t=>null!=t&&!isNaN(t));return n?.length&&n.every(t=>t instanceof Date)?t=>isNaN(t)?"":t.toLocaleString("sv"):null};function $(t){const n=t.data||{},o=t.ops||[],e=h(t),s=e.length?n[e[0]].length:0,l={};for(const t of e)l[t]=n[t].map(i);!function(t,n,o){if(!1===t.auto_format)return;const e=t.data||{},s=t.ops||[],l=h(t);for(const t of l){const o=b(e[t]);o&&e[t].forEach((e,s)=>{null!=e&&(n[t][s]=o(e))})}const r=new Set;for(const t of s)if("fmt_number"===t.type)for(const n of t.columns||l)r.add(n);for(const t of l){if(r.has(t))continue;const l=e[t];if(!p(l))continue;const c=d(s,t),a=/%|[ _](pct|percent)$/i.test(c);if(/year/i.test(c)&&l.every(t=>null==t||/^\d{4}$/.test(String(t))))continue;let i=0,h=0;for(const t of l){if(!u(t))continue;const n=Math.abs(a?100*t:t),o=n<1?0:Math.floor(Math.log10(n))+1;o>i&&(i=o);const e=String(t).match(/\.(\d+)/);if(!e)continue;const s=e[1].replace(/0+$/,"").length-(a?2:0);s>h&&(h=s)}h=Math.min(h,Math.max(4-i,0));for(let e=0;e<o;e++){const o=l[e];if(!f(o))continue;const s=g(a?100*o:o,h," ");null!=s&&(n[t][e]=s+(a?"%":""))}}}(t,l,s);const r=(t,o)=>{for(const e of t)if(n[e])for(let t=0;t<s;t++)o(e,t,n[e][t])};for(const t of o){const n=t.columns||e;switch(t.type){case"fmt_number":{const o=t.transform&&c(t.transform);r(n,(n,e,s)=>{if(!f(s))return;const r=!0===t.percent?+(100*s).toPrecision(15):s,c=t.percent?"%":"",a=g(r,t.decimals,t.big_mark??"",t.sig_digits),i=t.prefix||"",u=(t.suffix||"")+c,p=null!=a?i+a+u:i||u?i+String(r)+u:null;if(null!=p){const t=o?o(s,p):p;null!=t&&(l[n][e]=String(t))}});break}case"fmt_date":r(n,(n,o,e)=>{if(null==e)return;const s=e instanceof Date?e:new Date(/^\d{4}-\d\d-\d\d$/.test(e)?e+"T00:00":e);isNaN(s)||(l[n][o]=t.method?s[t.method]():t.options?s.toLocaleDateString(t.locale,t.options):s.toLocaleDateString(t.locale))});break;case"sub":r(n,(n,o,e)=>{null!=t.small&&u(e)&&0!==e&&Math.abs(e)<t.small?l[n][o]=t.small_text??`<${t.small}`:null!=t.zero&&0===e?l[n][o]=t.zero:null!=t.missing&&null==e&&(l[n][o]=t.missing)});break;case"merge":{const n=t.columns;if(!n||n.length<2)break;const o=n[0];for(let e=0;e<s;e++){const s=n.map(t=>l[t]?.[e]??"");l[o][e]=m(s,t.pattern)}break}}}const a=void 0===t.missing?"—":t.missing;if(a)for(const t of e)for(let o=0;o<s;o++)null==n[t][o]&&""===l[t][o]&&(l[t][o]=a);return{display:l,nRow:s}}function y(n){!function(t){if(!1===t.sort||!t.row_group)return;const n=t.data||{},o=[].concat(t.row_group),e=h(t),s=e.length?n[e[0]].length:0;if(!s)return;const l=Array.from({length:s},(t,n)=>n),r=(t.ops||[]).find(t=>"summary"===t.type),c=new Array(s).fill(0);for(const t of r?.rows||[])c[t-1]=1;r?.grand&&(c[r.grand-1]=2),l.sort((t,e)=>{for(const s of o){const o=n[s]?.[t],l=n[s]?.[e];if(o!=l){if(null==o)return 1;if(null==l)return-1;if(o<l)return-1;if(o>l)return 1}}return c[t]-c[e]});for(const t of e)n[t]=l.map(o=>n[t][o]);const a=new Array(s);for(let t=0;t<s;t++)a[l[t]]=t+1;for(const n of t.ops||[])n.rows&&(n.rows=n.rows.map(t=>a[t-1])),n.grand&&(n.grand=a[n.grand-1])}(n),function(t){const n=t.data||(t.data={}),o=n[h(t)[0]]?.length||0;for(const e of t.ops||[])"add_col"===e.type&&e.column&&!(e.column in n)&&(n[e.column]=new Array(o).fill(e.value??""),t.columns&&!t.columns.includes(e.column)&&(t.columns=[...t.columns,e.column]))}(n);const f=n.data||{},{display:g,nRow:m}=$(n),{visible:w,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:S,rowSpans:M,styles:j,spanners:E,cellMap:L,sum:k,footnotes:A,notes:T,header:O}=function(t){const n=t.data||{},e=t.ops||[],s=h(t),l=e.find(t=>"summary"===t.type),c=(s.length?n[s[0]].length:0)-(l?.grand?1:0),a=(t,n)=>{for(const o of e)o.type===t&&n(o)};let u="string"==typeof t.row_group;const f=Array.isArray(t.row_group)?t.row_group:t.row_group?[t.row_group]:[];u||1!==f.length||!1===t.auto_sep||p(n[f[0]])||!n[f[0]]?.some(t=>(t+"").length>20)||(u=!0);const g=new Set;for(const t of f)g.add(t);a("merge",t=>{!1!==t.hide&&t.columns&&t.columns.slice(1).forEach(t=>g.add(t))}),a("hide",t=>(t.columns||[]).forEach(t=>g.add(t)));let m=s.filter(t=>!g.has(t));a("move",t=>{const n=(t.columns||[]).filter(t=>m.includes(t));if(!n.length)return;const o=m.filter(t=>!n.includes(t));if(null==t.after)m=[...n,...o];else{const e=o.indexOf(t.after);e>=0&&(m=[...o.slice(0,e+1),...n,...o.slice(e+1)])}});const w=(t,n,o)=>{const e=m.indexOf(n);e>=0&&(t[e]=o)},b=m.map(t=>p(n[t])?"right":"left");a("align",t=>{for(const n of t.columns||[])w(b,n,t.align)});const $=n=>!1===t.auto_label?n:n.replace(/[._]/g," "),y=m.map($);let _,x;a("label",t=>{for(const[n,o]of Object.entries(t.labels||{}))w(y,n,o)}),a("width",t=>{if(t.table&&(x=t.table),t.widths){_||(_=m.map(()=>""));for(const[n,o]of Object.entries(t.widths))w(_,n,o)}});const v=new Array(c).fill(0);a("indent",t=>{if(t.rows)for(const n of t.rows)v[n-1]=t.level??1});const S=t=>{const n=[];for(let o=0;o<c;){const e=i(t[o]),s=[o+1];for(;++o<c&&i(t[o])===e;)s.push(o+1);n.push({label:e,rows:s})}return n};let M=[];if(u&&f.length&&n[f[0]]){const o=r(t.html_cols,f[0]);M.push(...S(n[f[0]]).map(t=>({...t,raw:o})))}a("row_group",t=>M.push({label:t.label,rows:t.rows})),a("group_order",t=>{if(!M.length)return;const n=[],o=[];for(const o of t.order||[]){const t=M.find(t=>t.label===o);t&&n.push(t)}for(const t of M)n.includes(t)||o.push(t);M=[...n,...o]});const j=[];if(!u&&f.length)for(const t of f){const o=new Array(c).fill(0);for(const e of S(n[t]||[]))o[e.rows[0]-1]=e.rows.length;j.push({col:t,label:d(e,t),spans:o})}const E=e.filter(t=>"style"===t.type);let L=(t.spanners||[]).map(t=>{const n=t.columns.slice().sort((t,n)=>m.indexOf(t)-m.indexOf(n));return{...t,columns:n}});if(t.auto_span){const n="string"==typeof t.auto_span?new RegExp(t.auto_span):/[._]/;L=[...L];for(let t=0;t<m.length;){const o=m[t].match(n);if(!o){t++;continue}const e=m[t].slice(0,o.index);let s=t+1;for(;s<m.length;){const t=m[s].match(n);if(!t||m[s].slice(0,t.index)!==e)break;s++}if(s-t>=2){L.push({label:e,columns:m.slice(t,s)});for(let o=t;o<s;o++){const t=m[o].match(n);t&&(y[o]=$(m[o].slice(t.index+t[0].length)))}}t=s}}const k={};for(const t of e){const n=o[t.type];if(!n)continue;const e=n.resolve(t)||{};for(const t of Object.keys(e))k[t]={rnd:n,cfg:e[t]}}return{visible:m,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:M,rowSpans:j,styles:E,spanners:L,cellMap:k,sum:l&&{by:l.by,rows:l.rows||[],grand:l.grand},footnotes:t.footnotes||[],notes:t.notes||[],header:t.header||{},nRow:c}}(n),H=new Set(k?[...k.rows,k.grand]:[]),R=m-(k?.grand?1:0),N={esc:e,isNum:u,str:i},D=function(t){const n=[],o={};return t.forEach(t=>{null==o[t.text]&&(o[t.text]=n.length+1,n.push(t.text))}),{order:n,idx:o}}(A),q=((t,n)=>(o,e)=>{const s=new Set;for(const l of t){const t=l.location;t.type===o&&("title"===o?t.group===e:"column_labels"===o?t.columns.includes(e):"column_spanners"===o?t.spanners.includes(e):"row_groups"===o&&("all"===t.match||"exact"===t.match&&t.values.includes(e)||"starts_with"===t.match&&e.startsWith(t.value)))&&s.add(n[l.text])}return[...s].sort((t,n)=>t-n)})(A,D.idx),F=M.length,W=w.length+F,B=t=>r(n.html_cols,t),C=[`<table class="lt-table"${x?` style="width:${x}"`:""}>`],z=t.LT?.plugins?.interactive&&n.interactive?.pager,P=!n._viewRows&&Array.isArray(z)&&z[0]?z[0]:0,I=(t,n)=>{const o=q(t,n);return o.length?a(o):""},K=(t,n)=>g[t]?.[n-1]??"",G=(t,n)=>n?` ${t}="${n}"`:"",J=w.map((t,n)=>((0===n&&S.length?"lt-indent ":"")+({right:"al-r",center:"al-c"}[b[n]]||"")).trimEnd()),Q=(t,n,o)=>{for(let e=1;e<=m;e++)if(!t||t.includes(e))for(const t of n||w){const n=w.indexOf(t);n>=0&&o(`${e},${n}`,t,e)}},U={},V={},X={},Y=(t,n,o,e)=>{t[n]=t[n]?t[n]+e+o:o};for(const t of j){const n=t.test&&c(t.test),o=t.rows&&!t.columns&&!n;if(o&&t.css)for(const n of t.rows)Y(X,n,t.css,";");Q(t.rows,t.columns?[].concat(t.columns):null,(e,s,l)=>{n&&!n(f[s][l-1])||(t.css&&!o&&Y(U,e,t.css,";"),t.class&&Y(V,e,t.class," "))})}const Z=(t,n)=>parseInt(t.slice(n,n+2),16),tt=t=>(t/=255)<=.04045?t/12.92:((t+.055)/1.055)**2.4,nt=t=>.2126*tt(t[0])+.7152*tt(t[1])+.0722*tt(t[2]);for(const t of(n.ops||[]).filter(t=>"color"===t.type))for(const n of[].concat(t.columns)){const o=(f[n]||[]).filter((t,n)=>u(t)&&!H.has(n+1)),e=t.palette,[s,l]=t.domain||[o.reduce((t,n)=>Math.min(t,n),1/0),o.reduce((t,n)=>Math.max(t,n),-1/0)];Q(null,[n],(n,o,r)=>{const c=f[o][r-1];if(!u(c)||H.has(r))return;const a=(e.length-1)*(l>s?Math.min(1,Math.max(0,(c-s)/(l-s))):0),i=Math.min(Math.floor(a),e.length-2),p=a-i,h=[1,3,5].map(t=>Math.round(Z(e[i],t)*(1-p)+Z(e[i+1],t)*p)),d=!1===t.contrast?"":";color:"+(nt(h)<.179?"#fff":"#000");Y(U,n,`background:rgb(${h})${d}`,";")})}_&&_.some(t=>t)&&(C.push("<colgroup>"),F&&C.push("<col>".repeat(F)),_.forEach(t=>C.push(`<col${G("style",t?`width:${t}`:"")}>`)),C.push("</colgroup>"));const ot=[["title","lt-title"],["subtitle","lt-subtitle"]].filter(([t])=>null!=O[t]&&""!==O[t]).map(([t,n])=>`<div class="${n}">${s(O[t])}${I("title",t)}</div>`);if(ot.length&&C.push('<caption class="lt-caption">',...ot,"</caption>"),C.push("<thead>"),E.length){const t='<th class="lt-spanner-empty"></th>';C.push('<tr class="lt-spanner-row">'),C.push(t.repeat(F));for(let n=0;n<w.length;){const o=E.find(t=>t.columns[0]===w[n]);o?(C.push(`<th colspan="${o.columns.length}" scope="colgroup" class="lt-spanner">${s(o.label)}${I("column_spanners",o.label)}</th>`),n+=o.columns.length):(C.push(t),n++)}C.push("</tr>")}C.push("<tr>");for(const t of M)C.push(`<th scope="col" class="lt-row-group">${s(t.label)}</th>`);w.forEach((t,o)=>C.push(`<th scope="col"${G("class",J[o])}${y[o]!==t?` title="${e(t)}"`:""}>${s(y[o])}${I("column_labels",t)}${n.types?`<br><span class="lt-type">${e(n.types[t])}</span>`:""}</th>`)),C.push("</tr></thead>");const et={};for(const t of A){if("body"!==t.location.type)continue;const n=D.idx[t.text];Q(t.location.rows,t.location.columns||[],t=>{const o=et[t]||=[];o.includes(n)||o.push(n)})}const st=(t,n)=>{C.push(`<tr${G("class",H.has(t)&&"lt-summary")}${G("style",X[t])}>`);for(let o=0;o<M.length;o++){const e=M[o];let s=n?n[o]:null;if(!n){const n=e.spans[t-1],o=(e.spans[t-2]||0)-1;s=n>0?{label:!0,open:n>1}:o>0?{fill:o}:null}s&&(s.label?C.push(`<th scope="row" class="lt-row-group${s.open?" lt-row-open":""}">${l(B(e.col),K(e.col,t))}${I("row_groups",i(f[e.col][t-1]))}</th>`):C.push(`<th class="lt-row-group"${G("rowspan",s.fill>1?s.fill:0)}></th>`))}const o=v[t-1]||0;for(let n=0;n<w.length;n++){const s=`${t},${n}`,r=w[n],c=et[s],u=V[s],p=[J[n],u].filter(Boolean).join(" ");let h=U[s]||"";0===n&&o&&(h=(h?h+";":"")+`padding-left:${o+1}em`);const d=L[r];if(d){const n=[p,d.rnd.cellClass?.(d.cfg)||""].filter(Boolean).join(" ");C.push(`<td${G("class",n)}${G("style",h)}>${d.rnd.cell(d.cfg,f,t,N)}${c?a(c.sort((t,n)=>t-n)):""}</td>`);continue}const m=i(f[r][t-1]),b=g[r][t-1],$=m!==b?` title="${e(m)}"`:"";C.push(`<td${G("class",p)}${G("style",h)}${$}>${l(B(r),b)}${c?a(c.sort((t,n)=>t-n)):""}</td>`)}C.push("</tr>")},lt=(t,n)=>`<tr class="lt-row-group"><th colspan="${W}" scope="colgroup">${l(n,t)}${I("row_groups",t)}</th></tr>`;if(C.push("<tbody>"),n._viewRows){const t=M.length?(t=>{const n=t.map(()=>[]);for(let o=0;o<M.length;o++){const e=t=>M.slice(0,o+1).map(n=>i(f[n.col][t-1])).join("\0");for(let s=0;s<t.length;){let l=s+1;const r=e(t[s]);for(;l<t.length&&e(t[l])===r;)l++;const c=l-s;n[s][o]={label:!0,open:c>1},c>1&&(n[s+1][o]={fill:c-1}),s=l}}return n})(n._viewRows.filter(t=>"number"==typeof t)):null;let o=0;for(const e of n._viewRows)e&&"object"==typeof e?C.push(lt(e.label,e.raw)):st(e,t?t[o++]:null)}else if(S.length){const t={};let n=0;for(const o of S){if(P&&n>=P)break;C.push(lt(o.label,o.raw));for(const e of o.rows)if(t[e]=1,st(e),P&&++n>=P)break}for(let o=1;o<=R&&(!P||n<P);o++)t[o]||(st(o),n++)}else{const t=P?Math.min(R,P):R;for(let n=1;n<=t;n++)st(n)}C.push("</tbody>");const rt=w.map(t=>L[t]&&L[t].rnd.foot?.(L[t].cfg,N)||""),ct=rt.some(t=>t);if(D.order.length||T.length||ct||k?.grand){const t=(t,n)=>`<tr class="${t}"><td colspan="${W}">${n}</td></tr>`;C.push('<tfoot class="lt-footer">'),k?.grand&&st(k.grand,M.map(()=>({fill:1}))),ct&&(C.push('<tr class="lt-plot-foot">'),C.push("<td></td>".repeat(F)),w.forEach((t,n)=>{const o=L[t],e=rt[n]&&o&&o.rnd.cellClass?.(o.cfg)||"",s=[J[n],e].filter(Boolean).join(" ");C.push(`<td${G("class",s)}>${rt[n]}</td>`)}),C.push("</tr>")),D.order.forEach((n,o)=>C.push(t("lt-footnote",`${a(o+1)} ${s(n)}`)));for(const n of T)C.push(t("lt-source-note",s(n)));C.push("</tfoot>")}C.push("</table>"),n._cols=w,n._display=g,n._tbl={labels:y,align:b,spanners:E,header:O,notes:T},n._groups=S.length?S:null,n._sum=k||null,n._indent=v.some(t=>t)?v:null,n._rowspan=M.length?M.map(t=>t.col):null;const at=n.wrap||{},it=["lt-wrap"].concat(at.class||[]).join(" "),ut=Object.keys(at).filter(t=>"class"!==t).map(t=>G(t,e(at[t]))).join(""),ft=n.rules?`<style>@scope{:scope{${[].concat(n.rules).join("")}}}</style>`:"";return`<div${G("class",it)}${ut}>${C.join("")}${ft}</div>`}const _=t.LT?.plugins||{},x=t.LT?.onMount||[],v=(t,n)=>{t._ltSpec=n;const o=t.tHead&&[...t.tHead.rows].pop(),e=(n._rowspan||[]).length;if(o){const s=t._ltHead={};(n._cols||[]).forEach((t,n)=>s[t]=o.cells[e+n])}return(t=>{const n=(t,n)=>{t.altKey&&n.classList.toggle("lt-raw")};t.onclick=o=>{1===o.detail&&n(o,t)},t.ondblclick=o=>{n(o,t.ownerDocument.documentElement)}})(t),x.forEach(o=>o(t,n)),t},S=t.LT?.d||{},M=(t,o)=>{o.data_key&&(o.data={...S[o.data_key]}),t.insertAdjacentHTML("afterend",y(o)),v(n(t.nextElementSibling,"table"),o)},j={push:t=>M(t.s,t.d)};(t.LT?.q||[]).forEach(j.push),t.LT={build:t=>M(document.currentScript,t),render:(t,o)=>(t.innerHTML=y(o),v(n(t,"table"),o)),refresh:t=>{const o=t?._ltSpec,e=t?.closest(".lt-wrap");if(!o||!e)return;e.insertAdjacentHTML("afterend",y(o));const s=e.nextElementSibling;return e.remove(),v(n(s,"table"),o)},buildHtml:y,plugins:_,onMount:x,cells:o,q:j,d:S,$:n,$$:(t,n)=>t.querySelectorAll(n),on:(t,n,o,e)=>t.addEventListener(n,o,e),off:(t,n,o)=>t.removeEventListener(n,o),numCol:p,dateFmt:b,asFn:c}})(window);



# Example 5 ----------------------------------
# Cohen's d as an effect size, which comes with an interval and no p-value
trial |>
  tbl_summary(
    by = trt,
    include = c(age, marker),
    statistic = all_continuous() ~ "{mean} ({sd})",
    missing = "no"
  ) |>
  add_difference(test = all_continuous() ~ "cohens_d") |>
  modify_header(estimate = "**Cohen's d**")


.lt-wrap{margin:1em auto;overflow-x:auto}.lt-table{--bg:4px solid transparent;--bd:1.5px solid #888;& th,& td{padding:5px}border-collapse:separate;caption-side:top;border-spacing:0;border-top:var(--bd);border-bottom:var(--bd);margin:auto;& caption{text-align:center;border-top:var(--bd);padding:.5em;& .lt-title{font-size:1.2em}& .lt-subtitle{font-size:.9em}}& th{font-weight:400}& tbody{& :not(:last-child) :is(td,th){border-bottom:1px solid #ddd}& .lt-row-group :is(td,th){border-bottom:1.5px solid #ddd}& .lt-row-group{text-align:left;&.lt-row-open{border-bottom-color:#0000}}& tr:not(:has(~tr th.lt-row-group)) th.lt-row-group{border-bottom:none}}& thead th{border-bottom:1px solid #888;&:not(:first-child){border-left:var(--bg)}&:not(:last-child){border-right:var(--bg)}}& thead{z-index:2;background:canvas;position:sticky;top:0}& .lt-type{opacity:.6;font-size:.8em}& .lt-indent{padding-left:1em}& .lt-spanner-row{& .lt-spanner{text-align:center;border-bottom:1px solid #bbb}& .lt-spanner-empty{border-bottom:none}}& .lt-summary{font-weight:700}& .lt-footer{& .lt-summary :is(td,th){border-top:1px solid #888}& .lt-footnote:not(.lt-footnote+*) td{border-top:1px solid #aaa}& .lt-source-note:first-child td{border-top:1px dashed #aaa}& .lt-source-note{font-style:italic}}& .lt-footnote,& .lt-source-note,& .lti-pager-row{font-size:.85em}& .al-r{text-align:right}& .al-c{text-align:center}& .lt-fnref{color:#06c;&:before{content:" ["}&:after{content:"]"}}}.lt-raw [title]:after{content:" (" attr(title) ")";background:#ffffe0;font-size:.85em}

((window.LT=window.LT||{}).q=window.LT.q||[]).push({s:document.currentScript,d:
{
  "data": {
    "label": ["Age", "Marker Level (ng/mL)"],
    "stat_1": ["59 (11)", "1.06 (1.07)"],
    "stat_2": ["62 (12)", "0.96 (0.93)"],
    "estimate": ["-0.30", "0.10"],
    "conf.low": ["-0.58, -0.01", "-0.19, 0.38"]
  },
  "ops": [
    {
      "type": "label",
      "labels": {
        "label": ["<strong>Characteristic</strong>"],
        "stat_1": ["<strong>Drug A</strong><br>N = 95"],
        "stat_2": ["<strong>Drug B</strong><br>N = 105"],
        "estimate": ["<strong>Cohen's d</strong>"],
        "conf.low": ["<strong>95% CI</strong>"]
      }
    },
    {
      "type": "align",
      "columns": ["label"],
      "align": "left"
    },
    {
      "type": "align",
      "columns": ["stat_1", "stat_2", "estimate", "conf.low"],
      "align": "center"
    }
  ],
  "auto_format": false,
  "auto_label": false,
  "footnotes": [
    {
      "text": ["Mean (SD)"],
      "location": {
        "type": "column_labels",
        "columns": ["stat_1", "stat_2"]
      }
    },
    {
      "text": ["Cohen's D"],
      "location": {
        "type": "column_labels",
        "columns": ["estimate", "conf.low"]
      }
    }
  ],
  "notes": [
    ["Abbreviation: CI = Confidence Interval"]
  ]
}
})
(t=>{"use strict";if(t.LT?.buildHtml)return;const n=(t,n)=>t.querySelector(n),o=t.LT?.cells||{},e=t=>String(t).replace(/&/g,"&amp;").replace(/[<]/g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"),s=t=>Array.isArray(t)?String(t[0]??""):e(t),l=(t,n)=>t?String(n??""):e(n),r=(t,n)=>!0===t||Array.isArray(t)&&t.includes(n),c=t=>"string"==typeof t?new Function(`return (${t})`)():t,a=t=>`<sup class="lt-fnref">${[].concat(t)}</sup>`,i=t=>t===1/0?"∞":t===-1/0?"-∞":String(t??""),u=t=>"number"==typeof t&&isFinite(t),f=t=>u(t)||Math.abs(t)===1/0,p=t=>t?.length&&"number"==typeof t.find(t=>null!=t),h=t=>(t.columns||Object.keys(t.data||{})).filter(n=>n in(t.data||{})),d=(t,n)=>{let o=n;for(const e of t)"label"===e.type&&null!=e.labels?.[n]&&(o=e.labels[n]);return o};function g(t,n,o,e){if(t===1/0)return"∞";if(t===-1/0)return"−∞";if(!u(t))return null;let s=null!=e?function(t){if(!/e/i.test(t))return t;const[,n,o,e="",s]=t.match(/^(-?)(\d+)(?:\.(\d+))?e([+-]?\d+)$/i),l=+s,r=o+e,c=o.length+l;let a;return a=c<=0?`0.${"0".repeat(-c)}${r}`:c>=r.length?r+"0".repeat(c-r.length):`${r.slice(0,c)}.${r.slice(c)}`,n+a}(t.toPrecision(e)):null!=n?t.toFixed(n):String(t);if(/^-0(\.0+)?$/.test(s)&&(s=s.slice(1)),o){const t=s.split(".");t[0]=t[0].replace(/\B(?=(\d{3})+(?!\d))/g,o),s=t.join(".")}return"-"===s[0]&&(s=`−${s.slice(1)}`),null!=n||o||null!=e?s:null}function m(t,n){if(!n)return t.filter(t=>""!==t).join(" ");let o=n,e="";for(;o;){const n=o.match(/<<(.*?)>>/);if(!n){e+=w(o,t);break}n.index>0&&(e+=w(o.slice(0,n.index),t));const s=n[1],l=[...s.matchAll(/\{(\d+)\}/g)].map(t=>+t[1]);l.length&&!l.every(n=>""!==t[n-1])||(e+=w(s,t)),o=o.slice(n.index+n[0].length)}return e}function w(t,n){return n.forEach((n,o)=>t=t.split(`{${o+1}}`).join(n)),t}const b=t=>{const n=t?.filter(t=>null!=t&&!isNaN(t));return n?.length&&n.every(t=>t instanceof Date)?t=>isNaN(t)?"":t.toLocaleString("sv"):null};function $(t){const n=t.data||{},o=t.ops||[],e=h(t),s=e.length?n[e[0]].length:0,l={};for(const t of e)l[t]=n[t].map(i);!function(t,n,o){if(!1===t.auto_format)return;const e=t.data||{},s=t.ops||[],l=h(t);for(const t of l){const o=b(e[t]);o&&e[t].forEach((e,s)=>{null!=e&&(n[t][s]=o(e))})}const r=new Set;for(const t of s)if("fmt_number"===t.type)for(const n of t.columns||l)r.add(n);for(const t of l){if(r.has(t))continue;const l=e[t];if(!p(l))continue;const c=d(s,t),a=/%|[ _](pct|percent)$/i.test(c);if(/year/i.test(c)&&l.every(t=>null==t||/^\d{4}$/.test(String(t))))continue;let i=0,h=0;for(const t of l){if(!u(t))continue;const n=Math.abs(a?100*t:t),o=n<1?0:Math.floor(Math.log10(n))+1;o>i&&(i=o);const e=String(t).match(/\.(\d+)/);if(!e)continue;const s=e[1].replace(/0+$/,"").length-(a?2:0);s>h&&(h=s)}h=Math.min(h,Math.max(4-i,0));for(let e=0;e<o;e++){const o=l[e];if(!f(o))continue;const s=g(a?100*o:o,h," ");null!=s&&(n[t][e]=s+(a?"%":""))}}}(t,l,s);const r=(t,o)=>{for(const e of t)if(n[e])for(let t=0;t<s;t++)o(e,t,n[e][t])};for(const t of o){const n=t.columns||e;switch(t.type){case"fmt_number":{const o=t.transform&&c(t.transform);r(n,(n,e,s)=>{if(!f(s))return;const r=!0===t.percent?+(100*s).toPrecision(15):s,c=t.percent?"%":"",a=g(r,t.decimals,t.big_mark??"",t.sig_digits),i=t.prefix||"",u=(t.suffix||"")+c,p=null!=a?i+a+u:i||u?i+String(r)+u:null;if(null!=p){const t=o?o(s,p):p;null!=t&&(l[n][e]=String(t))}});break}case"fmt_date":r(n,(n,o,e)=>{if(null==e)return;const s=e instanceof Date?e:new Date(/^\d{4}-\d\d-\d\d$/.test(e)?e+"T00:00":e);isNaN(s)||(l[n][o]=t.method?s[t.method]():t.options?s.toLocaleDateString(t.locale,t.options):s.toLocaleDateString(t.locale))});break;case"sub":r(n,(n,o,e)=>{null!=t.small&&u(e)&&0!==e&&Math.abs(e)<t.small?l[n][o]=t.small_text??`<${t.small}`:null!=t.zero&&0===e?l[n][o]=t.zero:null!=t.missing&&null==e&&(l[n][o]=t.missing)});break;case"merge":{const n=t.columns;if(!n||n.length<2)break;const o=n[0];for(let e=0;e<s;e++){const s=n.map(t=>l[t]?.[e]??"");l[o][e]=m(s,t.pattern)}break}}}const a=void 0===t.missing?"—":t.missing;if(a)for(const t of e)for(let o=0;o<s;o++)null==n[t][o]&&""===l[t][o]&&(l[t][o]=a);return{display:l,nRow:s}}function y(n){!function(t){if(!1===t.sort||!t.row_group)return;const n=t.data||{},o=[].concat(t.row_group),e=h(t),s=e.length?n[e[0]].length:0;if(!s)return;const l=Array.from({length:s},(t,n)=>n),r=(t.ops||[]).find(t=>"summary"===t.type),c=new Array(s).fill(0);for(const t of r?.rows||[])c[t-1]=1;r?.grand&&(c[r.grand-1]=2),l.sort((t,e)=>{for(const s of o){const o=n[s]?.[t],l=n[s]?.[e];if(o!=l){if(null==o)return 1;if(null==l)return-1;if(o<l)return-1;if(o>l)return 1}}return c[t]-c[e]});for(const t of e)n[t]=l.map(o=>n[t][o]);const a=new Array(s);for(let t=0;t<s;t++)a[l[t]]=t+1;for(const n of t.ops||[])n.rows&&(n.rows=n.rows.map(t=>a[t-1])),n.grand&&(n.grand=a[n.grand-1])}(n),function(t){const n=t.data||(t.data={}),o=n[h(t)[0]]?.length||0;for(const e of t.ops||[])"add_col"===e.type&&e.column&&!(e.column in n)&&(n[e.column]=new Array(o).fill(e.value??""),t.columns&&!t.columns.includes(e.column)&&(t.columns=[...t.columns,e.column]))}(n);const f=n.data||{},{display:g,nRow:m}=$(n),{visible:w,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:S,rowSpans:M,styles:j,spanners:E,cellMap:L,sum:k,footnotes:A,notes:T,header:O}=function(t){const n=t.data||{},e=t.ops||[],s=h(t),l=e.find(t=>"summary"===t.type),c=(s.length?n[s[0]].length:0)-(l?.grand?1:0),a=(t,n)=>{for(const o of e)o.type===t&&n(o)};let u="string"==typeof t.row_group;const f=Array.isArray(t.row_group)?t.row_group:t.row_group?[t.row_group]:[];u||1!==f.length||!1===t.auto_sep||p(n[f[0]])||!n[f[0]]?.some(t=>(t+"").length>20)||(u=!0);const g=new Set;for(const t of f)g.add(t);a("merge",t=>{!1!==t.hide&&t.columns&&t.columns.slice(1).forEach(t=>g.add(t))}),a("hide",t=>(t.columns||[]).forEach(t=>g.add(t)));let m=s.filter(t=>!g.has(t));a("move",t=>{const n=(t.columns||[]).filter(t=>m.includes(t));if(!n.length)return;const o=m.filter(t=>!n.includes(t));if(null==t.after)m=[...n,...o];else{const e=o.indexOf(t.after);e>=0&&(m=[...o.slice(0,e+1),...n,...o.slice(e+1)])}});const w=(t,n,o)=>{const e=m.indexOf(n);e>=0&&(t[e]=o)},b=m.map(t=>p(n[t])?"right":"left");a("align",t=>{for(const n of t.columns||[])w(b,n,t.align)});const $=n=>!1===t.auto_label?n:n.replace(/[._]/g," "),y=m.map($);let _,x;a("label",t=>{for(const[n,o]of Object.entries(t.labels||{}))w(y,n,o)}),a("width",t=>{if(t.table&&(x=t.table),t.widths){_||(_=m.map(()=>""));for(const[n,o]of Object.entries(t.widths))w(_,n,o)}});const v=new Array(c).fill(0);a("indent",t=>{if(t.rows)for(const n of t.rows)v[n-1]=t.level??1});const S=t=>{const n=[];for(let o=0;o<c;){const e=i(t[o]),s=[o+1];for(;++o<c&&i(t[o])===e;)s.push(o+1);n.push({label:e,rows:s})}return n};let M=[];if(u&&f.length&&n[f[0]]){const o=r(t.html_cols,f[0]);M.push(...S(n[f[0]]).map(t=>({...t,raw:o})))}a("row_group",t=>M.push({label:t.label,rows:t.rows})),a("group_order",t=>{if(!M.length)return;const n=[],o=[];for(const o of t.order||[]){const t=M.find(t=>t.label===o);t&&n.push(t)}for(const t of M)n.includes(t)||o.push(t);M=[...n,...o]});const j=[];if(!u&&f.length)for(const t of f){const o=new Array(c).fill(0);for(const e of S(n[t]||[]))o[e.rows[0]-1]=e.rows.length;j.push({col:t,label:d(e,t),spans:o})}const E=e.filter(t=>"style"===t.type);let L=(t.spanners||[]).map(t=>{const n=t.columns.slice().sort((t,n)=>m.indexOf(t)-m.indexOf(n));return{...t,columns:n}});if(t.auto_span){const n="string"==typeof t.auto_span?new RegExp(t.auto_span):/[._]/;L=[...L];for(let t=0;t<m.length;){const o=m[t].match(n);if(!o){t++;continue}const e=m[t].slice(0,o.index);let s=t+1;for(;s<m.length;){const t=m[s].match(n);if(!t||m[s].slice(0,t.index)!==e)break;s++}if(s-t>=2){L.push({label:e,columns:m.slice(t,s)});for(let o=t;o<s;o++){const t=m[o].match(n);t&&(y[o]=$(m[o].slice(t.index+t[0].length)))}}t=s}}const k={};for(const t of e){const n=o[t.type];if(!n)continue;const e=n.resolve(t)||{};for(const t of Object.keys(e))k[t]={rnd:n,cfg:e[t]}}return{visible:m,align:b,colLabels:y,colWidths:_,tableWidth:x,indent:v,groups:M,rowSpans:j,styles:E,spanners:L,cellMap:k,sum:l&&{by:l.by,rows:l.rows||[],grand:l.grand},footnotes:t.footnotes||[],notes:t.notes||[],header:t.header||{},nRow:c}}(n),H=new Set(k?[...k.rows,k.grand]:[]),R=m-(k?.grand?1:0),N={esc:e,isNum:u,str:i},D=function(t){const n=[],o={};return t.forEach(t=>{null==o[t.text]&&(o[t.text]=n.length+1,n.push(t.text))}),{order:n,idx:o}}(A),q=((t,n)=>(o,e)=>{const s=new Set;for(const l of t){const t=l.location;t.type===o&&("title"===o?t.group===e:"column_labels"===o?t.columns.includes(e):"column_spanners"===o?t.spanners.includes(e):"row_groups"===o&&("all"===t.match||"exact"===t.match&&t.values.includes(e)||"starts_with"===t.match&&e.startsWith(t.value)))&&s.add(n[l.text])}return[...s].sort((t,n)=>t-n)})(A,D.idx),F=M.length,W=w.length+F,B=t=>r(n.html_cols,t),C=[`<table class="lt-table"${x?` style="width:${x}"`:""}>`],z=t.LT?.plugins?.interactive&&n.interactive?.pager,P=!n._viewRows&&Array.isArray(z)&&z[0]?z[0]:0,I=(t,n)=>{const o=q(t,n);return o.length?a(o):""},K=(t,n)=>g[t]?.[n-1]??"",G=(t,n)=>n?` ${t}="${n}"`:"",J=w.map((t,n)=>((0===n&&S.length?"lt-indent ":"")+({right:"al-r",center:"al-c"}[b[n]]||"")).trimEnd()),Q=(t,n,o)=>{for(let e=1;e<=m;e++)if(!t||t.includes(e))for(const t of n||w){const n=w.indexOf(t);n>=0&&o(`${e},${n}`,t,e)}},U={},V={},X={},Y=(t,n,o,e)=>{t[n]=t[n]?t[n]+e+o:o};for(const t of j){const n=t.test&&c(t.test),o=t.rows&&!t.columns&&!n;if(o&&t.css)for(const n of t.rows)Y(X,n,t.css,";");Q(t.rows,t.columns?[].concat(t.columns):null,(e,s,l)=>{n&&!n(f[s][l-1])||(t.css&&!o&&Y(U,e,t.css,";"),t.class&&Y(V,e,t.class," "))})}const Z=(t,n)=>parseInt(t.slice(n,n+2),16),tt=t=>(t/=255)<=.04045?t/12.92:((t+.055)/1.055)**2.4,nt=t=>.2126*tt(t[0])+.7152*tt(t[1])+.0722*tt(t[2]);for(const t of(n.ops||[]).filter(t=>"color"===t.type))for(const n of[].concat(t.columns)){const o=(f[n]||[]).filter((t,n)=>u(t)&&!H.has(n+1)),e=t.palette,[s,l]=t.domain||[o.reduce((t,n)=>Math.min(t,n),1/0),o.reduce((t,n)=>Math.max(t,n),-1/0)];Q(null,[n],(n,o,r)=>{const c=f[o][r-1];if(!u(c)||H.has(r))return;const a=(e.length-1)*(l>s?Math.min(1,Math.max(0,(c-s)/(l-s))):0),i=Math.min(Math.floor(a),e.length-2),p=a-i,h=[1,3,5].map(t=>Math.round(Z(e[i],t)*(1-p)+Z(e[i+1],t)*p)),d=!1===t.contrast?"":";color:"+(nt(h)<.179?"#fff":"#000");Y(U,n,`background:rgb(${h})${d}`,";")})}_&&_.some(t=>t)&&(C.push("<colgroup>"),F&&C.push("<col>".repeat(F)),_.forEach(t=>C.push(`<col${G("style",t?`width:${t}`:"")}>`)),C.push("</colgroup>"));const ot=[["title","lt-title"],["subtitle","lt-subtitle"]].filter(([t])=>null!=O[t]&&""!==O[t]).map(([t,n])=>`<div class="${n}">${s(O[t])}${I("title",t)}</div>`);if(ot.length&&C.push('<caption class="lt-caption">',...ot,"</caption>"),C.push("<thead>"),E.length){const t='<th class="lt-spanner-empty"></th>';C.push('<tr class="lt-spanner-row">'),C.push(t.repeat(F));for(let n=0;n<w.length;){const o=E.find(t=>t.columns[0]===w[n]);o?(C.push(`<th colspan="${o.columns.length}" scope="colgroup" class="lt-spanner">${s(o.label)}${I("column_spanners",o.label)}</th>`),n+=o.columns.length):(C.push(t),n++)}C.push("</tr>")}C.push("<tr>");for(const t of M)C.push(`<th scope="col" class="lt-row-group">${s(t.label)}</th>`);w.forEach((t,o)=>C.push(`<th scope="col"${G("class",J[o])}${y[o]!==t?` title="${e(t)}"`:""}>${s(y[o])}${I("column_labels",t)}${n.types?`<br><span class="lt-type">${e(n.types[t])}</span>`:""}</th>`)),C.push("</tr></thead>");const et={};for(const t of A){if("body"!==t.location.type)continue;const n=D.idx[t.text];Q(t.location.rows,t.location.columns||[],t=>{const o=et[t]||=[];o.includes(n)||o.push(n)})}const st=(t,n)=>{C.push(`<tr${G("class",H.has(t)&&"lt-summary")}${G("style",X[t])}>`);for(let o=0;o<M.length;o++){const e=M[o];let s=n?n[o]:null;if(!n){const n=e.spans[t-1],o=(e.spans[t-2]||0)-1;s=n>0?{label:!0,open:n>1}:o>0?{fill:o}:null}s&&(s.label?C.push(`<th scope="row" class="lt-row-group${s.open?" lt-row-open":""}">${l(B(e.col),K(e.col,t))}${I("row_groups",i(f[e.col][t-1]))}</th>`):C.push(`<th class="lt-row-group"${G("rowspan",s.fill>1?s.fill:0)}></th>`))}const o=v[t-1]||0;for(let n=0;n<w.length;n++){const s=`${t},${n}`,r=w[n],c=et[s],u=V[s],p=[J[n],u].filter(Boolean).join(" ");let h=U[s]||"";0===n&&o&&(h=(h?h+";":"")+`padding-left:${o+1}em`);const d=L[r];if(d){const n=[p,d.rnd.cellClass?.(d.cfg)||""].filter(Boolean).join(" ");C.push(`<td${G("class",n)}${G("style",h)}>${d.rnd.cell(d.cfg,f,t,N)}${c?a(c.sort((t,n)=>t-n)):""}</td>`);continue}const m=i(f[r][t-1]),b=g[r][t-1],$=m!==b?` title="${e(m)}"`:"";C.push(`<td${G("class",p)}${G("style",h)}${$}>${l(B(r),b)}${c?a(c.sort((t,n)=>t-n)):""}</td>`)}C.push("</tr>")},lt=(t,n)=>`<tr class="lt-row-group"><th colspan="${W}" scope="colgroup">${l(n,t)}${I("row_groups",t)}</th></tr>`;if(C.push("<tbody>"),n._viewRows){const t=M.length?(t=>{const n=t.map(()=>[]);for(let o=0;o<M.length;o++){const e=t=>M.slice(0,o+1).map(n=>i(f[n.col][t-1])).join("\0");for(let s=0;s<t.length;){let l=s+1;const r=e(t[s]);for(;l<t.length&&e(t[l])===r;)l++;const c=l-s;n[s][o]={label:!0,open:c>1},c>1&&(n[s+1][o]={fill:c-1}),s=l}}return n})(n._viewRows.filter(t=>"number"==typeof t)):null;let o=0;for(const e of n._viewRows)e&&"object"==typeof e?C.push(lt(e.label,e.raw)):st(e,t?t[o++]:null)}else if(S.length){const t={};let n=0;for(const o of S){if(P&&n>=P)break;C.push(lt(o.label,o.raw));for(const e of o.rows)if(t[e]=1,st(e),P&&++n>=P)break}for(let o=1;o<=R&&(!P||n<P);o++)t[o]||(st(o),n++)}else{const t=P?Math.min(R,P):R;for(let n=1;n<=t;n++)st(n)}C.push("</tbody>");const rt=w.map(t=>L[t]&&L[t].rnd.foot?.(L[t].cfg,N)||""),ct=rt.some(t=>t);if(D.order.length||T.length||ct||k?.grand){const t=(t,n)=>`<tr class="${t}"><td colspan="${W}">${n}</td></tr>`;C.push('<tfoot class="lt-footer">'),k?.grand&&st(k.grand,M.map(()=>({fill:1}))),ct&&(C.push('<tr class="lt-plot-foot">'),C.push("<td></td>".repeat(F)),w.forEach((t,n)=>{const o=L[t],e=rt[n]&&o&&o.rnd.cellClass?.(o.cfg)||"",s=[J[n],e].filter(Boolean).join(" ");C.push(`<td${G("class",s)}>${rt[n]}</td>`)}),C.push("</tr>")),D.order.forEach((n,o)=>C.push(t("lt-footnote",`${a(o+1)} ${s(n)}`)));for(const n of T)C.push(t("lt-source-note",s(n)));C.push("</tfoot>")}C.push("</table>"),n._cols=w,n._display=g,n._tbl={labels:y,align:b,spanners:E,header:O,notes:T},n._groups=S.length?S:null,n._sum=k||null,n._indent=v.some(t=>t)?v:null,n._rowspan=M.length?M.map(t=>t.col):null;const at=n.wrap||{},it=["lt-wrap"].concat(at.class||[]).join(" "),ut=Object.keys(at).filter(t=>"class"!==t).map(t=>G(t,e(at[t]))).join(""),ft=n.rules?`<style>@scope{:scope{${[].concat(n.rules).join("")}}}</style>`:"";return`<div${G("class",it)}${ut}>${C.join("")}${ft}</div>`}const _=t.LT?.plugins||{},x=t.LT?.onMount||[],v=(t,n)=>{t._ltSpec=n;const o=t.tHead&&[...t.tHead.rows].pop(),e=(n._rowspan||[]).length;if(o){const s=t._ltHead={};(n._cols||[]).forEach((t,n)=>s[t]=o.cells[e+n])}return(t=>{const n=(t,n)=>{t.altKey&&n.classList.toggle("lt-raw")};t.onclick=o=>{1===o.detail&&n(o,t)},t.ondblclick=o=>{n(o,t.ownerDocument.documentElement)}})(t),x.forEach(o=>o(t,n)),t},S=t.LT?.d||{},M=(t,o)=>{o.data_key&&(o.data={...S[o.data_key]}),t.insertAdjacentHTML("afterend",y(o)),v(n(t.nextElementSibling,"table"),o)},j={push:t=>M(t.s,t.d)};(t.LT?.q||[]).forEach(j.push),t.LT={build:t=>M(document.currentScript,t),render:(t,o)=>(t.innerHTML=y(o),v(n(t,"table"),o)),refresh:t=>{const o=t?._ltSpec,e=t?.closest(".lt-wrap");if(!o||!e)return;e.insertAdjacentHTML("afterend",y(o));const s=e.nextElementSibling;return e.remove(),v(n(s,"table"),o)},buildHtml:y,plugins:_,onMount:x,cells:o,q:j,d:S,$:n,$$:(t,n)=>t.querySelectorAll(n),on:(t,n,o,e)=>t.addEventListener(n,o,e),off:(t,n,o)=>t.removeEventListener(n,o),numCol:p,dateFmt:b,asFn:c}})(window);
```
