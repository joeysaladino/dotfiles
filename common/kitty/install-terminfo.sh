#!/usr/bin/env bash
# Install kitty's xterm-kitty terminfo into a remote account's ~/.terminfo,
# so plain `ssh` (not just `kitten ssh`) works there. Run from the local
# machine, inside kitty, once per remote account. No sudo is used.
#
# Usage: install-terminfo.sh user@host [user@host ...]
#
# Requires `infocmp` and `ssh` locally, and `tic` on the remote host.
# For a system-wide install (including for root/sudo), install the
# distribution's kitty-terminfo package on the remote host instead.
set -euo pipefail

if [[ ${1:-} == --help ]]; then
  printf 'Usage: %s user@host [user@host ...]\nInstall xterm-kitty terminfo into each remote account ~/.terminfo.\n' "${0##*/}"
  exit 0
fi
[[ $# -ge 1 ]] || {
  printf 'Usage: %s user@host [user@host ...]\n' "${0##*/}" >&2
  exit 1
}
command -v infocmp >/dev/null || { printf '%s: infocmp not found locally.\n' "${0##*/}" >&2; exit 1; }
command -v ssh >/dev/null || { printf '%s: ssh not found locally.\n' "${0##*/}" >&2; exit 1; }

status=0
for host in "$@"; do
  [[ -n $host && $host != -* ]] || { printf '%s: invalid host: %s\n' "${0##*/}" "$host" >&2; status=1; continue; }
  printf 'Installing xterm-kitty terminfo for %s...\n' "$host"
  if ! infocmp -a xterm-kitty | ssh "$host" 'tic -x -o ~/.terminfo /dev/stdin'; then
    printf '%s: install failed for %s; the remote account likely lacks `tic` (ncurses). Try `kitten ssh %s` instead.\n' "${0##*/}" "$host" "$host" >&2
    status=1
    continue
  fi
  if ssh "$host" 'infocmp -x xterm-kitty >/dev/null 2>&1'; then
    printf 'Verified xterm-kitty terminfo for %s.\n' "$host"
  else
    printf '%s: installed but verification failed for %s.\n' "${0##*/}" "$host" >&2
    status=1
  fi
done
exit "$status"
