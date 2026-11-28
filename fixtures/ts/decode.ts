import { Effect, Exit } from "effect"
import { describePoint, nonEmpty, readPoint, shouter } from "../../output/Decode/index.js"

const assert = (ok: boolean, msg: string) => { if (!ok) throw new Error("FAILED: " + msg); console.log("✓", msg) }

const point = await Effect.runPromise(readPoint('{"x":1,"y":2}'))
assert(point.x === 1 && point.y === 2, "decodeUnknown uses a Schema defined in TypeScript")

const parse = await Effect.runPromiseExit(readPoint("{"))
assert(Exit.isFailure(parse) && JSON.stringify(parse.cause).includes("ParseFailed"), "trySync turns an exception into ParseFailed")

const shape = await Effect.runPromise(Effect.flip(readPoint('{"x":"a","y":2}')))
assert(shape._tag === "SchemaError" && typeof (shape as { message: string }).message === "string", "a malformed value fails with SchemaError")

assert((await Effect.runPromise(describePoint('{"x":1,"y":2}'))) === "rising", "catchAll keeps the success path")
assert((await Effect.runPromise(describePoint("{"))) === "failed: ParseFailed", "catchAll receives the _tag")

const empty: string | null = nonEmpty("")
assert(empty === null && nonEmpty("a") === "a", "Nullable becomes A | null")

const shout: ((text: string) => string) | null = shouter(true)
assert(shout !== null && shout("a") === "a!" && shouter(false) === null, "Nullable of a function keeps the function type")
