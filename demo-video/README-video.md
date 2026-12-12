# Vidéo de présentation MI CASA (Plan B — OpenMotion incompatible Linux)

Fichier final : `mi-casa-presentation.mp4` — 1920×1080, 30 fps, 60,0 s, H.264 + AAC, ~15,9 Mo.

## Pourquoi pas OpenMotion sur cette machine

La doc officielle (https://releases.open-design.ai/motion, OpenMotion 0.2.1)
exige Node.js ≥ 22.18 et des cibles natives **darwin/arm64 ou win32/x64**.
Cette machine est en **Linux x86_64** avec Node 20 par défaut. Installation
tentée exactement selon la doc (voir le rapport de session) : l'application
0.2.1 s'installe, les Skills sont copiés, mais le MCP refuse de démarrer :

```
AssertionError: No pinned native runtime for linux-x64
```

(`openmotion diagnose --host opencode` → `MCP_STARTUP_FAILED`.) Aucun export
OpenMotion n'est donc possible ici ; la vidéo ci-dessus a été fabriquée avec
Chromium headless + ffmpeg statique, à partir des visuels réels de
l'application (`assets/images/`, `assets/fonts/`) et des données de démo du
code (`lib/features/search/data/demo_listings.dart`, libellés de `DEMO.md`).

## Régénérer la vidéo

Prérequis sur la machine auteure : Chromium dans le PATH, ffmpeg statique
dans `/tmp/opencode/ffmpeg/ffmpeg` (sinon `FFMPEG=`), Node 22 dans
`/tmp/opencode/node22dl/node-v22.20.0-linux-x64/bin/node` (sinon `NODE=`).

```sh
cd /home/user/oooo
python3 demo-video/build_video.py
```

Le script régénère les 8 slides HTML (`slides/sceneN.html`), les capture en
PNG 1920×1080 via CDP (`capture_slides.mjs`, attente réelle des polices
embarquées en base64), monte chaque plan en 7,5 s (zoom lent + fondus),
concatène les 8 plans et ajoute une nappe musicale générée (Python stdlib).
Durée totale : 8 × 7,5 s = 60 s.

## Structure

- `build_video.py` — génération des slides + montage ffmpeg
- `capture_slides.mjs` — capture CDP des slides
- `slides/sceneN.png` — les 8 plans sources (1920×1080)
- `mi-casa-presentation.mp4` — la vidéo finale
