#!/usr/bin/env bash
set -euo pipefail

makefile="${1:-Makefile}"
if [[ ! -f "$makefile" ]]; then
  echo "ERROR: Makefile not found: $makefile"
  exit 2
fi

version="$(sed -nE 's/^VERSION[[:space:]]*=[[:space:]]*([0-9]+).*$/\\1/p' "$makefile" | head -n1)"
patchlevel="$(sed -nE 's/^PATCHLEVEL[[:space:]]*=[[:space:]]*([0-9]+).*$/\\1/p' "$makefile" | head -n1)"
sublevel="$(sed -nE 's/^SUBLEVEL[[:space:]]*=[[:space:]]*([0-9]+).*$/\\1/p' "$makefile" | head -n1)"

if [[ -z "$version" || -z "$patchlevel" || -z "$sublevel" ]]; then
  echo "WARNING: Could not parse all Linux version fields; inspect source build metadata manually."
  exit 0
fi

source_version="${version}.${patchlevel}.${sublevel}"
echo "Parsed source Linux version: ${source_version}"
echo "Target reported Linux version: 6.6.118"

if [[ "$source_version" != "6.6.118" ]]; then
  echo "WARNING: Source version does not match the reported target kernel."
  echo "STOP: Do not compile or flash using this source without verified vendor integration and ABI/KMI compatibility."
  exit 1
fi

echo "Version string matches 6.6.118; this alone does NOT prove ABI/KMI or module compatibility."
