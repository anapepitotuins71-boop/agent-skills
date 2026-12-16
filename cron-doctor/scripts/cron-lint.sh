#!/usr/bin/env bash
# cron-lint.sh — validate a crontab line (or a file of them) before installing.
#
# Usage:
#   cron-lint.sh "0 3 * * * /opt/app/backup.sh"
#   cron-lint.sh -f /path/to/crontab
#   cron-lint.sh -f -            # read lines from stdin
#   cron-lint.sh --system "30 2 * * * deploy /opt/app/backup.sh"
#
# Flags:
#   --system   force /etc/crontab or /etc/cron.d parsing (with USER field)
#   --user     force plain user-crontab parsing (5 time fields + command)
#   -f <file>  lint every non-comment line of a file ('-' = stdin)
#
# Checks: field count, ranges, names, @keywords, unescaped %,
#         relative-path commands, missing redirects, overlap risk.
# Exit 0 = no errors (warnings may still print). Exit 1 = errors found.

set -uo pipefail

ERRS=0
WARNS=0
FORCE_SYSTEM=false
FORCE_USER=false
err()  { printf 'ERROR   %s\n' "$1"; ERRS=$((ERRS+1)); }
warn() { printf 'WARNING %s\n' "$1"; WARNS=$((WARNS+1)); }

# ---------- input ----------
# extract format-forcing flags first
ARGS=()
for a in "$@"; do
  case "$a" in
    --system) FORCE_SYSTEM=true ;;
    --user)   FORCE_USER=true ;;
    *)        ARGS+=("$a") ;;
  esac
done
set -- "${ARGS[@]:-}"

LINES=()
if [ "${1:-}" = "-f" ]; then
  src="${2:--}"
  if [ "$src" = "-" ]; then
    while IFS= read -r l; do LINES+=("$l"); done
  else
    while IFS= read -r l; do LINES+=("$l"); done < "$src"
  fi
elif [ $# -ge 1 ]; then
  LINES+=("$*")
else
  sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
fi

check_num_range() { # value min max
  case "$1" in ''|*[!0-9]*) return 1 ;; esac
  [ "$1" -ge "$2" ] && [ "$1" -le "$3" ]
}

for raw in "${LINES[@]}"; do
  line="$raw"
  # strip leading/trailing whitespace, skip blanks and comments
  line="$(printf '%s' "$line" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
  [ -z "$line" ] && continue
  case "$line" in \#*) continue ;; esac

  ctx="line: ${line:0:70}"

  # ---- @keyword form ----
  if [[ "$line" == @* ]]; then
    kw="${line%% *}"
    case "$kw" in
      @reboot|@hourly|@daily|@midnight|@weekly|@monthly|@yearly|@annually) ;;
      *) err "$ctx  — unknown keyword '$kw' (valid: @reboot @hourly @daily @weekly @monthly @yearly)" ;;
    esac
    cmd="${line#* }"
    if [ "$cmd" = "$line" ] || [ -z "${cmd// }/}" ]; then
      err "$ctx  — keyword present but no command"
    fi
    continue
  fi

  # ---- classic 5+ field form ----
  # read -a splits on IFS whitespace WITHOUT glob expansion (a bare `*`
  # would otherwise expand to filenames in the current directory)
  read -r -a fields <<<"$line"
  n=${#fields[@]}

  # /etc/crontab and /etc/cron.d have a USER field (6 time+user fields total).
  # Heuristic: 6th token looks like a username AND the 7th looks like a
  # command with a path (or run-parts). Override with --system / --user.
  is_system=false
  if [ "$FORCE_SYSTEM" = true ]; then
    is_system=true
  elif [ "$FORCE_USER" = false ] && [ "$n" -ge 7 ]; then
    t6="${fields[5]}"
    t7="${fields[6]}"
    if [[ "$t6" =~ ^[a-z_][a-z0-9_-]*$ ]] && [[ "$t7" == */* || "$t7" == "run-parts" ]]; then
      is_system=true
    fi
  fi

  if [ "$is_system" = true ]; then
    if [ "$n" -lt 6 ]; then
      err "$ctx  — system crontab needs USER after the time fields"
      continue
    fi
    time_fields=("${fields[0]} ${fields[1]} ${fields[2]} ${fields[3]} ${fields[4]}")
    cmd="${fields[*]:6}"
    printf 'NOTE    %s  — parsed as system format (user=%s)\n' "$ctx" "${fields[5]}"
  else
    if [ "$n" -lt 6 ]; then
      err "$ctx  — expected 5 time fields + command, got $n tokens"
      continue
    fi
    time_fields=("${fields[0]} ${fields[1]} ${fields[2]} ${fields[3]} ${fields[4]}")
    # rejoin everything after the 5 time fields as the command
    cmd="${fields[*]:5}"
  fi

  read -r F1 F2 F3 F4 F5 <<<"$time_fields"

  # ---- per-field validation ----
  validate_field() { # name value min max allow_names names_regex
    local name="$1" val="$2" mn="$3" mx="$4" allow_names="$5" names_re="$6"
    local parts part base step
    IFS=',' read -ra parts <<<"$val"
    for part in "${parts[@]}"; do
      step=""
      if [[ "$part" == */* ]]; then
        step="${part#*/}"
        part="${part%%/*}"
        case "$step" in ''|*[!0-9]*) err "$ctx  — $name: bad step '$step'" ; return ;; esac
      fi
      local lo hi
      if [[ "$part" == *-* ]]; then
        lo="${part%-*}"; hi="${part#*-}"
      else
        lo="$part"; hi="$part"
      fi
      if [ "$lo" = "*" ] && [ "$hi" = "*" ]; then
        continue
      fi
      local numeric=true
      if ! check_num_range "$lo" "$mn" "$mx" 2>/dev/null; then
        numeric=false
        if [ "$allow_names" = yes ] && [[ "$lo" =~ $names_re ]]; then
          :
        else
          err "$ctx  — $name: value '$lo' out of range ($mn-$mx${allow_names:+ or names})"
          return
        fi
      fi
      if ! check_num_range "$hi" "$mn" "$mx" 2>/dev/null; then
        if [ "$allow_names" = yes ] && [[ "$hi" =~ $names_re ]]; then
          :
        else
          err "$ctx  — $name: value '$hi' out of range ($mn-$mx${allow_names:+ or names})"
          return
        fi
      fi
      if [[ "$part" == *-* ]] && [ "$numeric" = true ] && [ "${lo:-0}" -gt "${hi:-0}" ] 2>/dev/null; then
        err "$ctx  — $name: range '$lo-$hi' is reversed"
        return
      fi
      if [ -n "$step" ] && [ "$step" = 0 ]; then
        err "$ctx  — $name: step cannot be 0"
        return
      fi
    done
  }

  validate_field "minute"   "$F1" 0 59  no  '^$'
  validate_field "hour"     "$F2" 0 23  no  '^$'
  validate_field "dom"      "$F3" 1 31  no  '^$'
  validate_field "month"    "$F4" 1 12  yes '^(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)$'
  validate_field "weekday"  "$F5" 0 7   yes '^(sun|mon|tue|wed|thu|fri|sat)$'

  # ---- day-of-month + day-of-week OR semantics ----
  if [ "$F3" != "*" ] && [ "$F5" != "*" ]; then
    warn "$ctx  — both day-of-month and day-of-week restricted: runs when EITHER matches (OR, not AND)"
  fi

  # ---- Feb 30 style ----
  if [ "$F3" = "30" ] && [ "$F4" = "2" ]; then
    warn "$ctx  — Feb 30 never exists; job will never run"
  fi
  if [ "$F3" = "31" ] && [[ "$F4" =~ ^(4|6|9|11)$ ]]; then
    warn "$ctx  — month $F4 has 30 days; job will never run on the 31st"
  fi

  # ---- percent-sign trap ----
  unescaped_pct="$(printf '%s' "$cmd" | grep -o '%' | wc -l)"
  escaped_pct="$(printf '%s' "$cmd" | grep -o '%%' | wc -l)"
  if [ "$unescaped_pct" -gt "$((escaped_pct * 2))" ]; then
    warn "$ctx  — unescaped % in command: cron converts each % to a newline (escape as %%)"
  fi

  # ---- command quality ----
  if [ -z "${cmd// }/}" ]; then
    err "$ctx  — no command given"
    continue
  fi

  first="${cmd%% *}"
  case "$first" in
    cd|export|PATH=*)
      warn "$ctx  — '$first' as the command only affects that one line; put PATH= at the top of the crontab instead"
      ;;
  esac

  # relative command = likely PATH/cwd failure
  if [[ "$first" != /* && "$first" != *"/"* && "$first" != \\* ]]; then
    case "$first" in
      cd|export|flock|env|nice|ionice|nohup|sh|bash|dash) ;;
      *) warn "$ctx  — bare command '$first' relies on cron's narrow PATH; use an absolute path" ;;
    esac
  fi

  # no redirection at all -> silent job
  if [[ "$cmd" != *">"* ]]; then
    warn "$ctx  — no output redirection: output only reaches you if an MTA exists (usually none). Add >> /var/log/x.log 2>&1"
  fi

  # overlap risk: interval <= 5 min and no flock
  if [[ "$F1" == */* ]]; then
    step="${F1#*/}"
    if [[ "$step" =~ ^[0-9]+$ ]] && [ "$step" -le 5 ] && [[ "$cmd" != *flock* ]]; then
      warn "$ctx  — every ${step}min with no flock: overlapping runs possible if the job is slow"
    fi
  fi

  # DST-sensitive window (early-morning hours are where transitions happen)
  if [[ "$F2" =~ ^[123]$ ]] && [[ "$F1" =~ ^[0-9]+$ ]]; then
    warn "$ctx  — runs at 0${F2}:xx local time: spring-forward hour may be skipped, fall-back hour may run twice (consider TZ=UTC)"
  fi
done

echo
if [ "$ERRS" -eq 0 ]; then
  echo "OK — 0 errors, $WARNS warning(s)"
  exit 0
else
  echo "FAILED — $ERRS error(s), $WARNS warning(s)"
  exit 1
fi
