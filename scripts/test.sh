#!/usr/bin/env bash
# Pipeline penuh dengan Iris: build fixture -> .d.ts dari `iris watch query` -> cek kontrak FFI
# -> tsc atas .d.ts hasil generator dan pemakai TS -> uji runtime.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$PWD/node_modules/.bin:$PATH"
export IRIS="${IRIS:-iris}"
"$IRIS" build -p effect-ts-fixtures -q --color never
node tools/dts-iris.ts output
node tools/check-ffi.ts output
tsc -p tsconfig.json
node fixtures/ts/adt.ts
node fixtures/ts/edge.ts
node fixtures/ts/literal.ts
node fixtures/ts/decode.ts
node fixtures/ts/consumer.ts
node -e "import('./output/Main/index.js').then(m=>m.main())"
