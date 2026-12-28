#!/bin/bash
# Gera a versão para navegador em build/web. Uso, na raiz do projeto: ferramentas/exporta_web.sh <versão>
set -euo pipefail
rm -rf build/web && mkdir -p build/web
touch build/.gdignore
godot --headless --export-release "Web" build/web/index.html
touch build/web/.nojekyll
bash ferramentas/versionar_web.sh build/web "$1"
ls -la build/web
