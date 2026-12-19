#!/usr/bin/env bash
# Lägger det senaste bygget av Vesper GM bakom /v på hubben, med uppgifterna som appen läser
# för att hitta en uppdatering (/enhet/version): versionskod, namn, sha256, storlek och
# nyheterna ur gm-nyheter.json (uppdateras i samma commit som ändringen).
#
#   ./gm-publicera.sh            lägger ut build/app/outputs/flutter-apk/app-release.apk
#
# APK:n läggs ut först under ett tillfälligt namn och byts sedan in, och nedladdningen via /v
# jämförs med filens sha256. Stämmer något inte annonseras ingen uppdatering (hubben kräver
# att uppgifterna hör till filen som ligger ute).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO"
APK="build/app/outputs/flutter-apk/app-release.apk"
VER="build/gm-version.json"
HUB="${GM_HUB_CONTAINER:-epg-hub}"
DIR="${GM_HUB_DIR:-/data/hub/ladda}"
URL="${GM_HUB_URL:-http://192.168.1.194:8091}/v"

[ -f "$APK" ] && [ -f "$VER" ] || { echo "Saknar $APK eller $VER: bygg först." >&2; exit 1; }
[ "$VER" -nt "$APK" ] || [ "$(( $(stat -c %Y "$APK") - $(stat -c %Y "$VER") ))" -lt 60 ] || {
  echo "$VER hör inte till $APK: bygg om." >&2; exit 1; }

SUM="$(sha256sum "$APK" | cut -d' ' -f1)"
SIZE="$(stat -c %s "$APK")"
TMP="$(mktemp)"; trap 'rm -f "$TMP"' EXIT
python3 - "$VER" gm-nyheter.json "$SUM" "$SIZE" > "$TMP" <<'PY'
import json, sys
ver = json.load(open(sys.argv[1], encoding="utf-8"))
news = json.load(open(sys.argv[2], encoding="utf-8"))
for lang in ("sv", "en", "es"):
    rows = news.get(lang)
    if not isinstance(rows, list) or not rows or not all(isinstance(r, str) and r.strip() for r in rows):
        sys.exit(f"gm-nyheter.json: nyheter saknas på {lang}")
print(json.dumps({"code": int(ver["code"]), "name": str(ver["name"]), "sha256": sys.argv[3],
                  "size": int(sys.argv[4]), "news": {k: news[k] for k in ("sv", "en", "es")}},
                 ensure_ascii=False, indent=1))
PY

# Uppgifterna tas bort först: under bytet annonseras då ingenting.
docker exec "$HUB" rm -f "$DIR/vesper.json"
docker cp "$APK" "$HUB:$DIR/vesper.apk.ny"
docker exec "$HUB" mv "$DIR/vesper.apk.ny" "$DIR/vesper.apk"
GOT="$(curl -fsSL "$URL" | sha256sum | cut -d' ' -f1)"
[ "$GOT" = "$SUM" ] || { echo "Nedladdningen via /v stämmer inte med bygget ($GOT)." >&2; exit 1; }
docker cp "$TMP" "$HUB:$DIR/vesper.json.ny"
docker exec "$HUB" sh -c "chmod 644 $DIR/vesper.json.ny && mv $DIR/vesper.json.ny $DIR/vesper.json"

echo "sha256: $SUM"
echo "storlek: $SIZE"
echo "version: $(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d["name"], d["code"])' "$VER")"
echo "nedladdning via /v: LIKA"
docker exec "$HUB" python -c "from app import ladda; v = ladda.version(); print('hubben annonserar:', v and (v['code'], v['name'], len(v['news'])))"
