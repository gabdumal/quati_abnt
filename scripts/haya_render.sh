#!/usr/bin/env bash
# Renders citations or bibliography entries through a CSL style file.
#
# Usage:
#   haya_render.sh <bib-file> <key[,key2,...]|all> [csl-file] [input-format] [reference|citation]
#
# Arguments:
#   bib-file      Path to the .bib file
#   key(s)        Comma-separated list of entry keys, or 'all' for references
#   csl-file      Path to a .csl file (default: src/bibliography/bibliography_style.csl)
#   input-format  bibtex | biblatex | yaml  (default: biblatex)
#   output        reference (default) or citation
#
# Examples:
#   haya_render.sh bib.bib araki:2020:testes_de_software
#   haya_render.sh bib.bib all
#   haya_render.sh bib.bib araki:2020 /path/to/custom.csl biblatex reference
#   haya_render.sh bib.bib araki:2020,britannica:2023:go /path/to/custom.csl biblatex citation
set -euo pipefail

SCRIPT_DIR="$( cd "$(dirname "$0")" && pwd )"
DEFAULT_CSL="$SCRIPT_DIR/../src/bibliography/bibliography_style.csl"

if ! command -v hayagriva >/dev/null 2>&1; then
  echo "hayagriva not found in PATH" >&2
  exit 1
fi

if [ "$#" -lt 2 ]; then
  echo "Usage: $(basename "$0") <bib-file> <key[,key2,...]|all> [csl-file] [input-format=biblatex] [reference|citation]" >&2
  exit 1
fi

bibfile=$1
keys=$2
csl=${3:-$DEFAULT_CSL}
input_fmt=${4:-biblatex}
output=${5:-reference}

if [ ! -f "$bibfile" ]; then
  echo "Input file not found: $bibfile" >&2
  exit 1
fi

if [ ! -f "$csl" ]; then
  echo "CSL file not found: $csl" >&2
  exit 1
fi

case "$output" in
  reference)
    key_args=()
    if [ "$keys" != "all" ]; then
      key_args=(--key "$keys")
    fi
    hayagriva --format "$input_fmt" "${key_args[@]}" "$bibfile" reference --csl "$csl" -n
    ;;
  citation)
    if [ "$keys" = "all" ]; then
      echo "Citation output requires one or more explicit keys; 'all' is only valid for references." >&2
      exit 1
    fi
    hayagriva --format "$input_fmt" "$bibfile" cite --key "$keys" --csl "$csl"
    ;;
  *)
    echo "Unknown output '$output'; expected 'reference' or 'citation'." >&2
    exit 1
    ;;
esac
