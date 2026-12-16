---
name: color-palette
description: Build and validate accessible color palettes. Use when the user asks to "make a color palette", "check color contrast", "is this accessible", "generate a brand palette", "dark mode colors", "WCAG contrast", "pick a primary color", or needs harmonious, compliant colors for a UI, dashboard, or brand. Includes a runnable WCAG contrast validator.
---

# Color Palette

Design color palettes that are both harmonious and WCAG-compliant, and verify every pair before it ships.

## When to Use This Skill

- "Create a palette for my brand / dashboard / landing page"
- "Is #888 on white accessible?"
- "Make a dark mode version of these colors"
- "This design tool flagged a contrast failure — fix it"
- "Pick a primary/secondary/success/error color set"

## Procedure

### 1. Define the requirements first

Ask (or infer from context):

1. **Where does it live?** web UI, print, mobile, data viz — print needs different math (CMYK), data viz needs categorical distinctions
2. **Light, dark, or both?** Dark mode is not "invert" — see section 5
3. **How many roles?** A UI palette is roles, not swatches:
   - background (surface), surface-raised, border
   - text primary, text secondary, text muted
   - primary (brand), primary-hover
   - success, warning, danger, info
   - focus ring
4. **Brand constraints?** existing hex values, must-not-change logo colors
5. **Target:** WCAG AA is the default bar (4.5:1 text, 3:1 large text and UI)

### 2. Build the palette around the brand color

Pick the brand/primary first, then derive the rest:

```
primary          #0066cc   ← your anchor
primary-hover    darker ~10% lightness
primary-subtle   same hue, 90% lightness (backgrounds, chips)
```

Derivation rules that keep it coherent:
- **One hue family for neutrals.** Never use pure `#808080` grays — tint them toward the brand hue (e.g. brand hue 210° → neutrals `#f7f9fc`, `#e8edf4`, `#64748b`, `#1e293b`).
- **Semantic colors** (success/warning/danger) get their own hue but the same saturation/lightness rhythm as the primary.
- Keep **saturation ≤ ~70%** for large surface fills — saturated backgrounds fatigue and fail contrast against many text colors.

### 3. Validate every pair — don't eyeball it

```bash
# single pair (the realistic check — only pairs your UI actually combines)
python3 scripts/check-contrast.py "#767676" "#ffffff"

# whole palette sweep (conservative: flags every combination, including ones
# you never pair, like muted text on a danger button — read the failures
# through the lens of your actual role assignments)
python3 scripts/check-contrast.py --palette "#ffffff,#f7f9fc,#1e293b,#64748b,#0066cc,#dc2626"
```

Thresholds:

| Use | Minimum ratio | WCAG |
|---|---|---|
| Normal text (< 24px, < 18.66px bold) | **4.5:1** | 1.4.3 AA |
| Large text (≥ 24px, or ≥ 18.66px bold) | **3:1** | 1.4.3 AA |
| UI components, icons, focus rings, borders | **3:1** | 1.4.11 |
| Meaningful data-viz graphics | **3:1** | 1.4.11 |
| AAA text (optional) | 7:1 | 1.4.6 |

**Common failure:** placeholder text, secondary/muted text, and disabled-ish states. `#999` on white = 2.85:1 — fails. Go `#6b6b6b` (5.7:1).

Full tables and formulas: `references/contrast-ratios.md`

### 4. Test the palette in context, not in a swatch grid

A palette passes when:
- Body copy on the surface passes 4.5:1
- Buttons: text on primary passes 4.5:1 (white on brand — check it, some yellows/oranges fail with white)
- Focus ring visible against **both** the component and the background (3:1)
- Chart series colors are distinguishable **and** each passes 3:1 against the plot background
- Status colors carry a secondary signal (icon/text) — 1.4.1: never color alone for errors

### 5. Dark mode — invert the roles, not the colors

Rules:
- **Background:** not pure black. `#121212`–`#1a1a1a` reduces halation; surfaces step *up* in lightness (`#121212` → `#1e1e1e` → `#2a2a2a`)
- **Text:** not pure white on dark. `#e5e5e5` instead of `#ffffff` — less glare, still > 13:1
- **Brand colors:** raise lightness ~10–15% for text-on-dark use (`#0066cc` → `#3d8bfd`); dark blues vanish on dark surfaces
- **Semantic colors:** lighten too — `#dc2626` on `#12121a` is only ~4:1; use `#f87171`
- **Re-run the validator** for every pair in dark mode — light-mode passes say nothing about dark mode

Produce both modes as two tables in your deliverable.

### 6. Deliver

```
Role             Light        Dark
background       #ffffff      #121214
surface          #f7f9fc      #1e1e22
text-primary     #1e293b      #e5e7eb     (14.8:1 / 13.2:1)
text-muted       #64748b      #9ca3af     (4.7:1 / 5.1:1)
primary          #0066cc      #3d8bfd
...
```
Plus:
- The contrast report (all pairs, pass/fail)
- CSS custom properties ready to paste
- Any pair that failed and what you changed to fix it

Never hand over a palette with an unverified pair.

## Reference Files

- `references/contrast-ratios.md` — WCAG thresholds, formulas, pre-verified swatch pairs, palette recipes
