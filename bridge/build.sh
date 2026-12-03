#!/bin/sh
# Builds HeadBridge.app: a tiny menu-less Mac app that streams AirPods head motion to the local relay.
set -e
cd "$(dirname "$0")"
mkdir -p HeadBridge.app/Contents/MacOS
swiftc -O HeadBridge.swift -o HeadBridge.app/Contents/MacOS/HeadBridge
cp Info.plist HeadBridge.app/Contents/Info.plist
codesign --force --sign - HeadBridge.app     # ad-hoc sign so macOS can ask for Motion permission
echo "Built bridge/HeadBridge.app. Run it with: open bridge/HeadBridge.app"
