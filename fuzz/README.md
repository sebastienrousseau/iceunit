<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Fuzz Corpus

Seed corpus inputs replayed on every `make check` and CI run against the Go
fuzz targets in [`installer/fuzz_test.go`](../installer/fuzz_test.go):

- `pacman-lines.txt` -> `FuzzPacmanRegex`
- `ringlog-lines.txt` -> `FuzzRingLog`
- `cli-flags.txt` -> `FuzzHandleMetaFlags`

Run corpus replay locally:

```bash
make fuzz
```

Run active mutation fuzzing (for example 30 seconds per target):

```bash
make fuzz FUZZTIME=30s
```
