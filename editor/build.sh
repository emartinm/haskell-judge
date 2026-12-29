#!/bin/sh
# Builds the third-party JS and CSS served by the application, with the versions of
# package.json: the CodeMirror 6 editor, Chart.js, Bootstrap and Bootstrap Icons. Node is
# not needed on the host: it runs in the official node image. Only needed to update them;
# the generated files are in the repository.
set -eu
cd "$(dirname "$0")"
STATIC=../lhaskell/judge/static/judge
rm -rf dist
docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD:/editor" -w /editor node:22-slim sh -euc '
  npm install --no-audit --no-fund --silent
  npx esbuild editor.js --bundle --minify --format=iife --global-name=HaskellEditor --legal-comments=none \
    --outfile=dist/js/haskell-editor.min.js
  npx esbuild charts.js --bundle --minify --format=iife --global-name=Charts --legal-comments=eof \
    --outfile=dist/js/charts.min.js
  mkdir -p dist/vendor/fonts
  # Without the references to the source maps, which are not served
  sed "/^\/\/# sourceMappingURL=/d" node_modules/bootstrap/dist/js/bootstrap.bundle.min.js > dist/vendor/bootstrap.bundle.min.js
  sed "/^\/\*# sourceMappingURL=/d" node_modules/bootstrap/dist/css/bootstrap.min.css > dist/vendor/bootstrap.min.css
  cp node_modules/bootstrap-icons/font/bootstrap-icons.min.css dist/vendor/
  cp node_modules/bootstrap-icons/font/fonts/* dist/vendor/fonts/
'
rm -rf "$STATIC/vendor"
mv dist/js/*.js "$STATIC/js/"
mv dist/vendor "$STATIC/vendor"
rm -rf dist node_modules
ls -l "$STATIC/js" "$STATIC/vendor"
