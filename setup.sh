# ─────────────────────────────────────────────────────────────────────────────
# One-shot project setup for "DP Mart Online".
#
# Generates the native android/ + ios/ projects with your package id, applies
# the app name, and (when present) the launcher icon — all in one step.
#
#     sh setup.sh
#
# Then launch with:  flutter run
# ─────────────────────────────────────────────────────────────────────────────
set -e

ORG='com'
PROJECT='dpmartonline'
APP_NAME='DP Mart Online'

echo "> Generating android/ + ios/ (application id com.dpmartonline) ..."
flutter create --org "$ORG" --project-name "$PROJECT" --platforms=android,ios .

echo "> Resolving packages ..."
flutter pub get
echo "> Generating launcher icon ..."
dart run flutter_launcher_icons
echo "> Generating splash screen ..."
dart run flutter_native_splash:create

echo "> Applying app name \"$APP_NAME\" ..."
MANIFEST=android/app/src/main/AndroidManifest.xml
if [ -f "$MANIFEST" ]; then
  APP_NAME="$APP_NAME" perl -0pi -e 's/android:label="[^"]*"/android:label="$ENV{APP_NAME}"/' "$MANIFEST"
fi
PLIST=ios/Runner/Info.plist
if [ -f "$PLIST" ] && [ -x /usr/libexec/PlistBuddy ]; then
  /usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName $APP_NAME" "$PLIST" 2>/dev/null \
    || /usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string $APP_NAME" "$PLIST"
fi

echo ""
echo "Setup complete. Now run:  flutter run"
