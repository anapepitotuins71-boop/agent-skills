---
name: a11y-audit
description: Audit web accessibility against WCAG 2.2 AA. Use when the user asks for an "accessibility audit", "WCAG check", "is this page accessible", "a11y review", "screen reader issues", "color contrast check", "keyboard navigation", or before launching a site that must meet legal accessibility requirements. Maps findings to specific WCAG criteria and axe-core rules with fixes.
---

# A11y Audit

Audit a page or component against **WCAG 2.2 Level AA**, produce findings mapped to specific criteria, and give concrete fixes.

## When to Use This Skill

- "Run an accessibility audit on this page"
- "Is this WCAG compliant?"
- "Check contrast / keyboard / screen reader access"
- Pre-launch review, or responding to an accessibility complaint

## Procedure

### 1. Establish the target level

Default to **WCAG 2.2 AA** — it's the legal bar in most jurisdictions (EU: EN 301 549, US: ADA/Section 508 reference WCAG 2.1 AA, California/Canada newer laws). AAA is voluntary; don't audit against it unless asked.

### 2. Run the automated pass

Automated tools catch ~30–40% of issues. Run them, then go manual.

```bash
# axe-core via CLI (headless Chrome)
npx @axe-core/cli https://example.com --tags wcag2a,wcag2aa,wcag22aa

# or with Playwright (best for SPAs and interaction states)
npx playwright test --grep accessibility
```

For a component in an existing Playwright setup:
```js
import AxeBuilder from '@axe-core/playwright';
const results = await new AxeBuilder({ page })
  .withTags(['wcag2a', 'wcag2aa', 'wcag22aa'])
  .analyze();
```

If no browser is available, audit the HTML source directly (section 4 has the manual checklist).

### 3. The manual pass — what automation misses

Work through in this order:

**Keyboard-only navigation** (unplug the mouse):
1. Tab through the entire page — is the order logical (visual order = DOM order)?
2. Is focus always visible? (missing `:focus-visible` outline = invisible focus)
3. Can you reach and operate every control? (custom div-buttons without `tabindex`/`role` = dead ends)
4. Any keyboard traps? (modal that can't be closed with Esc, lightbox without focus trap)
5. Skip link present and functional as first tab stop? (`<a href="#main" class="skip">`)
6. Interactive hit targets ≥ 24×24 CSS px (WCAG 2.2 — `2.5.8 Target Size Minimum`)

**Screen reader spot-check** (VoiceOver on macOS, NVDA on Windows, or `npx @testing-library/user-event`):
1. Navigate by headings — is there exactly one `h1`, and do levels skip? (`h1 → h3` is an error)
2. Images: meaningful → `alt` describing content; decorative → `alt=""` (not missing)
3. Icon-only buttons: accessible name present? (`aria-label` or visually-hidden text)
4. Form fields: every input has a `<label for>` or `aria-label` — placeholder is NOT a label
5. Error messages announced? (`aria-live` region or `role="alert"`)
6. Landmarks: `<main>`, `<nav>`, `<header>`, `<footer>` — can you jump between them?
7. Link text makes sense out of context? ("click here" / "read more" repeated = fail)

**Visual:**
1. Contrast — see section 5
2. Content reflows at 320px width without horizontal scrolling (WCAG 1.4.10 Reflow)
3. Text can zoom to 200% without loss (1.4.4 Resize Text)
4. Nothing relies on color alone (1.4.1 Use of Color) — errors need an icon/text too
5. `prefers-reduced-motion` respected for animations/parallax (2.3.3 AAA, but cheap to do)

### 4. Finding format

Every finding needs all four parts — a bare "axe said X" is not an audit:

```
[AA] 1.4.3 Contrast (Minimum) — FAIL
Where:  .btn-secondary text vs background
Ratio:  3.1:1 (needs 4.5:1 for normal text)
Fix:    change #767676 → #6b6b6b on #ffffff (4.6:1)
Code:   .btn-secondary { color: #6b6b6b; }
```

Criterion reference table: `references/wcag-22-aa.md`
axe rule → criterion mapping: `references/axe-rules-map.md`

### 5. Contrast calculations

Text needs **4.5:1** (normal), **3:1** (large: ≥24px, or ≥18.66px bold).
UI components and meaningful graphics need **3:1** (1.4.11 Non-text Contrast).

```bash
./scripts/check-contrast.py "#767676" "#ffffff"
# or a whole palette
```

Hand formula: convert sRGB → linear (`c/12.92` if ≤0.03928, else `((c+0.055)/1.055)^2.4`), then
`L = 0.2126R + 0.7152G + 0.0722B`, ratio = `(L1+0.05)/(L2+0.05)`.

### 6. Prioritize the report

| Severity | Criteria examples |
|---|---|
| **Blocker** | no keyboard access, no accessible name on controls, contrast < 3:1 on body text, focus trap |
| **Serious** | missing alt on meaningful images, missing labels, heading skips, 1.4.10 reflow fail |
| **Moderate** | link text like "click here", missing skip link, `aria-*` misuse, target size < 24px |
| **Minor** | decorative image with redundant alt, redundant title attributes |

Report: summary table first (criterion, status, count), then findings ordered by severity, each with a fix. Never list 40 axe violations without grouping them — group by root cause (e.g. "23 buttons lack accessible names" is ONE finding).

### 7. Verify the fix

After changes, re-run the automated pass and re-do the keyboard walk for anything you touched. Contrast fixes can break adjacent design — recheck the whole palette.

## Reference Files

- `references/wcag-22-aa.md` — checklist of every AA criterion with pass/fail test
- `references/axe-rules-map.md` — axe-core rule IDs → WCAG criterion → how to fix
