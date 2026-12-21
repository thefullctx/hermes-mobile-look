#!/bin/bash
# Install in the existing source-managed Hermes Desktop using its own build command.
set -euo pipefail
fail() { printf '%s\n' "$*" >&2; exit 1; }
here="$(cd "$(dirname "$0")" && pwd -P)"
root="${HERMES_SOURCE:-${HERMES_HOME:-$HOME/.hermes}/hermes-agent}"
mode="${1:-install}"
case "$mode" in install|--check|--uninstall) ;; *) fail "Usage: install.sh [--check | --uninstall]" ;; esac
[[ $(uname -sm) == 'Darwin arm64' ]] || fail 'Requires an Apple Silicon Mac.'
cd "$root" || fail 'Hermes source checkout missing.'
[[ $(git rev-parse --show-toplevel) == "$(pwd -P)" ]] || fail 'Expected a Hermes checkout.'
revision=$(git rev-parse HEAD)
case "$revision" in
  5ed9f859d02d6cf711a23576700905dc7d913ae4|a6a705983d77be85fa50121eb5f7768f4f6c321d) ;;
  *) fail "Unsupported Hermes revision $revision. No changes made." ;;
esac
patch="$here/patches/${revision:0:10}.patch"
[[ -s $patch ]] || fail 'Missing Mobile look patch.'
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
trap 'undo || echo "Rollback failed. Inspect git status in $root." >&2' EXIT
"$cli" desktop --build-only --force-build
trap - EXIT
if [[ $mode == --uninstall ]]; then
  echo 'Removed Mobile look. Quit and reopen Hermes Desktop.'
else
  echo 'Quit and reopen Hermes Desktop. Enable Mobile look in Settings > Appearance.'
fi
