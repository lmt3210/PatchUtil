#!/bin/bash

VERSION=$(cat PatchUtil.xcodeproj/project.pbxproj | \
          grep -m1 'MARKETING_VERSION' | cut -d'=' -f2 | \
          tr -d ';' | tr -d ' ')
ARCHIVE_DIR=/Users/Larry/Library/Developer/Xcode/Archives/CommandLine

rm -f make.log
touch make.log
rm -rf build

echo "Building PatchUtil" 2>&1 | tee -a make.log

xcodebuild -project PatchUtil.xcodeproj clean 2>&1 | tee -a make.log
xcodebuild -project PatchUtil.xcodeproj \
    -scheme "PatchUtil" -archivePath PatchUtil.xcarchive \
    archive 2>&1 | tee -a make.log

rm -rf ${ARCHIVE_DIR}/PatchUtil-v${VERSION}.xcarchive
cp -rf PatchUtil.xcarchive ${ARCHIVE_DIR}/PatchUtil-v${VERSION}.xcarchive

