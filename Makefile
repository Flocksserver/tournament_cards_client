# Path the website is served from; TT-Hub serves it under /turnier/
BASE_HREF ?= /

build-wasm:
	cd wasm && wasm-pack build --target web --out-dir ../website/web/wasm

run-website:
	make build-wasm
	cd website && flutter run -d chrome

build-website:
	make build-wasm
	cd website && flutter build web --base-href $(BASE_HREF) --dart-define=BUILD_ID=$$(date +%s)

# The widget tests use package:web, so they run in Chrome (CHROME_EXECUTABLE if it is not found).
test-website:
	cd website && flutter analyze && flutter test --platform chrome
