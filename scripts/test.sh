#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$PWD/node_modules/.bin:$PATH"
export IRIS="${IRIS:-iris}"
"$IRIS" build -p effect-ts-fixtures -q --color never
"$IRIS" build -p effect-ts-ui -q --color never
node tools/dts-iris.ts output --types fixtures/foreign-types.json
node tools/check-ffi.ts output
tsc -p tsconfig.json
node fixtures/ts/adt.ts
node fixtures/ts/edge.ts
node fixtures/ts/literal.ts
node fixtures/ts/decode.ts
node fixtures/ts/schema.ts
node fixtures/ts/route.ts
node fixtures/ts/consumer.ts
node fixtures/ts/resources.ts
node fixtures/ts/foreign.ts
node -e "import('./output/Main/index.js').then(m=>m.main())"
