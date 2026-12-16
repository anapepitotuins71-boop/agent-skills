# WCAG 2.2 AA Checklist — every Level A/AA criterion, testable form

Status marks: `[A]` Level A, `[AA]` Level AA. Audit against these.

## Perceivable

| ID | Criterion | Test |
|---|---|---|
| **[A] 1.1.1** Non-text Content | Every meaningful image/icon/chart has alt text; decorative has `alt=""` | Inspect all `<img>`, SVG `<title>`, icon buttons |
| **[A] 1.2.1** Audio/Video (prerecorded) | Alternatives for pure audio/video | Check media pages |
| **[A] 1.2.2** Captions (prerecorded) | Captions on video with sound | Play a video |
| **[A] 1.2.3** Audio Description | Description of visual info in audio | — |
| **[AA] 1.2.5** Audio Description (prerecorded) | AD track provided | — |
| **[AA] 1.3.1** Info and Relationships | Headings/lists/tables use real HTML, not divs with CSS | View source: `<h1>`–`<h6>`, `<ul>`, `<table>` with `<th>` |
| **[A] 1.3.2** Meaningful Sequence | DOM order = reading order | Tab/scroll through |
| **[A] 1.3.3** Sensory Characteristics | Instructions don't rely on shape/position/color alone ("the button on the right") | Read copy |
| **[AA] 1.3.4** Orientation | Works in portrait AND landscape | Rotate device / resize |
| **[AA] 1.3.5** Identify Input Purpose | `autocomplete` attrs on name/email/tel/address fields | Inspect forms |
| **[A] 1.4.1** Use of Color | No info conveyed by color alone (error = red text only → add icon) | Desaturate the page, re-read |
| **[A] 1.4.2** Audio Control | Auto-playing audio can be stopped within 3s | Load page with sound |
| **[AA] 1.4.3** Contrast (Minimum) | 4.5:1 normal text, 3:1 large text | Compute ratio on every text/bg pair |
| **[AA] 1.4.4** Resize Text | 200% zoom without loss of content/function | Browser zoom to 200% |
| **[A] 1.4.5** Images of Text | Text is real text, not images (logos excepted) | — |
| **[AA] 1.4.10** Reflow | No horizontal scroll at 320px CSS width | Resize to 320px, scroll vertically only |
| **[AA] 1.4.11** Non-text Contrast | UI components & meaningful graphics ≥ 3:1 | Focus rings, input borders, chart lines |
| **[A] 1.4.12** Text Spacing | No loss when line-height 1.5×, para spacing 2×, letter 0.12em, word 0.16em injected | Bookmarklet / CSS injection test |
| **[AA] 1.4.13** Content on Hover/Focus | Tooltips dismissible, hoverable, persistent | Hover a tooltip, try Esc, try moving mouse onto it |

## Operable

| ID | Criterion | Test |
|---|---|---|
| **[A] 2.1.1** Keyboard | All functionality via keyboard | Unplug mouse, tab + enter/space/arrows |
| **[A] 2.1.2** No Keyboard Trap | Can Tab INTO and OUT of every widget | Tab through modals, players, editors |
| **[A] 2.1.4** Character Key Shortcuts | Single-key shortcuts can be turned off/ remapped | Check for `g`/`/`-style bindings |
| **[A] 2.2.1** Timing Adjustable | Time limits extendable or dismissible | Wait out a session timeout |
| **[A] 2.2.2** Pause, Stop, Hide | Moving/blinking content can be paused (carousels!) | Look for autoplay carousels with no pause |
| **[A] 2.3.1** Three Flashes | Nothing flashes >3 times/sec | — |
| **[A] 2.4.1** Bypass Blocks | Skip link or landmarks to bypass nav | First Tab press |
| **[A] 2.4.2** Page Titled | Descriptive `<title>` | Read tab title |
| **[A] 2.4.3** Focus Order | Tab order follows visual order | Tab slowly |
| **[A] 2.4.4** Link Purpose (in context) | Link text makes sense in context | List all links |
| **[AA] 2.4.5** Multiple Ways | ≥2 of: search, sitemap, TOC, index, nav | Site-level |
| **[AA] 2.4.6** Headings and Labels | Descriptive, specific headings/labels | Read heading outline |
| **[AA] 2.4.7** Focus Visible | Visible focus indicator on every focusable | Tab through, look for outlines |
| **[A] 2.5.1** Pointer Gestures | Multipoint/path gestures have single-pointer alternative | Swipe-only carousels |
| **[A] 2.5.2** Pointer Cancellation | Actions complete on up-event, with abort/undo | — |
| **[A] 2.5.3** Label in Name | Visible label text ⊆ accessible name | `<button>Save</button>` with `aria-label="Save changes"` = fail |
| **[A] 2.5.4** Motion Actuation | Device motion has UI alternative | — |
| **[AA] 2.5.8** Target Size (Minimum) | ≥24×24 CSS px, or spacing equivalent | Measure buttons/links (NEW in 2.2) |
| **[A] 2.5.7** Dragging Movements | Single-pointer alternative for drag actions (NEW in 2.2) | Sliders, kanban, drag-and-drop |

## Understandable

| ID | Criterion | Test |
|---|---|---|
| **[A] 3.1.1** Language of Page | `lang="es"` etc. on `<html>` | View source |
| **[AA] 3.1.2** Language of Parts | `lang` on foreign-language spans | — |
| **[A] 3.2.1** On Focus | No unexpected context change on focus | Tab through selects |
| **[A] 3.2.2** On Input | No auto-navigation on input change | — |
| **[AA] 3.2.3** Consistent Navigation | Nav in same place/order on every page | Compare 3 pages |
| **[AA] 3.2.4** Consistent Identification | Same component named the same everywhere | — |
| **[A] 3.3.1** Error Identification | Errors stated in text, associated with field | Submit empty form |
| **[A] 3.3.2** Labels or Instructions | Labels visible for required fields | — |
| **[AA] 3.3.3** Error Suggestion | Error messages say how to fix ("use a date as DD/MM/YYYY") | — |
| **[AA] 3.3.4** Error Prevention | Financial/legal/data-deletions: reversible, checked, confirmed | Check checkout flows |
| **[AA] 3.3.6** Accessible Authentication | No cognitive function test (puzzle CAPTCHA) without alternative (NEW in 2.2) | Check login |

## Robust

| ID | Criterion | Test |
|---|---|---|
| **[A] 4.1.1** Parsing | (obsolete in 2.2, kept for older content) duplicate IDs, valid nesting | HTML validator |
| **[AA] 4.1.2** Name, Role, Value | Every control exposes correct name/role/state | Screen reader + ARIA inspector |
| **[AA] 4.1.3** Status Messages | Status updates announced via `role="status"`/`aria-live` | Add to cart, save toast |

## What Level AA does NOT require (avoid scope creep)

- Sign language interpretation (AAA)
- Reading level beyond high school (AAA 3.1.5)
- Contrast ≥ 7:1 (AAA 1.4.6)
- Context-sensitive help (AAA)
- Alternate views / mobile alternatives

## Fastest high-value pass (15 minutes)

1. Keyboard-only walk (2.1.1, 2.4.7, 2.4.1, 2.1.2)
2. Headings outline + one `h1` (1.3.1, 2.4.6)
3. Alt text on all meaningful images (1.1.1)
4. Labels on all inputs (3.3.2, 4.1.2)
5. Contrast on body text and buttons (1.4.3, 1.4.11)
6. 320px reflow + 200% zoom (1.4.10, 1.4.4)
7. Error messages with text, not just red (1.4.1, 3.3.1)

That pass finds the majority of real blockers.
