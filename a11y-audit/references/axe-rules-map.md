# axe-core Rules → WCAG Criteria → Fixes

The rules you'll actually see in an axe report, grouped by what they mean.

Severity legend: **critical** blocks users, **serious** degrades access, **moderate/minor** polish.

---

## Names, roles, values

| axe rule | WCAG | Severity | Fix |
|---|---|---|---|
| `button-name` | 4.1.2, 1.1.1, 2.5.3 | critical | Add text inside, `aria-label`, or `aria-labelledby` |
| `link-name` | 4.1.2, 2.4.4, 1.1.1 | critical | Descriptive text or `aria-label`; never rely on icon alone |
| `input-button-name` | 4.1.2 | critical | `<input type="button" aria-label="Search">` or use `<button>` |
| `input-image-alt` | 1.1.1, 4.1.2 | critical | `alt` describing the action ("Search") |
| `aria-valid-attr-value` | 4.1.2 | critical | `aria-labelledby`/`aria-describedby` must reference existing IDs |
| `aria-roles` | 4.1.2 | critical | Use only valid ARIA role names |
| `aria-required-attr` | 4.1.2 | critical | e.g. `role="checkbox"` needs `aria-checked` |
| `aria-hidden-focus` | 4.1.2, 2.4.3 | critical | `aria-hidden="true"` on a focusable element = hidden but tabbable. Remove focusability |
| `nested-interactive` | 4.1.2, 1.3.1 | serious | No `<button>` inside `<a>`, no interactive ARIA role inside another |
| `role-img-alt` | 1.1.1 | critical | `<div role="img" aria-label="...">` |
| `svg-img-alt` | 1.1.1 | critical | `<svg role="img" aria-labelledby="t"><title id="t">...` |
| `area-alt` | 1.1.1 | critical | `alt` on `<area>` |
| `frame-title` | 4.1.2, 2.4.1 | serious | `title` on `<iframe>` |

**Pattern:** all of these are "the control has no accessible name". One root cause → fix the component, not 23 individual elements.

## Structure and semantics

| axe rule | WCAG | Severity | Fix |
|---|---|---|---|
| `heading-order` | 1.3.1, 2.4.6 | moderate | Don't skip levels (`h2` → `h4`). Levels are structure, not size |
| `page-has-heading-one` | 2.4.6, 1.3.1 | moderate | Exactly one `<h1>` per page |
| `page-has-lang` | 3.1.1 | serious | `<html lang="es">` |
| `html-has-lang` | 3.1.1 | serious | same |
| `html-lang-valid` | 3.1.1 | serious | BCP-47 code (`en`, `pt-BR`, `zh-Hans`) |
| `landmark-one-main` | 1.3.1, 2.4.1 | moderate | Exactly one `<main>` |
| `landmark-no-duplicate-main` | 1.3.1 | moderate | no repeats |
| `region` | 1.3.1 | moderate | All content inside a landmark |
| `list` | 1.3.1, 4.1.2 | serious | `<li>` only inside `<ul>/<ol>`; no stray `<div>` children |
| `listitem` | 1.3.1, 4.1.2 | serious | `<li>` must be inside a list |
| `definition-list` | 1.3.1 | serious | `<dl>` children must be `<dt>`/`<dd>` |
| `table-fake-caption` | 1.3.1 | serious | Use `<caption>`, not a styled `<td>` |
| `td-headers-attr` | 1.3.1 | serious | `headers` refs must exist |
| `th-has-data-cells` | 1.3.1 | moderate | `<th>` should describe real cells |
| `target-size` | 2.5.8 (AA, 2.2) | serious | ≥24×24px or sufficient spacing |

## Contrast

| axe rule | WCAG | Severity | Fix |
|---|---|---|---|
| `color-contrast` | 1.4.3 | serious/critical | Raise text color contrast to 4.5:1 (3:1 if large) |
| `color-contrast-enhanced` | 1.4.6 | minor (AAA) | 7:1 — ignore for AA audit |
| `non-text-contrast` | 1.4.11 | serious | Focus rings, input borders, icon graphics ≥ 3:1 |

Common contrast failures and typical fixes (on white `#fff`):

| Foreground | Ratio | Result | Swap to |
|---|---|---|---|
| `#767676` | 4.54:1 | barely passes | `#757575`+ safer: `#6b6b6b` |
| `#888888` | 3.54:1 | **fails** | `#767676` or darker |
| `#999999` | 2.85:1 | **fails** | `#6b6b6b` (5.7:1) |
| `#aaaaaa` | 2.32:1 | **fails** | never use for body text |
| `#0066cc` | 4.5:1 | passes for text | ok |
| `#0000ff` | 8.59:1 | passes | ok |
| `#ff0000` on white | 4.0:1 | **fails** for normal text | `#d32f2f` (4.98:1) |

Placeholder text (`::placeholder`) also counts if it's the only label hint.

## Forms

| axe rule | WCAG | Severity | Fix |
|---|---|---|---|
| `label` | 1.3.1, 3.3.2, 4.1.2, 2.4.6 | critical | Every input needs `<label for>` (or `aria-label`/`aria-labelledby`) |
| `label-title-only` | 2.4.4, 3.3.2 | serious | `title` attribute is not a label |
| `label-content-name-mismatch` | 2.5.3 | serious | Accessible name must contain the visible label text |
| `form-field-multiple-labels` | 1.3.1 | moderate | Prefer one label; multiple can confuse SRs |
| `autocomplete-valid` | 1.3.5 | moderate | `autocomplete` token must be a valid value (`email`, `given-name`) |
| `aria-errormessage` | 4.1.2 | serious | must reference an existing element |
| `required-attr` | 4.1.2 | serious | `aria-required="true"` for required fields |

## Images and media

| axe rule | WCAG | Severity | Fix |
|---|---|---|---|
| `image-alt` | 1.1.1, 4.1.2 | critical | Meaningful → describe; decorative → `alt=""` |
| `input-image-alt` | 1.1.1 | critical | action description |
| `video-caption` | 1.2.2 | critical | Captions track |
| `audio-caption` | 1.2.1 | critical | Transcript |
| `marquee` | 2.2.2 | serious | Moving content needs pause |
| `scrollable-region-focusable` | 2.1.1, 1.3.1 | serious | `tabindex="0"` on scrollable divs so keyboard users can scroll |

## Meta / page level

| axe rule | WCAG | Severity | Fix |
|---|---|---|---|
| `meta-viewport` | 1.4.4 | critical | Remove `user-scalable=no` / `maximum-scale=1` |
| `document-title` | 2.4.2 | serious | Descriptive unique `<title>` per page |
| `duplicate-id` | 4.1.1 | serious | Duplicate IDs break `aria-labelledby`/`for` references |
| `duplicate-id-active` | 4.1.2 | serious | duplicates on focusable elements |
| `frame-tested` | 4.1.1 | minor | axe can't scan nested iframe |
| `page-has-no-heading` | 2.4.6 | moderate | page has zero headings |
| `bypass` | 2.4.1 | serious | No skip mechanism — add skip link |

## Interpreting an axe report

1. **Group by rule, not by element.** 40 violations of `button-name` = 1 component fix.
2. **Ignore `minor`/`best-practice` tags for a WCAG audit** — filter `--tags wcag2a,wcag2aa,wcag22aa`.
3. **Automated = floor, not ceiling.** axe can't check: alt *quality*, label *meaning*, focus order sanity, keyboard operability of custom widgets, whether an error message is understandable, reflow at 320px (partially), color-only cues. Those need the manual pass.
4. **Never report raw axe output as the audit.** Map each rule to its criterion (above), verify it's a true positive (false positives happen with dynamic content), and write the fix.

## Filtering commands

```bash
# only serious+critical
npx @axe-core/cli URL --tags wcag2a,wcag2aa,wcag22aa

# JSON for parsing/grouping
npx @axe-core/cli URL --tags wcag2a,wcag2aa --save report.json
jq '[.violations[] | {id, impact, count: (.nodes|length), help}] | sort_by(.impact)' report.json
```
