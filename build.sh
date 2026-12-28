#!/bin/sh
# Usage: sh build.sh <package> [label]
# Needs ANDROID_HOME and a JDK. On Windows, run it from Git Bash.
# Signs with the debug key unless KEYSTORE_FILE and KEYSTORE_PASSWORD are set.
set -eu
cd "$(dirname "$0")"

package=${1:?usage: sh build.sh <package> [label]}
label=${2:-Placeholder}
fail() { echo "error: $1" >&2; exit 1; }
# Whole-string matches: grep would accept a bad value if just one of its lines were valid.
case $package in
    *[!A-Za-z0-9_.]*) fail "invalid package name: $package" ;;
esac
echo "$package" | grep -qE '^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$' || fail "invalid package name: $package"
case $label in
    *[\<\>\&\"\\@?]*) fail 'the label cannot contain < > & " \ @ ?' ;;
esac

apk=$package.apk
keystore=${KEYSTORE_FILE:-$HOME/.android/debug.keystore}
export KEYSTORE_PASSWORD="${KEYSTORE_PASSWORD:-android}"
# Latest stable versions only: previews have a suffix, such as android-37.2-beta2.
tools=$(ls -d "$ANDROID_HOME"/build-tools/* | grep -E '/[0-9.]+$' | sort -V | tail -n 1)
platform=$(ls -d "$ANDROID_HOME"/platforms/android-* | grep -E '/android-[0-9.]+$' | sort -V | tail -n 1)

# CI runners have no debug key, so create the one Android Studio would.
if [ -z "${KEYSTORE_FILE:-}" ] && [ ! -f "$keystore" ]; then
    mkdir -p "$(dirname "$keystore")"
    keytool -genkeypair -keystore "$keystore" -storepass android -alias androiddebugkey \
        -keyalg RSA -keysize 2048 -validity 10950 -dname "CN=Android Debug,O=Android,C=US"
fi

trap 'rm -f AndroidManifest.xml unaligned.apk' EXIT
# Without hasCode="false", Android rejects an APK that has no classes.dex.
cat > AndroidManifest.xml <<EOF
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="$package"
    android:versionCode="2000000000"
    android:versionName="2000000000">
    <uses-sdk android:minSdkVersion="24" android:targetSdkVersion="34" />
    <application android:hasCode="false" android:label="$label" />
</manifest>
EOF

"$tools/aapt2" link -I "$platform/android.jar" --manifest AndroidManifest.xml -o unaligned.apk
"$tools/zipalign" -f 4 unaligned.apk "$apk"
# The jar, because the apksigner wrapper is a .bat on Windows.
java -jar "$tools/lib/apksigner.jar" sign --v4-signing-enabled false \
    --ks "$keystore" --ks-pass env:KEYSTORE_PASSWORD "$apk"
java -jar "$tools/lib/apksigner.jar" verify --print-certs "$apk"
ls -l "$apk"
