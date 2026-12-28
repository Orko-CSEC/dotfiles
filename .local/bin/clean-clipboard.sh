#!/usr/bin/env bash
# Clean plain-text clipboard entries automatically (strips \r, NBSP, zero-width chars, trailing newlines)
RAW=$(wl-paste -n -t text/plain 2>/dev/null) || exit 0
CLEAN=$(printf '%s' "$RAW" | tr -d '\r' | sed 's/\xc2\xa0/ /g; s/\xe2\x80\x8b//g')
if [ "$RAW" != "$CLEAN" ]; then
    printf '%s' "$CLEAN" | wl-copy -t text/plain
fi
