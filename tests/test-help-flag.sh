#!/bin/sh
output=$("$GLUMI" -h 2>&1)
rc=$?
[ $rc -eq 0 ] || { echo "Exit code $rc, expected 0"; exit 1; }
echo "$output" | grep -q "Usage:" || { echo "No usage text"; exit 1; }
echo "$output" | grep -q "\-\-preview" || { echo "Missing --preview in help"; exit 1; }
echo "$output" | grep -q "\-\-destroy" || { echo "Missing --destroy in help"; exit 1; }
