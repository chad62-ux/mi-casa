# Environnement de développement Flutter (mobile natif)

## Composants installés

| Composant | Version / emplacement |
|---|---|
| Flutter SDK | 3.35.2 (stable) — `~/development/flutter` |
| Dart | 3.9.0 (inclus avec Flutter) |
| Android SDK | `~/android-sdk` (overlay inscriptible sur le SDK Nix) |
| Android platform | android-36 |
| Build-tools | 36.0.0, 35.0.0, 34.0.0, 33.0.1 |
| Platform-tools | adb, fastboot… |
| NDK | 27.0.12077973 |
| CMake Android | 3.31.6 |
| Java (JDK) | OpenJDK 17 (`JAVA_HOME` défini dans `~/.bashrc`) |
| Gradle | 8.12 (via wrapper du projet) |

## Variables d'environnement (ajoutées dans `~/.bashrc`)

```bash
export ANDROID_HOME=/home/user/android-sdk
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export JAVA_HOME=/nix/store/5badkg3gmzg1c29akwglknkizfg6zj0g-openjdk-17.0.17+8
export PATH="$HOME/development/flutter/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$JAVA_HOME/bin:$PATH"
export PUB_CACHE="$HOME/.pub-cache"
export GRADLE_USER_HOME="$HOME/.gradle"
```

Pour une nouvelle session : `source ~/.bashrc`

## Commandes utiles

```bash
flutter doctor            # état de la toolchain
flutter create mon_app    # nouveau projet
flutter pub get           # dépendances
flutter analyze           # analyse statique
flutter test              # tests
flutter build apk --debug --target-platform android-arm64   # APK debug
flutter build apk --release                                # APK release
flutter run               # nécessite un appareil/émulateur connecté
```

## Limites de cet environnement

- **Pas d'émulateur Android** : pas de `/dev/kvm` (virtualisation absente). Utilisez un
  appareil physique via USB/`adb`, ou testez l'APK sur un téléphone.
- **iOS impossible à compiler** : nécessite macOS + Xcode (le dossier `ios/` est prêt
  pour être compilé ailleurs).
- **Espace disque limité (projet 9,8 Go)** : les caches Gradle/Flutter se régénèrent
  automatiquement et un build complet consomme ~2,5 Go transitoires.
  **Depuis le 11/12/2026, les caches vivent sur `/tmp`** (disque séparé, ~11 Go libres) :
  `GRADLE_USER_HOME=/tmp/opencode/gradle-home` et `PUB_CACHE=/tmp/opencode/pub-cache`
  (définis dans `scripts/run_live.sh` ; à exporter aussi pour tout build manuel —
  sinon le `package_config.json` régénéré pointera de nouveau vers `~/.pub-cache`).
  En cas de manque d'espace, supprimez les caches régénérables :
  `rm -rf /tmp/opencode/gradle-home/caches/8.12/transforms /tmp/opencode/gradle-home/caches/8.12/generated-gradle-jars <projet>/build/app/intermediates`
  Mémoire : heap Gradle limité à 2 Go + 1 worker (`android/gradle.properties`),
  builds longs mais stables ; arrêter l'app live pendant un build APK.
- L'APK de vérification généré lors de l'installation : `app-android-arm64-debug.apk`
  (package `ga.micasa.app`, label « MI CASA », permission `INTERNET`, ABI arm64-v8a).

## Notes techniques

- `android/app/build.gradle.kts` fixe `externalNativeBuild.cmake.version = "3.31.6"`
  pour utiliser le CMake déjà présent dans le SDK (le plugin Flutter force une
  configuration CMake vide afin de préparer la NDK).
- `cmdline-tools/latest/bin/sdkmanager` est un wrapper qui force `--sdk_root`
  vers `~/android-sdk` (le SDK Nix d'origine est en lecture seule).

# Marionette MCP (test en direct piloté par l'agent)

Marionette permet à l'agent de voir et piloter l'app Flutter en cours d'exécution
(tap, saisie, scroll, captures d'écran, logs, hot reload/restart).

## Configuration faite dans ce workspace

- `marionette_flutter` ajouté aux dépendances ; `MarionetteBinding` initialisé
  dans `lib/main.dart` uniquement en debug (`kDebugMode`).
- Serveur MCP `marionette` déclaré dans `opencode.json` :
  `marionette_mcp` (lancé via `/home/user/.local/bin/marionette_mcp`, un wrapper
  qui met le SDK Flutter dans le `PATH`).
- Skills Marionette installés dans `.opencode/skills/` (setup, drive-app, to-patrol).
- Binaire `marionette_mcp` activé globalement : `dart pub global activate marionette_mcp`.

## Utilisation

1. Lancer l'app en debug : `flutter run` (ou `flutter run -d chrome` sur web).
2. Noter l'URI du VM service affiché, ex. : `http://127.0.0.1:8181/AbC=/`.
3. Demander à l'agent : « connecte-toi à <URI> et teste l'écran de connexion ».
   L'agent appelle `connect`, puis `get_interactive_elements`, `tap`,
   `enter_text`, `take_screenshots`, `get_logs`, `hot_reload`…

## Lancer l'app en direct dans cet environnement (sans émulateur Android)

Faute d'appareil Android (pas de KVM), le test en direct se fait sur Chrome
headless fourni par l'environnement, avec un viewport mobile **390 × 884**,
piloté par Marionette.

`flutter run -d chrome` ne permet pas de passer `--window-size=390,884` : la
virgule est transformée en espace par l'outil. De plus, Chrome impose une
largeur de fenêtre minimale (~500 px). Deux mécanismes du dépôt règlent ça :

1. `scripts/chrome_mobile` (wrapper Chromium passé via `CHROME_EXECUTABLE`) :
   retire les arguments cassés et impose `--window-size=390,884`.
2. `scripts/mobile_viewport.dart` : force un viewport exact de 390 × 884 via
   le Chrome DevTools Protocol (`Emulation.setDeviceMetricsOverride`). Le
   processus doit rester vivant, l'override est lié à la connexion.

Lancement complet (recommandé, régénère aussi `LIENS_LIVE.txt`) :

```bash
export WEB_HOST=firebase-oooo-1780079318519.cluster-lu4mup47g5gm4rtyvhzpwbfadi.cloudworkstations.dev
cd /home/user/oooo
scripts/run_live.sh
```

Équivalent manuel :

```bash
export PATH=/home/user/development/flutter/bin:$PATH
export CHROME_EXECUTABLE=/home/user/oooo/scripts/chrome_mobile
cd /home/user/oooo
flutter run -d chrome --no-web-resources-cdn \
  --web-browser-flag=--headless=new --web-browser-flag=--no-sandbox \
  --web-browser-flag=--disable-gpu --web-browser-flag=--disable-dev-shm-usage
```

Puis, dès que le port de débogage Chrome est visible dans
`pgrep -af remote-debugging-port=` :

```bash
dart run scripts/mobile_viewport.dart <port-debug-chrome> 390 884 &
```

L'URI du VM service s'affiche dans la sortie de `flutter run` (ligne « A Dart
VM Service on … is available at: »). Marionette s'y connecte directement.
Vérifié le 10/12/2026 : parcours complet + onglets Recherche, Favoris,
Messages, Profil pilotés en 390 × 884, captures d'écran OK.

Rechargement du code en direct : un **hot reload** Marionette prend les
modifications des fichiers existants, mais **pas** l'ajout de nouveaux
fichiers/classes — dans ce cas, relancer `flutter run` complètement.

Depuis votre navigateur, remplacez `127.0.0.1:<port>` par le proxy du workspace :
`https://<port>-${WEB_HOST}`.

## Artefacts Android

- `app-android-arm64-debug.apk` : APK debug universel pour téléphones arm64
  (seul artefact conservé ; disque limité à ~1 Go libre).
- Autres architectures à la demande : `flutter build apk --debug --target-platform android-arm|android-x64|android-x86`.



