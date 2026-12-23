#!/bin/bash
# Install in the existing source-managed Hermes Desktop using its own build command.
# Parse the full script before making any changes when it arrives over a pipe.
main() {
  set -euo pipefail
  fail() { printf '%s\n' "$*" >&2; exit 1; }
  here=''
  if [[ -n ${BASH_SOURCE[0]:-} ]]; then
    here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
  fi
  root="${HERMES_SOURCE:-${HERMES_HOME:-$HOME/.hermes}/hermes-agent}"
  mode="${1:-install}"
  case "$mode" in install|--check|--uninstall) ;; *) fail "Usage: install.sh [--check | --uninstall]" ;; esac
  [[ $(uname -sm) == 'Darwin arm64' ]] || fail 'Requires an Apple Silicon Mac.'
  cd "$root" || fail 'Hermes source checkout missing.'
  [[ $(git rev-parse --show-toplevel) == "$(pwd -P)" ]] || fail 'Expected a Hermes checkout.'
  revision=$(git rev-parse HEAD)
  case "$revision" in
    5ed9f859d02d6cf711a23576700905dc7d913ae4) digest=cf6a2c81726863d3ad33a964f2c4c96574b70759f1a582e78a4a414527940107 ;;
    a6a705983d77be85fa50121eb5f7768f4f6c321d) digest=b9982a4952ab1bcd6fee16786f49f3885640f6f9fa4ed49fed6d965b322f2d2d ;;
    064c0c9df2d1df27a813b5978bcd11fd757dcb2d) digest=72fe7d63210a944a78efce3292c693ddcfe69bd2474622984c7ffdfd7db7b696 ;;
    *) fail "Unsupported Hermes revision $revision. No changes made." ;;
  esac
  file="patches/${revision:0:10}.patch"
  tmp=''
  rollback=0
  cleanup() {
    if [[ $rollback == 1 ]]; then
      undo || echo "Rollback failed. Inspect git status in $root." >&2
    fi
    if [[ -n $tmp ]]; then rm -f "$tmp"; fi
  }
  trap cleanup EXIT
  if [[ -n $here ]]; then
    patch="$here/$file"
  else
    repo=thefullctx/hermes-mobile-look
    ref=ae52eee903181c5d24e4006f18cb860daafc114c
    tmp=$(mktemp "${TMPDIR:-/tmp}/hermes-mobile-look.XXXXXXXX")
    patch=$tmp
    if ! curl -fsSL "https://raw.githubusercontent.com/$repo/$ref/$file" -o "$patch" 2>/dev/null; then
      command -v gh >/dev/null || fail 'Cannot download the patch. Check network and repository access.'
      gh api -H 'Accept: application/vnd.github.raw+json' "repos/$repo/contents/$file?ref=$ref" > "$patch"
    fi
  fi
  [[ -s $patch ]] || fail 'Missing Mobile look patch.'
  actual=$(shasum -a 256 "$patch")
  [[ ${actual%% *} == "$digest" ]] || fail 'Mobile look patch checksum mismatch. No changes made.'
  cli="$root/.hermes/bin/hermes"
  [[ -x $cli ]] || cli="$root/venv/bin/hermes"
  [[ -x $cli ]] || fail 'Cannot find the Hermes CLI inside this installation.'
  apply() { git apply "$@" "$patch"; }
  if apply --reverse --check 2>/dev/null; then
    if [[ $mode != --uninstall ]]; then echo 'Mobile look patch already present.'; exit 0; fi
    change() { apply --reverse; }
    undo() { apply; }
  else
    [[ $mode != --uninstall ]] || fail 'No matching installation to remove.'
    [[ -z $(git status --porcelain --untracked-files=normal) ]] || fail 'Local changes detected. No changes made.'
    apply --check
    change() { apply; }
    undo() { apply --reverse; }
  fi
  if [[ $mode == --check ]]; then echo "Compatible source revision $revision"; exit 0; fi
  change
  rollback=1
  "$cli" desktop --build-only --force-build
  rollback=0
  if [[ $mode == --uninstall ]]; then
    echo 'Removed Mobile look. Quit and reopen Hermes Desktop.'
  else
    echo 'Quit and reopen Hermes Desktop. Enable Mobile look in Settings > Appearance.'
  fi
}

main "$@"
