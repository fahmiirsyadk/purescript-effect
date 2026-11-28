import { byteLength, doubled, fromLength } from "../../output/Bytes/index.js"

const assert = (ok: boolean, msg: string) => { if (!ok) throw new Error("FAILED: " + msg); console.log("✓", msg) }

const bytes: Uint8Array = fromLength(4)
assert(bytes instanceof Uint8Array && byteLength(new Uint8Array(3)) === 3, "a mapped foreign type is the TypeScript type itself")
assert(doubled(bytes) === 8, "PureScript code accepts a value built in TypeScript")
