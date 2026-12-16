---
name: spanish-content
description: Write high-quality Spanish-language content for websites, landing pages, marketing copy, product UI, emails, and reports. Use when the user asks to "write in Spanish", "escribe en español", "translate this to Spanish", "landing page in Spanish", "copy for LatAm", "Spanish email", "texto para España", or needs to choose between neutral Latin American Spanish and Spain Spanish. Handles tone, formality (tú/usted), regional variants, and locale-specific spelling conventions.
---

# Spanish Content

Produce Spanish copy that reads native — correct variant selection, register, and regional conventions — not translated-sounding text.

## When to Use This Skill

- "Write / translate this into Spanish" (landing page, email, docs, UI strings, ad copy)
- "Should I use tú or usted?"
- "Make it neutral for all of Latin America" or "target Mexico / Spain / Argentina"
- Spanish copy exists but sounds like a literal translation
- Localizing a product: buttons, error messages, empty states, notifications

## Procedure

### 1. Choose the variant before writing a word

| Target | Variant | Key markers |
|---|---|---|
| General LatAm / all-Hispanic audience | **Neutral LatAm** (recommended default) | `usted`, `computadora`, `celular`, `carro`, no vosotros, RAE-standard spelling |
| Spain | **es-ES** | `tú`/`usted` + `vosotros`, `ordenador`, `móvil`, `coche`, `vale` |
| Mexico | Neutral LatAm + localisms | `neta`, `órale` (informal only), `¿mandas?` (messaging) |
| Argentina / Uruguay | **Voseo** | `vos tenés`, `vos sos` — NOT `tú tienes` (reads foreign) |
| Colombia (formal) | `usted` everywhere, even close relationships | `usted` as intimacy marker |
| Chile | fast contractions: `¿cachái?`, `po` | heavy slang — use only for very casual brands |

**Decision rule:** if unsure → **Neutral LatAm with `usted`**. It's the safest for a pan-Hispanic audience and never reads wrong in Spain (just slightly formal).

Never mix variants in one document: `computadora` + `móvil` in the same paragraph is instantly noticeable.

### 2. Choose the register

| Register | When | Examples |
|---|---|---|
| **Formal (`usted`)** | B2B, finance, health, government, legal, luxury, older audience | "Inicie sesión para continuar" |
| **Semi-formal** | SaaS onboarding, most product UI | "Guarda los cambios" (tú imperative, common in apps) |
| **Informal (`tú`)** | Consumer apps, social, youth, food/delivery | "¡Crea tu cuenta en 30 segundos!" |
| **Voseo** | Argentina/Uruguay consumer brands | "Creá tu cuenta" |

Product-UI convention: most consumer apps use **tú imperative** ("Conecta tu banco"), B2B/enterprise uses **usted** ("Conecte su banco"). Pick one and hold it across every string.

### 3. Avoid translation artifacts

These are the tells of translated Spanish — fix all of them:

| Don't (calque) | Do |
|---|---|
| "Haga clic en" (everywhere) | "Haz clic" is fine, but prefer "Selecciona", "Toca", "Pulsa" |
| "Iniciar sesión" as a button | "Iniciar sesión" is OK as a link; button can be "Acceder" |
| "Soporte" (anglicism) | "Ayuda" / "Soporte técnico" is accepted in LatAm; Spain: "ayuda" |
| "Actualice" (update, software) | "Actualiza" / "Actualizar" — "actualizar" already means update |
| "Chequear" | "revisar", "comprobar", "verificar" |
| "Download" / "Upload" | "Descargar" / "Subir" (or "Cargar") |
| "Online" | "en línea" (two words) |
| "Email" | "correo" / "correo electrónico" — "email" understood but not elegant |
| Long passive: "Los datos serán procesados" | Active: "Procesamos tus datos" |
| "Tu"/"su" inconsistency | One form throughout |
| Literal idioms | Never translate idioms word-for-word; find the natural equivalent |

### 4. Typography and mechanics (this is what makes it look native)

- **Inverted question/exclamation marks are mandatory:** `¿Cómo estás?` `¡Genial!` — never omit
- **Dialogue punctuation:** `—Hola —dijo él.` or `"Hola", dijo él.`
- **Narrow no-break space before `¿ ¡`** is typographically correct, but plain space is acceptable on the web
- **Thousands:** `1.000` (Spain) vs `1,000` (LatAm) — both correct; decimal separator: `,` (Spain) vs `.` (LatAm)
- **Dates:** `16 de diciembre de 2026` (both); avoid numeric `12/10/2026` (ambiguous: Oct 12 vs Dec 10)
- **Quotation marks:** `«...»` (Spain formal), `"..."` (LatAm common), `“...”` (curly, typographically better)
- **Accent marks on monosyllables:** `tú`, `sí`, `mi`, `él`, `mí` — getting these wrong is the #1 visible error
- **`sí` vs `si`, `qué` vs `que`, `él` vs `el`** — run a pass specifically for these

### 5. Tone patterns for common formats

Full formulas: `references/copywriting-es.md`
Variant/register guide: `references/spanish-tone-guide.md`

**Landing hero:** benefit-first, short, verb-led.
> ❌ "Nuestra plataforma te permite gestionar de manera eficiente tus proyectos"
> ✅ "Termina tus proyectos a tiempo. Sin hojas de cálculo."

**CTAs:** infinitive or tú-imperative, 1–3 words, no periods.
> "Empieza gratis" · "Prueba sin tarjeta" · "Ver planes"

**Error messages:** say what happened + how to fix, no blame.
> ❌ "Entrada inválida" ✅ "El correo no tiene un formato válido. Ejemplo: ana@empresa.com"

**Empty states:** explain the value, then one action.
> "Todavía no hay proyectos. Crea el primero para empezar a organizar tu trabajo."

**Emails:** subject line ≤ 50 chars for mobile, greeting matched to register (`Hola Ana,` / `Estimado Sr. Pérez,`), one clear CTA.

### 6. Review pass — checklist

1. Same variant throughout? (no mixed `computadora`/`móvil`)
2. Same register? (`tú` and `usted` not mixed; voseo only for AR/UY)
3. `¿` and `¡` on every interrogative/exclamation
4. Accent marks verified (`sí/si`, `qué/que`, `él/el`, `mí/mi`, `aún/aun`)
5. No anglicisms that have natural equivalents
6. Numbers/dates in the target variant's convention
7. Reads naturally when read aloud — if it stumbles, rewrite

### 7. Deliver

- The copy in the chosen variant, with a one-line note of which variant/register was used
- If the source was ambiguous, state the assumption: "Neutral LatAm, registro tú"
- For UI strings: a key→string table so it can be wired into i18n directly

## Reference Files

- `references/spanish-tone-guide.md` — variant matrix, tú/usted/voseo decision rules, regionalisms to avoid
- `references/copywriting-es.md` — formulas and before/after examples for landing, email, UI, ads
