#!/bin/bash
set -eu
cd "$(dirname "$0")"
devices=$(xcrun simctl list devices booted | grep -c '(Booted)' || true)
if [ "$devices" != 1 ]; then
    echo '请先在 Simulator 里只启动一台 iPhone，再试一次。'
    exit 1
fi
xcrun simctl addmedia booted "$PWD"/Photos/day-*.jpg
echo '导入完成。请打开模拟器里的「照片」查看，然后重新打开「一日」的照片选择器。重复导入可能产生重复照片。'
