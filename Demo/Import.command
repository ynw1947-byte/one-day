#!/bin/bash
set -eu
cd "$(dirname "$0")"
devices=$(xcrun simctl list devices booted | grep -c '(Booted)' || true)
if [ "$devices" != 1 ]; then
    echo 'Start exactly one iPhone simulator and try again.'
    exit 1
fi
xcrun simctl addmedia booted "$PWD"/Photos/day-*.jpg
echo 'Import complete. Check Photos in Simulator, then reopen the photo picker in One Day. Importing again may create duplicates.'
