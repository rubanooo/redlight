#!/usr/bin/env bash
# Tekent het icoon opnieuw en maakt er Assets.car en Redlight.icns van. Vereist Xcode.
set -euo pipefail
cd "$(dirname "$0")"
swift icon.swift Redlight.icon/Assets
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
xcrun actool "$PWD/Redlight.icon" --compile "$work" --app-icon Redlight --platform macosx \
    --minimum-deployment-target 14.0 --optimization space --output-partial-info-plist "$work/info.plist" \
    --errors --warnings --output-format human-readable-text
cp "$work/Assets.car" "$work/Redlight.icns" .
