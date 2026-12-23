#!/usr/bin/env bash
# File operations for the laptop-handoff skill. The same commands work on both machines: on the
# Mac, every command except send and wait runs on the laptop's Ubuntu over SSH.
set -euo pipefail
shopt -s inherit_errexit 2>/dev/null || true

# The laptop's copy, written for the far end: PowerShell leaves a single-quoted $HOME alone, so
# Ubuntu's shell expands it. A bare ~ would become the Windows home first.
remote_self="'\$HOME/.agents/skills/laptop-handoff/handoff.sh'"

usage() {
  cat <<'EOF'
handoff.sh list [STATUS]           handoffs in from-mac, with status, created date and attachments
handoff.sh status NAME             print the handoff's status
handoff.sh show NAME               print the handoff's file and its attachments' paths
handoff.sh set NAME STATUS [NOTE]  move a handoff to its next status
handoff.sh sweep                   delete resolved handoffs and their attachments
handoff.sh send FILE [ATTACH...]   Mac: scan for work content, then copy to from-mac
handoff.sh wait NAME               Mac: check every 2 minutes until ready-for-mac or blocked
NAME is the file name, with or without .txt. Statuses, in order: ready-for-wsl, claimed-by-wsl,
ready-for-mac or blocked, resolved.
EOF
}

die() { echo "!! $*" >&2; exit 1; }

name_of() {
  local n
  n=$(basename "${1:?a handoff name is required}" .txt)
  [[ $n =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "'$n' isn't a handoff name: lowercase letters, digits and dashes, like personal-site-vercel-setup-2026-12-23"
  printf '%s' "$n"
}

is_handoff() { [ "$(head -n 1 "$1" | tr -d '\r')" = laptop-handoff ]; }
header() { head -n 8 "$1" | tr -d '\r' | sed -n "s/^$2: //p" | head -n 1; }
status_of() { header "$1" Status | cut -d ' ' -f 1; }

cmd=${1:-help}

# The Mac runs everything but send and wait on the laptop. Arguments go on stdin, NUL-separated,
# so a note with spaces or quotes survives PowerShell and wsl.exe on the way.
if [ "$(uname)" = Darwin ] && [[ $cmd != send && $cmd != wait && $cmd != help ]]; then
  printf '%s\0' "$@" | ssh -o ConnectTimeout=10 -o ServerAliveInterval=15 -o ServerAliveCountMax=2 \
    personal-laptop "wsl -d Ubuntu --shell-type login -- $remote_self --stdin-args"
  exit
fi
if [ "$cmd" = --stdin-args ]; then
  args=()
  while IFS= read -r -d '' a; do args+=("$a"); done
  set -- "${args[@]}"
  cmd=${1:-help}
fi

if [ "$(uname)" = Linux ]; then
  win_path() { wslpath "$(powershell.exe -NoProfile -Command "[Environment]::GetFolderPath('$1')" | tr -d '\r')"; }
  dir="$(win_path Desktop)/from-mac"
  transfer="$(win_path UserProfile)/transfer"
fi

file_of() {
  local n f
  n=$(name_of "$1") || exit 1
  f="$dir/$n.txt"
  [ -f "$f" ] && is_handoff "$f" || die "no handoff named $n in $dir"
  printf '%s' "$f"
}

case $cmd in
  list)
    want=${2:-}
    n=0
    for f in "$dir"/*.txt; do
      [ -f "$f" ] && is_handoff "$f" || continue
      s=$(status_of "$f")
      [ -z "$want" ] || [ "$s" = "$want" ] || continue
      a=0
      [ -d "${f%.txt}" ] && a=$(find "${f%.txt}" -type f | wc -l | tr -d ' ')
      printf '%s  %s  created %s  attachments: %s\n' "$(basename "$f" .txt)" "$s" "$(header "$f" Created)" "$a"
      n=$((n + 1))
    done
    echo "handoffs${want:+ at $want}: $n"
    ;;
  status)
    f=$(file_of "${2:-}")
    status_of "$f"
    ;;
  show)
    f=$(file_of "${2:-}")
    cat "$f"
    echo
    echo "File: $f"
    if [ -d "${f%.txt}" ]; then
      echo "Attachments:"
      find "${f%.txt}" -type f | sort
    else
      echo "Attachments: none"
    fi
    ;;
  set)
    f=$(file_of "${2:-}")
    to=${3:?a status is required}
    note=${4:-}
    from=$(status_of "$f")
    case "$from>$to" in
      'ready-for-wsl>claimed-by-wsl' | 'claimed-by-wsl>ready-for-mac' | 'claimed-by-wsl>blocked' | \
        'ready-for-mac>resolved' | 'blocked>resolved') ;;
      *) die "$(basename "$f" .txt) is $from, so it can't move to $to. Order: ready-for-wsl, claimed-by-wsl, ready-for-mac or blocked, resolved." ;;
    esac
    line="Status: $to $(date +%F)${note:+ ($note)}"
    tmp="$f.tmp"
    awk -v l="$line" '!done && /^Status: / {print l; done = 1; next} {print}' "$f" >"$tmp"
    mv "$tmp" "$f"
    echo "$(basename "$f" .txt): $from -> $to"
    ;;
  sweep)
    n=0
    for f in "$dir"/*.txt; do
      [ -f "$f" ] && is_handoff "$f" && [ "$(status_of "$f")" = resolved ] || continue
      rm -f "$f"
      rm -rf "${f%.txt}"
      echo "deleted $(basename "$f" .txt)"
      n=$((n + 1))
    done
    echo "resolved handoffs deleted: $n"
    ;;
  accept)
    # Called by send: move a handoff from the transfer folder into from-mac.
    n=$(name_of "${2:-}")
    [ -f "$transfer/$n.txt" ] || die "$n.txt isn't in $transfer"
    if [ -e "$dir/$n.txt" ]; then
      rm -rf "${transfer:?}/$n.txt" "${transfer:?}/$n"
      die "$n.txt is already in $dir; pick another name"
    fi
    mkdir -p "$dir"
    mv "$transfer/$n.txt" "$dir/"
    [ ! -d "$transfer/$n" ] || mv "$transfer/$n" "$dir/"
    echo "sent $n to $dir"
    ;;
  send)
    [ "$(uname)" = Darwin ] || die "send runs on the Mac"
    brief=${2:?the handoff file is required}
    shift 2
    n=$(name_of "$brief")
    [ -f "$brief" ] && is_handoff "$brief" || die "$brief doesn't start with the laptop-handoff header"
    [ "$(status_of "$brief")" = ready-for-wsl ] || die "$brief's Status must be ready-for-wsl"
    rules="$HOME/.config/gitleaks/work.toml"
    [ -f "$rules" ] || die "no work rules at $rules, so the work-content scan can't run"
    stage=$(mktemp -d)
    trap 'rm -rf "$stage"' EXIT
    cp "$brief" "$stage/$n.txt"
    if [ $# -gt 0 ]; then
      mkdir "$stage/$n"
      for a in "$@"; do
        [ -f "$a" ] || die "attachment $a isn't a file"
        cp "$a" "$stage/$n/"
      done
    fi
    gitleaks dir --redact --no-banner --config "$rules" "$stage" >&2 ||
      die "the work-content scan found something above, so nothing was copied. Show the dev the finding."
    echo "work-content scan clean: $n.txt, attachments: $#"
    ! "$0" status "$n" >/dev/null 2>&1 || die "$n is already in from-mac; pick another name"
    scp -q -r "$stage"/* personal-laptop:transfer/
    "$0" accept "$n"
    ;;
  wait)
    [ "$(uname)" = Darwin ] || die "wait runs on the Mac"
    n=$(name_of "${2:-}")
    end=$((SECONDS + 110 * 60))
    while :; do
      s=$("$0" status "$n" 2>/dev/null || true)
      case $s in
        ready-for-mac | blocked) echo "$n is $s"; exit 0 ;;
      esac
      if [ $SECONDS -ge $end ]; then
        echo "$n is still ${s:-unreachable} after 110 minutes; run wait again"
        exit 2
      fi
      sleep 120
    done
    ;;
  help | -h | --help) usage ;;
  *) usage >&2; exit 1 ;;
esac
