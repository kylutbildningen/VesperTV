#!/usr/bin/env bash
# Bygger Vesper GM (APK) i Docker och installerar på TV-boxen om en adress ges.
#
#   ./gm-build.sh                       bara bygge
#   ./gm-build.sh 192.168.1.95:41927    bygge + adb install -r + start
#   GM_ABI=arm64-v8a GM_TARGET=android-arm64 ./gm-build.sh    mobil (arm64)
#
# Signeringsnyckeln ligger utanför repot och skrivs aldrig ut:
#   ~/moonfin-gm-keys/gm.keystore + password.txt   signering
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TV_ADDR="${1:-${TV_ADDR:-}}"
GM_HUB_URL="${GM_HUB_URL:-http://192.168.1.194:8091}"
# Publik adress utan nyckel: appen loggar in med enhetskod och får en egen token.
GM_HUB_REMOTE="${GM_HUB_REMOTE:-https://epg.goldenmonkey.tv}"
# TV-boxen är armeabi-v7a: bara den processortypen i APK:n, så blir den mindre.
GM_ABI="${GM_ABI:-armeabi-v7a}"
GM_TARGET="${GM_TARGET:-android-arm}"
IMAGE="${GM_IMAGE:-moonfin-gm-flutter:3.47.9}"
KEYS="${GM_KEYS:-$HOME/moonfin-gm-keys}"
APK="build/app/outputs/flutter-apk/app-release.apk"
APP_ID="com.nox.nox_iptv.gm"

cd "$REPO"
[ -f "$KEYS/gm.keystore" ] && [ -f "$KEYS/password.txt" ] || { echo "Saknar $KEYS/gm.keystore eller password.txt" >&2; exit 1; }
# Signering med den fasta GM-nyckeln. Båda filerna står i .gitignore. Sökvägen är
# containerns (/src): tilläggsmodulerna läser samma fil från sina egna mappar.
( umask 077
  cp "$KEYS/gm.keystore" android/app/gm-release.keystore
  PW="$(tr -d '\r\n' < "$KEYS/password.txt")"
  printf 'storeFile=/src/android/app/gm-release.keystore\nstorePassword=%s\nkeyAlias=gm\nkeyPassword=%s\n' "$PW" "$PW" > android/key.properties )

START=$(date +%s)
docker run --rm \
  -v "$REPO":/src -w /src \
  -v moonfin-gm-pub-cache:/root/.pub-cache \
  -v vesper-gm-gradle:/root/.gradle \
  -v moonfin-gm-android-sdk:/opt/android-sdk-linux \
  -e PUB_CACHE=/root/.pub-cache \
  -e VESPER_ABIS="$GM_ABI" -e GM_TARGET="$GM_TARGET" \
  -e GM_HUB_URL="$GM_HUB_URL" -e GM_HUB_REMOTE="$GM_HUB_REMOTE" \
  -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
  "$IMAGE" bash -c '
    set -euo pipefail
    trap "chown -R $HOST_UID:$HOST_GID /src; chmod 600 /src/android/key.properties /src/android/app/gm-release.keystore" EXIT
    git config --global --add safe.directory /src
    mkdir -p /root/.gradle
    cat > /root/.gradle/gradle.properties <<PROPS
org.gradle.jvmargs=-Xmx6G -XX:MaxMetaspaceSize=2G -XX:ReservedCodeCacheSize=512m
PROPS
    flutter build apk --release --target-platform "$GM_TARGET" \
      --android-project-arg=vesperGm=true \
      --android-project-arg=wireguardAbis="$VESPER_ABIS" \
      --dart-define=VESPER_GM=true \
      --dart-define=GM_HUB_URL="$GM_HUB_URL" \
      --dart-define=GM_HUB_REMOTE="$GM_HUB_REMOTE"
  ' 2>&1 | sed -e "s#${GM_HUB_REMOTE}#<GM_HUB_REMOTE>#g"
END=$(date +%s)

echo
echo "Byggtid: $(( (END-START)/60 )) min $(( (END-START)%60 )) s"
ls -lh "$APK" | awk '{print "APK: " $NF " (" $5 ")"}'

if [ -n "$TV_ADDR" ]; then
  ADB="${GM_ADB:-$HOME/moonfin-gm/gm-adb.sh}"
  "$ADB" connect "$TV_ADDR"
  # Installera bara när boxen är ledig, alltså när ingen app spelar (media_session i state 3), har
  # ljudfokus eller har ett ljudspår igång. Det sista behövs: Vesper GM anmäler varken session eller
  # fokus. Vilken app som ligger framme spelar ingen roll. Svarar inte boxen räknas den som upptagen. Annars: vänta och försök igen var tionde minut (GM_WAIT_MIN ändrar det).
  box_free() {
    local sessions audio
    sessions=$("$ADB" -s "$TV_ADDR" shell dumpsys media_session 2>/dev/null) || return 1
    audio=$("$ADB" -s "$TV_ADDR" shell dumpsys audio 2>/dev/null) || return 1
    [[ "$sessions" == *"MEDIA SESSION SERVICE"* && "$audio" == *"Audio Focus stack entries"* ]] || return 1
    grep -qE 'state=(PLAYING\(3\)|3,)' <<<"$sessions" && return 1
    grep -qE 'AudioTrack.*state:started' <<<"$audio" && return 1
    # Posterna i ljudfokusstacken ligger mellan de här två raderna
    audio="${audio#*Audio Focus stack entries}"
    [[ "${audio%%No external focus policy*}" != *"pack:"* ]]
  }
  until box_free; do
    echo "Boxen används ($(date +%H:%M)): väntar ${GM_WAIT_MIN:-10} min innan nästa försök."
    sleep $(( ${GM_WAIT_MIN:-10} * 60 ))
  done
  "$ADB" -s "$TV_ADDR" install -r "$REPO/$APK"
  "$ADB" -s "$TV_ADDR" shell monkey -p "$APP_ID" -c android.intent.category.LAUNCHER 1 >/dev/null
else
  echo "Ingen TV-adress angiven: hoppar över installationen."
fi
