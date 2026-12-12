#!/usr/bin/env bash
# Lance l'app Flutter en mode debug (Chrome headless, viewport mobile
# 390 × 884) et affiche les URLs accessibles depuis la machine ET depuis
# votre navigateur (proxy du workspace).
#
# Deux mécanismes sont nécessaires :
#  1. scripts/chrome_mobile : Flutter transforme `--window-size=390,884` en
#     deux arguments ; le wrapper les répare et impose la taille mobile.
#  2. scripts/mobile_viewport.dart : Chrome bride la fenêtre à ~500 px de
#     large ; ce script force un viewport exact de 390 × 884 via CDP.
set -euo pipefail
cd "$(dirname "$0")/.."

export PATH="$HOME/development/flutter/bin:$PATH"
# Caches Pub/Gradle déplacés sur /tmp (disque projet saturé) : chemins absolus
# du package_config généré. Voir ENVIRONMENT.md.
export PUB_CACHE="/tmp/opencode/pub-cache"
export GRADLE_USER_HOME="/tmp/opencode/gradle-home"
export CHROME_EXECUTABLE="${CHROME_EXECUTABLE:-$PWD/scripts/chrome_mobile}"
: "${WEB_HOST:?Variable WEB_HOST absente (ex. export WEB_HOST=<hôte>.cloudworkstations.dev)}"

LOG="${MI_CASA_LOG:-/tmp/opencode/flutter_live.log}"
rm -f "$LOG"

flutter run -d chrome \
  --no-web-resources-cdn \
  --web-browser-flag=--headless=new \
  --web-browser-flag=--no-sandbox \
  --web-browser-flag=--disable-gpu \
  --web-browser-flag=--disable-dev-shm-usage > "$LOG" 2>&1 &
APP_PID=$!

for _ in $(seq 1 240); do
  grep -q "A Dart VM Service on Chrome is available at:" "$LOG" 2>/dev/null && break
  if ! kill -0 "$APP_PID" 2>/dev/null; then
    echo "L'app s'est arrêtée avant d'être prête. Logs :"
    tail -20 "$LOG"
    exit 1
  fi
  sleep 1
done

URI=$(grep -oE "http://127\.0\.0\.1:[0-9]+/[A-Za-z0-9_=-]+" "$LOG" | head -1 || true)
if [ -z "$URI" ]; then
  echo "URI introuvable dans les logs :"
  tail -20 "$LOG"
  exit 1
fi
PORT=$(echo "$URI" | sed -E 's|http://127.0.0.1:([0-9]+)/.*|\1|')

DEBUG_PORT=$(pgrep -f "remote-debugging-port=" | head -1 | \
  grep -oE "remote-debugging-port=[0-9]+" | cut -d= -f2 || true)
APP_PORT=$(pgrep -af "flutter_tools_chrome_device" | grep -oE "http://localhost:[0-9]+" | head -1 | cut -d: -f3 || true)
if [ -n "${DEBUG_PORT:-}" ]; then
  dart run scripts/mobile_viewport.dart "$DEBUG_PORT" 390 884 \
    > /tmp/opencode/mobile_viewport.log 2>&1 &
  echo "Viewport mobile 390×884 appliqué (port debug Chrome $DEBUG_PORT)"
fi

LIENS="$PWD/LIENS_LIVE.txt"
{
  echo "Liens de test en direct - Flutter app (oooo)"
  echo "Générés le $(date +%d/%m/%Y) - l'app doit tourner (flutter run) pour que ces liens fonctionnent."
  echo "Marionette : connecter à $URI"
  echo
  echo "APP MI CASA (aperçu dans le navigateur, recommandé) :"
  echo "https://${APP_PORT:-$PORT}-${WEB_HOST}/"
  echo
  echo "DevTools (debugger/profiler) :"
  echo "https://9100-${WEB_HOST}/?uri=wss://${PORT}-${WEB_HOST}/${URI##*/}/ws"
  echo
  echo "VM service (brut) :"
  echo "https://${PORT}-${WEB_HOST}/${URI##*/}/"
  echo
  echo "VM service (local, uniquement sur la machine de dev) :"
  echo "$URI"
  echo
  echo "Note : ports et tokens changent à chaque redémarrage de l'app."
} > "$LIENS"

echo "App lancée (PID $APP_PID)"
echo "  VM service (local)       : $URI"
echo "  VM service (navigateur)  : https://${PORT}-${WEB_HOST}/"
echo "  DevTools (navigateur)    : https://9100-${WEB_HOST}/?uri=${URI}"
echo "  Liens mis à jour         : $LIENS"
echo
echo "Logs : $LOG   (tail -f $LOG pour suivre)"
echo "Arrêt : kill $APP_PID"
