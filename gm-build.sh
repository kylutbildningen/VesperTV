#!/usr/bin/env bash
# Bygger Vesper GM (APK) i Docker och installerar på TV-boxen om en adress ges.
#
#   ./gm-build.sh                       bara bygge
#   ./gm-build.sh 192.168.1.95:41927    bygge + adb install -r + start
#   GM_ABI=arm64-v8a GM_TARGET=android-arm64 ./gm-build.sh    mobil (arm64)
#   GM_INSTALL_ONLY=1 ./gm-build.sh 192.168.1.95:5555         installera senaste bygget utan att bygga om
#
# Installationen följer två regler:
#   - Box på hemmanätet: aldrig när något spelas. Skriptet avbryter (kod 3), väntar inte.
#   - Box över Tailscale (100.64.0.0/10): bara när trådlös felsökning är påslagen, och då även om
#     något spelas, för då är ägaren med och testar. Går den inte att nå: avbryt (kod 4).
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

if [ -z "${GM_INSTALL_ONLY:-}" ]; then
START=$(date +%s)
# Versionskoden måste öka för varje bygge, annars vägrar Android installera
# det ovanpå det gamla: byggets klockslag i minuter sedan 1970.
GM_BUILD_NUMBER="${GM_BUILD_NUMBER:-$(( START / 60 ))}"
echo "Versionskod: $GM_BUILD_NUMBER"
docker run --rm \
  -v "$REPO":/src -w /src \
  -v moonfin-gm-pub-cache:/root/.pub-cache \
  -v vesper-gm-gradle:/root/.gradle \
  -v moonfin-gm-android-sdk:/opt/android-sdk-linux \
  -e PUB_CACHE=/root/.pub-cache \
  -e VESPER_ABIS="$GM_ABI" -e GM_TARGET="$GM_TARGET" \
  -e GM_HUB_URL="$GM_HUB_URL" -e GM_HUB_REMOTE="$GM_HUB_REMOTE" \
  -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
  -e GM_BUILD_NUMBER="$GM_BUILD_NUMBER" \
  "$IMAGE" bash -c '
    set -euo pipefail
    trap "chown -R $HOST_UID:$HOST_GID /src; chmod 600 /src/android/key.properties /src/android/app/gm-release.keystore" EXIT
    git config --global --add safe.directory /src
    mkdir -p /root/.gradle
    cat > /root/.gradle/gradle.properties <<PROPS
org.gradle.jvmargs=-Xmx6G -XX:MaxMetaspaceSize=2G -XX:ReservedCodeCacheSize=512m
PROPS
    flutter build apk --release --target-platform "$GM_TARGET" \
      --build-number="$GM_BUILD_NUMBER" \
      --android-project-arg=vesperGm=true \
      --android-project-arg=wireguardAbis="$VESPER_ABIS" \
      --dart-define=VESPER_GM=true \
      --dart-define=GM_HUB_URL="$GM_HUB_URL" \
      --dart-define=GM_HUB_REMOTE="$GM_HUB_REMOTE"
  ' 2>&1 | sed -e "s#${GM_HUB_REMOTE}#<GM_HUB_REMOTE>#g"
END=$(date +%s)

echo
echo "Byggtid: $(( (END-START)/60 )) min $(( (END-START)%60 )) s"
# Byggets version, läst av gm-publicera.sh när bygget läggs bakom /v.
printf '{"code": %s, "name": "%s"}\n' "$GM_BUILD_NUMBER" \
  "$(sed -n 's/^version: *\([^+]*\).*/\1/p' pubspec.yaml)" > build/gm-version.json
fi
[ -f "$APK" ] || { echo "Saknar $APK: bygg först." >&2; exit 1; }
ls -lh "$APK" | awk '{print "APK: " $NF " (" $5 ")"}'

if [ -n "$TV_ADDR" ]; then
  ADB="${GM_ADB:-$HOME/moonfin-gm/gm-adb.sh}"
  "$ADB" connect "$TV_ADDR" || true
  # Tailscale-adress (100.64.0.0/10) = box på annan plats.
  REMOTE=0
  if [[ "$TV_ADDR" =~ ^100\.([0-9]+)\. ]] && (( BASH_REMATCH[1] >= 64 && BASH_REMATCH[1] <= 127 )); then REMOTE=1; fi
  # Installera bara när boxen är ledig. Upptagen är den när
  #  1. en app spelar enligt media_session (state 3),
  #  2. någon har ljudfokus (utom en app som är stängd, eller när hemskärmen ligger överst),
  #  3. ett ljudspår är igång (Vesper GM anmäler varken session eller fokus), eller
  #  4. spelarskärmen i Vesper GM eller Moonfin GM ligger framme, även pausad. Apparna har bara en
  #     aktivitet, så den känns igen på annat: Vesper håller skärmen tänd (KEEP_SCREEN_ON) bara i
  #     spelaren. Moonfin gör det i menyn också, men har en extra videoyta när spelaren är uppe.
  # Svarar inte boxen räknas den som upptagen. En upptagen box hemma installeras aldrig: skriptet
  # avbryter, så att man kan fråga i stället för att vänta.
  box_free() {
    local sessions audio windows focus surfaces tasks rows pkg
    sessions=$("$ADB" -s "$TV_ADDR" shell dumpsys media_session 2>/dev/null) || return 1
    audio=$("$ADB" -s "$TV_ADDR" shell dumpsys audio 2>/dev/null) || return 1
    windows=$("$ADB" -s "$TV_ADDR" shell dumpsys window 2>/dev/null) || return 1
    surfaces=$("$ADB" -s "$TV_ADDR" shell dumpsys SurfaceFlinger --list 2>/dev/null) || return 1
    [[ "$sessions" == *"MEDIA SESSION SERVICE"* && "$audio" == *"Audio Focus stack entries"* \
       && "$windows" == *"mCurrentFocus="* && -n "$surfaces" ]] || return 1
    grep -qE 'state=(PLAYING\(3\)|3,)' <<<"$sessions" && return 1
    grep -qE 'AudioTrack.*state:started' <<<"$audio" && return 1
    # Posterna i ljudfokusstacken ligger mellan de här två raderna
    audio="${audio#*Audio Focus stack entries}"
    if [[ "${audio%%No external focus policy*}" == *"pack:"* ]]; then
      # En stängd app (Sappa) kan behålla fokus i bakgrunden. Det räknas inte när hemskärmen ligger
      # överst, bortsett från skärmsläckaren, eller när appen inte har något fönster kvar. Annars kan
      # någon ha pausat: upptagen.
      tasks=$("$ADB" -s "$TV_ADDR" shell dumpsys activity activities 2>/dev/null) || return 1
      rows=$(grep -E '^  \* Task\{' <<<"$tasks" | grep -v ' type=dream ' || true)
      [[ "$rows" == *" type=home "* ]] || return 1
      if [[ "${rows%%$'\n'*}" != *" type=home "* ]]; then
        for pkg in $(grep -oE 'pack: [^ ]+' <<<"${audio%%No external focus policy*}" | cut -d' ' -f2); do
          grep -E 'Task\{|ActivityRecord\{' <<<"$tasks" | grep -qF "$pkg" && return 1
        done
      fi
    fi
    focus=$(grep 'mCurrentFocus=' <<<"$windows" || true)
    case "$focus" in
      *com.nox.nox_iptv.gm/*)
        ! awk '/Window #[0-9]+ Window/ {app = /com\.nox\.nox_iptv\.gm\//} app && /fl=.*KEEP_SCREEN_ON/ {hit = 1} END {exit !hit}' <<<"$windows" ;;
      *org.moonfin.androidtv.gm/*)
        [ "$(grep -cE 'SurfaceView\[org\.moonfin\.androidtv\.gm/.*\(BLAST\)' <<<"$surfaces" || true)" -le 1 ] ;;
    esac
  }
  if (( REMOTE )); then
    if [ "$("$ADB" -s "$TV_ADDR" get-state 2>/dev/null)" != "device" ]; then
      echo "Trådlös felsökning är avstängd på $TV_ADDR: installerar inte." >&2
      exit 4
    fi
    box_free || echo "Boxen spelar, men trådlös felsökning är på: installerar ändå."
  elif ! box_free; then
    echo "Boxen används ($(date +%H:%M)): installerar inte. Fråga innan nästa försök." >&2
    exit 3
  fi
  "$ADB" -s "$TV_ADDR" install -r "$REPO/$APK"
  "$ADB" -s "$TV_ADDR" shell monkey -p "$APP_ID" -c android.intent.category.LAUNCHER 1 >/dev/null
else
  echo "Ingen TV-adress angiven: hoppar över installationen."
fi
