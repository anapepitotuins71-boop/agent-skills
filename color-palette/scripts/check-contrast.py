#!/usr/bin/env bash
# check-contrast.py — WCAG contrast checker for text and UI colors.
#
# Usage:
#   python3 check-contrast.py "#767676" "#ffffff"
#   python3 check-contrast.py --pair "#111" "#fff" --large
#   python3 check-contrast.py --palette "#fff,#f5f5f5,#111,#0066cc,#d32f2f"
#   python3 check-contrast.py --palette-file palette.txt
#
# palette file: one hex per line, # comments allowed.
# With --palette, every color is checked against every other (all pairs).
# NOTE: all-pairs is deliberately conservative — it flags combinations your
# design never makes (e.g. muted text on a danger button). Judge the pairs
# your UI actually uses with --pair for a realistic verdict.
#
# Exit 0 = all pairs pass AA (or AA-large if --large), 1 = failures.

import itertools
import sys

# ---------- color parsing ----------

def parse_color(s: str):
    """Parse #rgb, #rrggbb, rgb(r,g,b), or a named basic color. Returns (r,g,b) 0-255."""
    s = s.strip().lower()
    named = {
        "white": (255, 255, 255), "black": (0, 0, 0), "red": (255, 0, 0),
        "green": (0, 128, 0), "blue": (0, 0, 255), "gray": (128, 128, 128),
        "grey": (128, 128, 128), "transparent": None,
    }
    if s in named:
        return named[s]
    if s.startswith("#"):
        h = s[1:]
        if len(h) == 3:
            h = "".join(c * 2 for c in h)
        if len(h) == 8:  # strip alpha
            h = h[:6]
        if len(h) != 6:
            raise ValueError(f"bad hex: {s}")
        return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
    if s.startswith("rgb"):
        inner = s[s.index("(") + 1:s.index(")")]
        parts = [p.strip() for p in inner.replace("/", ",").split(",") if p.strip()]
        if len(parts) != 3:
            raise ValueError(f"bad rgb(): {s}")
        vals = []
        for p in parts:
            vals.append(int(round(float(p.rstrip("%")) * 2.55)) if p.endswith("%") else int(float(p)))
        return tuple(min(255, max(0, v)) for v in vals)
    raise ValueError(f"unrecognized color: {s}")


# ---------- WCAG math ----------

def relative_luminance(rgb) -> float:
    def chan(c):
        c /= 255.0
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = rgb
    return 0.2126 * chan(r) + 0.7152 * chan(g) + 0.0722 * chan(b)


def contrast_ratio(fg, bg) -> float:
    l1 = relative_luminance(fg)
    l2 = relative_luminance(bg)
    hi, lo = max(l1, l2), min(l1, l2)
    return (hi + 0.05) / (lo + 0.05)


def passes(ratio: float, large: bool) -> bool:
    return ratio >= (3.0 if large else 4.5)


def fmt(ratio: float) -> str:
    return f"{ratio:.2f}:1"


# ---------- reporting ----------

def verdict(ratio: float, large: bool) -> str:
    aa = passes(ratio, large)
    aaa = ratio >= (4.5 if large else 7.0)
    if aa and aaa:
        return "PASS (AA + AAA)"
    if aa:
        return "PASS (AA)"
    return "FAIL"


def check_pair(fg_hex: str, bg_hex: str, large: bool) -> bool:
    try:
        fg, bg = parse_color(fg_hex), parse_color(bg_hex)
    except ValueError as e:
        print(f"ERROR  {e}")
        return False
    if fg is None or bg is None:
        print(f"ERROR  transparent colors have no contrast")
        return False
    ratio = contrast_ratio(fg, bg)
    ok = passes(ratio, large)
    label = "large text (3:1)" if large else "normal text (4.5:1)"
    status = verdict(ratio, large)
    mark = "OK  " if ok else "FAIL"
    print(f"{mark}  {fg_hex:>10} on {bg_hex:<10}  {fmt(ratio):>9}   [{label}]  {status}")
    # non-text contrast (1.4.11) — 3:1 applies to UI components either way
    ui_ok = ratio >= 3.0
    print(f"      └ as UI/graphic (3:1): {'OK' if ui_ok else 'FAIL'}")
    return ok


def main(argv):
    large = False
    args = []

    i = 1
    while i < len(argv):
        a = argv[i]
        if a == "--large":
            large = True
        elif a == "--pair":
            i += 1
            args = [argv[i], argv[i + 1]]
            i += 1
        elif a in ("--palette", "--palette-file"):
            i += 1
            if a == "--palette":
                colors = [c.strip() for c in argv[i].split(",") if c.strip()]
            else:
                colors = []
                with open(argv[i]) as f:
                    for line in f:
                        line = line.strip()
                        if line and not line.startswith("#"):
                            colors.append(line)
            if len(colors) < 2:
                print("ERROR  palette needs at least 2 colors", file=sys.stderr)
                return 2
            ok = True
            print(f"Palette — all {len(colors)} colors, "
                  f"{'large' if large else 'normal'} text threshold\n")
            for c1, c2 in itertools.combinations(colors, 2):
                if not check_pair(c1, c2, large):
                    ok = False
            print()
            print("All pairs pass." if ok else "Some pairs FAIL — see above.")
            return 0 if ok else 1
        elif a in ("-h", "--help"):
            print(__doc__)
            return 0
        else:
            args.append(a)
        i += 1

    if len(args) == 2:
        ok = check_pair(args[0], args[1], large)
        print()
        print("Pass." if ok else "Fails AA — darken the text or lighten the background.")
        return 0 if ok else 1

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
