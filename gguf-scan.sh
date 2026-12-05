#!/usr/bin/env bash
# gguf-scan.sh <file.gguf|dir|hf-repo>... — scan-before-load gate.
# Every GGUF gets scanned with gguf-radar BEFORE first load; exit 1 unless ALL
# targets are CLEAN. Directories are expanded to *.gguf. Verdicts logged to
# ${GGUF_SCAN_LOG:-$XDG_STATE_HOME/gguf-scan.log} (default ~/.local/state/gguf-scan.log).
set -uo pipefail
LOG="${GGUF_SCAN_LOG:-$HOME/.local/state/gguf-scan.log}"
mkdir -p "$(dirname "$LOG")"
[ $# -ge 1 ] || { echo "usage: gguf-scan.sh <file.gguf|dir|hf-repo>..." >&2; exit 2; }
rc=0
targets=()
for t in "$@"; do
  if [ -d "$t" ]; then
    while IFS= read -r f; do targets+=("$f"); done < <(find "$t" -iname '*.gguf' | sort)
  else
    targets+=("$t")
  fi
done
[ ${#targets[@]} -gt 0 ] || { echo "no gguf targets" >&2; exit 2; }
for t in "${targets[@]}"; do
  out=$(gguf-radar scan "$t" 2>&1)
  v=$(printf '%s' "$out" | grep -oE 'MALICIOUS|SUSPICIOUS|ERROR|CLEAN' | head -1)
  printf '%s\t%s\t%s\n' "$(date -Is)" "${v:-ERROR}" "$t" >> "$LOG"
  printf '%s  %s\n' "${v:-ERROR}" "$t"
  [ "$v" = CLEAN ] || { rc=1; printf '%s\n' "$out" | tail -15; }
done
exit $rc
