# 0007. Markdown in headers, captions and notes: a fixed subset

Date: 2026-08-21

## Context

gtsummary header labels are markdown strings such as `"**Characteristic**"` and `"**{level}**  \nN = {n}"`, interpreted by `gt::md()` with a full CommonMark parser. `lt` takes either escaped text or raw HTML (`I()`), and we do not want a markdown dependency.

## Decision

`md_to_html()` escapes `&`, `<`, `>` and `"` first and then converts exactly three constructs: `**bold**`, `_italic_` or `*italic*`, and line breaks (including the two-space `"  \n"` idiom) to `<br>`. The result is wrapped in `I()` for lt. `text_interpret = "html"` skips the conversion and passes the string through as raw HTML; `text_interpret = "none"` shows the string verbatim (escaped).

Body cells are never interpreted as markdown, which matches gtsummary.

## Consequences

- Every gtsummary default header renders correctly.
- Links, code spans, lists and other markdown are not interpreted; users who need them pass HTML with `text_interpret = "html"`. This is documented in `?modify_header`.
