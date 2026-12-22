#!/bin/zsh
# Builds IcyGlobe for distribution. One app, two editions (project.yml):
# IcyGlobeDirect (with Sparkle updates) for GitHub, IcyGlobe for the App Store.
#
#   scripts/release.sh direct      Developer ID build for the website and GitHub:
#                                  signed, notarized + stapled (if credentials
#                                  are saved), packaged as .dmg and .zip, plus
#                                  appcast.xml, the signed update feed.
#   scripts/release.sh appstore    Mac App Store package (.pkg) for Transporter,
#                                  or uploaded directly when an App Store Connect
#                                  API key is configured (see below).
#   scripts/release.sh upload      Archive and upload to App Store Connect using
#                                  the Apple account signed in to Xcode.
#   scripts/release.sh ios-upload  The iPhone and iPad app: archive into
#                                  "iOS version/AppStore/Archive.noindex" and upload
#                                  it the same way (same app record, same bundle ID).
#
# One-time setup, done by you (the script never handles passwords):
#   Notarization:  xcrun notarytool store-credentials icyweasel-notary \
#                  (the profile keeps the app's first name; it is only a label)
#                    --apple-id <your Apple ID> --team-id ZY74XX7D42
#                  (asks for an app-specific password from appleid.apple.com)
#   App Store:     sign in to Xcode > Settings > Accounts with the team's Apple ID,
#                  so Xcode can create the distribution certificates and profile.
#   Direct upload (optional): export ASC_KEY_ID, ASC_ISSUER_ID and ASC_KEY_PATH
#                  for an App Store Connect API key with the App Manager role.
set -euo pipefail
cd "${0:A:h}/.."

TEAM=ZY74XX7D42
NOTARY_PROFILE=${NOTARY_PROFILE:-icyweasel-notary}
VERSION=$(awk -F'"' '/MARKETING_VERSION/ {print $2; exit}' project.yml)
BUILD=$(awk -F'"' '/CURRENT_PROJECT_VERSION/ {print $2; exit}' project.yml)
OUT=build/release
APP_NAME="IcyGlobe"
PACKAGES=build/SourcePackages   # Sparkle, and its sign_update tool

archive() {  # $1: scheme, $2: archive path
  # Read Page Aloud's voice. A release never ships without it: if the
  # download or its checksum fails, so does the release.
  scripts/fetch-phonon.sh
  xcodegen generate >/dev/null
  rm -rf "$2"
  xcodebuild archive -project IcyGlobe.xcodeproj -scheme "$1" -configuration Release \
    -archivePath "$2" -destination "generic/platform=macOS" -clonedSourcePackagesDirPath "$PACKAGES" \
    DEVELOPMENT_TEAM=$TEAM CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY="Developer ID Application" \
    OTHER_CODE_SIGN_FLAGS=--timestamp | grep -E "error:|warning: .*sign|\*\* ARCHIVE" || true
  [[ -d "$2" ]] || { echo "Archive failed"; exit 1; }
  # Apple silicon only (ARCHS in project.yml).
  local archs="$(lipo -archs "$2/Products/Applications/$APP_NAME.app/Contents/MacOS/$APP_NAME")"
  [[ "$archs" == arm64 ]] || { echo "!! The Mac build must be arm64 only, but it is: $archs"; exit 1; }
}

# The App Store edition must not update itself (App Review 2.4.5): no Sparkle.
guard_appstore() {  # $1: archive
  local app="$1/Products/Applications/$APP_NAME.app"
  if [[ -e "$app/Contents/Frameworks/Sparkle.framework" ]] || /usr/libexec/PlistBuddy -c "Print :SUFeedURL" "$app/Contents/Info.plist" >/dev/null 2>&1; then
    echo "!! The App Store build contains the updater. Refusing to package it."; exit 1
  fi
}

notarize() {  # $1: file to submit
  if xcrun notarytool history --keychain-profile "$NOTARY_PROFILE" >/dev/null 2>&1; then
    xcrun notarytool submit "$1" --keychain-profile "$NOTARY_PROFILE" --wait
    return 0
  fi
  echo "!! Not notarized: no '$NOTARY_PROFILE' credentials saved (see setup at the top of this script)."
  return 1
}

direct() {
  local ARCHIVE=$OUT/$APP_NAME-Direct.xcarchive
  archive IcyGlobeDirect "$ARCHIVE"
  local dest=$OUT/direct
  rm -rf "$dest"
  xcodebuild -exportArchive -archivePath "$ARCHIVE" \
    -exportOptionsPlist scripts/ExportOptions-DeveloperID.plist -exportPath "$dest" | grep -E "error:|\*\* EXPORT" || true
  local app="$dest/$APP_NAME.app"
  codesign --verify --deep --strict "$app"
  [[ -d "$app/Contents/Frameworks/Sparkle.framework" ]] || { echo "!! The GitHub build has no updater."; exit 1; }
  local zip="$OUT/$APP_NAME-$VERSION.zip"
  ditto -c -k --keepParent "$app" "$zip"
  local notarized=0
  if notarize "$zip"; then
    xcrun stapler staple "$app" && notarized=1
    rm -f "$zip"; ditto -c -k --keepParent "$app" "$zip"   # re-zip with the ticket stapled
  fi

  # Drag-to-install disk image.
  local dmg="$OUT/$APP_NAME-$VERSION.dmg" stage="$OUT/dmg-stage"
  rm -rf "$stage" "$dmg"; mkdir -p "$stage"
  cp -R "$app" "$stage/"; ln -s /Applications "$stage/Applications"
  hdiutil create -volname "$APP_NAME" -srcfolder "$stage" -fs HFS+ -format UDZO -ov "$dmg" >/dev/null
  rm -rf "$stage"
  codesign --sign "Developer ID Application" --timestamp "$dmg"
  if (( notarized )) && notarize "$dmg"; then xcrun stapler staple "$dmg"; fi

  # Unversioned copy: the website links releases/latest/download/IcyGlobe.dmg,
  # and the update feed points at this release's copy.
  cp "$dmg" "$OUT/$APP_NAME.dmg"
  (cd "$OUT" && shasum -a 256 "${dmg:t}" "${zip:t}" > SHA256SUMS.txt)
  scripts/make-appcast.sh "$OUT/$APP_NAME.dmg" "$VERSION" "$BUILD"
  echo "\nBuilt:"; ls -lh "$dmg" "$zip" "$OUT/SHA256SUMS.txt" "$OUT/appcast.xml"
  spctl --assess --type execute -vv "$app" 2>&1 | head -3 || true
}

appstore() {
  local ARCHIVE=$OUT/$APP_NAME-AppStore.xcarchive
  archive IcyGlobe "$ARCHIVE"
  guard_appstore "$ARCHIVE"
  local dest=$OUT/appstore
  rm -rf "$dest"
  local auth=()
  if [[ -n "${ASC_KEY_ID:-}" && -n "${ASC_ISSUER_ID:-}" && -n "${ASC_KEY_PATH:-}" ]]; then
    auth=(-authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID" -authenticationKeyPath "$ASC_KEY_PATH")
  fi
  xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist scripts/ExportOptions-AppStore.plist \
    -exportPath "$dest" -allowProvisioningUpdates "${auth[@]}"
  echo "\nApp Store package:"; ls -lh "$dest"/*.pkg
  if (( ${#auth[@]} )); then
    xcrun altool --upload-package "$dest/$APP_NAME.pkg" --type macos \
      --apiKey "$ASC_KEY_ID" --apiIssuer "$ASC_ISSUER_ID"
  else
    echo "Upload it with Apple's Transporter app (drag the .pkg in), or set ASC_* and rerun."
  fi
}

upload() {
  local ARCHIVE=$OUT/$APP_NAME-AppStore.xcarchive
  archive IcyGlobe "$ARCHIVE"
  guard_appstore "$ARCHIVE"
  xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist scripts/ExportOptions-AppStoreUpload.plist \
    -exportPath "$OUT/appstore-upload" -allowProvisioningUpdates 2>&1 | grep -vE "Progress [0-9]+%|^\s*$|IDEDistribution"
}

ios_upload() {
  scripts/fetch-phonon.sh
  xcodegen generate >/dev/null
  local dir="iOS version/AppStore"
  local ARCHIVE="$dir/Archive.noindex/$APP_NAME.xcarchive"
  rm -rf "$ARCHIVE"
  # Automatic signing through the Apple account in Xcode: it makes the App Store
  # profile for the iOS app itself. (.noindex keeps Spotlight from listing it.)
  xcodebuild archive -project IcyGlobe.xcodeproj -scheme IcyGlobeiOS -configuration Release \
    -archivePath "$ARCHIVE" -destination "generic/platform=iOS" -clonedSourcePackagesDirPath "$PACKAGES" \
    -allowProvisioningUpdates DEVELOPMENT_TEAM=$TEAM CODE_SIGN_STYLE=Automatic \
    | grep -E "error:|warning: .*sign|\*\* ARCHIVE" || true
  [[ -d "$ARCHIVE" ]] || { echo "Archive failed"; exit 1; }
  # The iOS app must not carry the Mac's updater either.
  [[ ! -e "$ARCHIVE/Products/Applications/$APP_NAME.app/Frameworks/Sparkle.framework" ]] || { echo "!! Sparkle in the iOS build."; exit 1; }
  xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist scripts/ExportOptions-AppStoreUpload.plist \
    -exportPath "$dir/upload.noindex" -allowProvisioningUpdates 2>&1 | grep -vE "Progress [0-9]+%|^\s*$|IDEDistribution"
}

case "${1:-}" in
  direct)     direct ;;
  appstore)   appstore ;;
  upload)     upload ;;
  ios-upload) ios_upload ;;
  *) echo "usage: scripts/release.sh direct|appstore|upload|ios-upload"; exit 2 ;;
esac
