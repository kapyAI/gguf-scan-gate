# gguf-scan-gate

Scan-before-load gate for GGUF model files.

Every downloaded GGUF gets scanned for supply-chain tampering **before** the
first load. This is a thin wrapper around
[gguf-radar](https://pypi.org/project/gguf-radar/) that adds what the scanner
itself doesn't: multi-target handling, directory expansion, a persistent verdict
log, and a hard non-zero exit unless **every** target is `CLEAN` — so it drops
into automation as a gate, not advice.

## Usage

```bash
gguf-scan.sh ~/models/foo.gguf                 # one file
gguf-scan.sh ~/models/                         # every *.gguf under a directory
gguf-scan.sh huihui-ai/Some-Model-GGUF        # HF repo (scanned pre-download)
```

Exit codes: `0` all CLEAN · `1` any non-CLEAN verdict (details printed) · `2` bad
usage / no targets.

Verdicts are appended to `${GGUF_SCAN_LOG:-~/.local/state/gguf-scan.log}`
(one tab-separated line per target: ISO timestamp, verdict, target).

## Install

```bash
pipx install gguf-radar          # the actual scanner
install -m 0755 gguf-scan.sh ~/.local/bin/gguf-scan
```

## Why

Re-quanter repos on model hubs are a real supply-chain surface: a GGUF is a
serialized binary format with executable-adjacent metadata, and "it's just
weights" is not a review. The gate makes review the default path for every
model that touches the box — the same discipline as AV before first exec,
adapted to model files.

MIT
