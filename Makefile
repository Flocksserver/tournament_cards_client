build-wasm:
	cd wasm && wasm-pack build --target web --out-dir ../website/web/wasm

run-website:
	make build-wasm
	cd website && flutter run -d chrome

build-website:
	make build-wasm
	cd website && flutter build web --dart-define=BUILD_ID=$$(date +%s)
