#!/usr/bin/env bash
# Build APK debug arm64 de MI CASA, dans l'environnement contraint de cette
# machine (disque projet 9,8 Go) :
#  - caches Gradle/Pub sur /tmp (disque séparé, ~11 Go libres)
#  - heap Gradle 2 Go / 1 worker (voir android/gradle.properties)
#  - purge préventive des transforms Gradle (cause des échecs disque répétés)
# Usage : bash scripts/build_apk.sh
set -euo pipefail
cd "$(dirname "$0")/.."

export PATH="$HOME/development/flutter/bin:$PATH"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/android-sdk}"
export JAVA_HOME="${JAVA_HOME:-/nix/store/5badkg3gmzg1c29akwglknkizfg6zj0g-openjdk-17.0.17+8}"
export GRADLE_USER_HOME="/tmp/opencode/gradle-home"
export PUB_CACHE="/tmp/opencode/pub-cache"

(cd android && ./gradlew --stop) >/dev/null 2>&1 || true
rm -rf "$GRADLE_USER_HOME/caches/8.12/transforms" \
       "$GRADLE_USER_HOME/caches/8.12/generated-gradle-jars" \
       build/app/intermediates/stripped_native_libs || true

flutter pub get
flutter build apk --debug --target-platform android-arm64
cp build/app/outputs/flutter-apk/app-debug.apk app-android-arm64-debug.apk
echo "APK copié : app-android-arm64-debug.apk"
df -h . | tail -1
