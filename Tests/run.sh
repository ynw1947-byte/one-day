#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -f "$work/people-tests"; rmdir "$work"' EXIT
swiftc Solo/Services/TextDraft.swift Solo/Services/PeopleSummary.swift Tests/PeopleSummaryTests.swift -o "$work/people-tests"
"$work/people-tests"
