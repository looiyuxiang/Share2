#!/usr/bin/env bash
# Builds the web version into build/web, ready for server/ to serve.
#   tool/build_web.sh           then: cd server && npm ci && npm run dev
# Run it once before `flutter run -d chrome` too: it puts the two database
# files in web/.
set -euo pipefail
cd "$(dirname "$0")/.."

flutter pub get --enforce-lockfile

# The browser's database, from the drift version in pubspec.lock.
drift=$(python3 -c "
import json, urllib.parse
for p in json.load(open('.dart_tool/package_config.json'))['packages']:
    if p['name'] == 'drift':
        print(urllib.parse.unquote(urllib.parse.urlparse(p['rootUri']).path))")
cp "$drift/drift_worker.js" web/drift_worker.js
cp "$drift/extension/devtools/build/sqlite3.wasm" web/sqlite3.wasm

# Everything from our own server, nothing from Google's, except Chinese
# letters, which are too big to ship.
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run

cd build/web
# Not used, so not uploaded: other ways of drawing, debug files, Flutter's
# old offline file.
cat > .assetsignore <<'IGNORE'
.assetsignore
*.symbols
*.map
canvaskit/skwasm*
canvaskit/wimp*
canvaskit/experimental_webparagraph
flutter_service_worker.js
IGNORE
# The same build always gets the same name, a different one a new name.
build=$(find . -type f ! -name sw.js -print0 | sort -z | xargs -0 sha256sum | sha256sum | cut -c1-16)
python3 - "$build" <<'PY'
import sys
s = open('sw.js').read()
open('sw.js', 'w').write(s.replace('__BUILD__', sys.argv[1]))
PY
echo "Built build/web ($build)"
