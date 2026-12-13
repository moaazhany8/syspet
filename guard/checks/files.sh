#!/usr/bin/env bash
# Purpose: GUARD DOG check 2 - file integrity. Hash the watched files once (baseline), then report
#          every file that is added, modified or removed. Same idea as AIDE / Tripwire.
# Library: sourced by guard.sh. Baseline: $BASELINE_DIR/hashes.txt ("sha256  /path" per line).
# Owner:   guard dog

# list_hashes: "hash  path" for each watched file. A watched directory counts as its files (1 level).
list_hashes() {
  local w f
  for w in $WATCH_FILES; do
    if [[ -d $w ]]; then
      for f in "$w"/*; do [[ -f $f && -r $f ]] && sha256sum "$f"; done
    elif [[ -f $w && -r $w ]]; then
      sha256sum "$w"
    fi
  done | sort -k2
}

accept_files() {
  mkdir -p "$BASELINE_DIR"; list_hashes > "$BASELINE_DIR/hashes.txt"
  log "file baseline saved ($(wc -l < "$BASELINE_DIR/hashes.txt" | tr -d ' ') files)"
}

check_files() {
  local base="$BASELINE_DIR/hashes.txt" kind path
  [[ -f $base ]] || { accept_files; return 0; }
  # Identify the baseline by filename: NR==FNR fails when the baseline contains no rows.
  while read -r kind path; do
    emit files "file $kind: $path"
  done < <(awk 'FILENAME == ARGV[1] { b[$2] = $1; next } { c[$2] = $1 }
       END { for (p in c) { if (!(p in b)) print "added", p; else if (b[p] != c[p]) print "modified", p }
             for (p in b) if (!(p in c)) print "removed", p }' "$base" <(list_hashes) | sort)
}
