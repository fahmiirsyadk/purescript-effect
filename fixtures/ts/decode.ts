// Uji runtime vs tipe hasil generator untuk Schema, trySync, dan Nullable.
import { Effect, Exit } from "effect"
import { describePoint, nonEmpty, readPoint } from "../../output/Decode/index.js"

const assert = (ok: boolean, msg: string) => { if (!ok) throw new Error("GAGAL: " + msg); console.log("✓", msg) }

const point = await Effect.runPromise(readPoint('{"x":1,"y":2}'))
assert(point.x === 1 && point.y === 2, "decodeUnknown memakai Schema dari TS")

const parse = await Effect.runPromiseExit(readPoint("{"))
assert(Exit.isFailure(parse) && JSON.stringify(parse.cause).includes("ParseFailed"), "trySync: exception menjadi ParseFailed")

const shape = await Effect.runPromise(Effect.flip(readPoint('{"x":"a","y":2}')))
assert(shape._tag === "SchemaError" && typeof (shape as { message: string }).message === "string", "bentuk salah gagal dengan SchemaError")

assert((await Effect.runPromise(describePoint('{"x":1,"y":2}'))) === "naik", "catchAll: jalur sukses")
assert((await Effect.runPromise(describePoint("{"))) === "gagal: ParseFailed", "catchAll menerima _tag")

const empty: string | null = nonEmpty("")
assert(empty === null && nonEmpty("a") === "a", "Nullable menjadi A | null")
