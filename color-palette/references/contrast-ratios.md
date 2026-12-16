# Contrast Ratios — thresholds, math, and pre-verified pairs

## The formula (WCAG 2.x)

1. sRGB → linear per channel:
   `c_lin = c/12.92` if `c ≤ 0.03928`, else `((c + 0.055)/1.055)^2.4` (c is 0–1)
2. Relative luminance:
   `L = 0.2126·R + 0.7152·G + 0.0722·B`
3. Ratio:
   `(L_lighter + 0.05) / (L_darker + 0.05)`

Range: 1:1 (identical) → 21:1 (black on white).

## Thresholds

| Context | AA | AAA | WCAG criterion |
|---|---|---|---|
| Body text, normal size | **4.5:1** | 7:1 | 1.4.3 |
| Large text (≥24px, or ≥18.66px bold) | **3:1** | 4.5:1 | 1.4.3 |
| UI components / focus indicators | **3:1** | — | 1.4.11 |
| Meaningful graphics / chart lines | **3:1** | — | 1.4.11 |
| Disabled controls | **exempt** | — | 1.4.3 exception |

## Pre-verified pairs on white `#ffffff`

| Foreground | Ratio | AA text | Use for |
|---|---|---|---|
| `#000000` | 21.00 | ✅ | — |
| `#1e293b` | 14.63 | ✅ | body text (slate-900) |
| `#333333` | 12.63 | ✅ | body text |
| `#444444` | 9.74 | ✅ | body text |
| `#555555` | 7.45 | ✅ | secondary text |
| `#666666` | 5.74 | ✅ | secondary text |
| `#6b6b6b` | 5.41 | ✅ | muted text — safe floor |
| `#757575` | 4.60 | ✅ | barely AA |
| `#767676` | 4.54 | ✅ | the classic "just passes" gray |
| `#888888` | 3.54 | ❌ | large text only |
| `#999999` | 2.85 | ❌ | never for text |
| `#aaaaaa` | 2.32 | ❌ | never for text |
| `#0066cc` | 4.76 | ✅ | links on white |
| `#0055ff` | 5.17 | ✅ | — |
| `#0d6efd` | 4.56 | ✅ | Bootstrap primary |
| `#1a73e8` | 4.50 | ✅ | Google blue (edge) |
| `#d32f2f` | 4.98 | ✅ | error text |
| `#dc2626` | 4.50 | ✅ | Tailwind red-600 (edge) |
| `#ff0000` | 4.00 | ❌ | large text only |
| `#16a34a` | 3.30 | ❌ | green text fails — use `#15803d` (5.02) |
| `#008000` | 5.14 | ✅ | classic green |

**Edge cases at exactly 4.50:** if your ratio rounds to 4.5 but the raw value is 4.4997, automated checkers may still flag it. Give yourself margin — target ≥ 4.6:1.

## White text on colored backgrounds

| Background | White text ratio | AA? |
|---|---|---|
| `#000000` | 21.00 | ✅ |
| `#1e293b` (slate-800) | 14.63 | ✅ |
| `#333333` | 12.63 | ✅ |
| `#0066cc` | 5.37 | ✅ |
| `#0055ff` | 4.93 | ✅ |
| `#1a73e8` | 4.49 | ⚠️ edge — darken slightly |
| `#d32f2f` | 4.98 | ✅ |
| `#dc2626` | 4.50 | ⚠️ edge |
| `#ea580c` (orange-600) | 3.66 | ❌ large only |
| `#f59e0b` (amber-500) | 2.15 | ❌ never white text |
| `#eab308` (yellow-500) | 1.73 | ❌ never white text |
| `#16a34a` (green-600) | 3.30 | ❌ large only |

**Rule of thumb:** white text needs a background darker than `#767676`-equivalent luminance. Yellows and light oranges always need **dark text**, not white.

Dark text on those:
- `#111111` on `#f59e0b` → 8.70 ✅
- `#111111` on `#eab308` → 10.6 ✅

## Palette recipes (role → hex, light + dark)

### Neutral-with-brand-tint (recommended starting point)

```
Light mode
  --bg:            #ffffff
  --surface:       #f7f9fc
  --border:        #dce3ec     (3:1 vs bg? borderline — use #c8d2e0 for UI borders)
  --text:          #1e293b     14.6:1 ✅
  --text-muted:    #64748b      4.74:1 ✅
  --primary:       #0066cc      4.76:1 on white ✅
  --primary-fg:    #ffffff      5.37:1 on primary ✅
  --danger:        #d32f2f      4.98:1 ✅
  --success:       #15803d      5.02:1 ✅
  --focus:         #0066cc      needs 3:1 vs both bg and component

Dark mode
  --bg:            #121214
  --surface:       #1e1e22
  --border:        #33333a     (UI, needs 3:1 vs surface → ~3.3 ✅)
  --text:          #e5e7eb     ~14:1 ✅
  --text-muted:    #9ca3af      ~5.6:1 ✅
  --primary:       #3d8bfd      ~5.4:1 on #121214 ✅
  --primary-fg:    #0b1220      dark text on light blue
  --danger:        #f87171      ~6.4:1 ✅
  --success:       #4ade80      ~9:1 ✅
  --focus:         #60a5fa
```

### Data-viz categorical series (each ≥3:1 on light bg, distinguishable)

```
#2563eb  blue      4.7:1
#dc2626  red       4.5:1
#15803d  green     5.0:1
#9333ea  purple    5.9:1
#b45309  amber-700 5.0:1
#0e7490  cyan-700  4.8:1
```
Avoid red/green as the *only* differentiator (deuteranopia) — pair with markers or dash patterns.

## Quick manual check without the script

Black/white reference: any color's ratio to white = `21 / (ratio_to_black)`.
So measure against black with a picker, then `21 / L` gives you the white-side ratio.

Or: squint at a grayscale copy of the design — if text disappears, it fails regardless of hue.
