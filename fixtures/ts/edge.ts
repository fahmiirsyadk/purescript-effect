import { Effect, Layer } from "effect"
import { addTwice, boxed, clock, firstPage, twice } from "../../output/Edge/index.js"

const assert = (ok: boolean, msg: string) => { if (!ok) throw new Error("FAILED: " + msg); console.log("✓", msg) }

assert(twice((n: number) => n * 3)(2) === 18, "generic curried: twice")
assert(firstPage["next-cursor"] === "abc" && firstPage.items.length === 2, "quoted label and parameterised synonym")
assert(boxed.value === "contents", "newtype is erased at runtime")

const ClockLive = Layer.succeed(clock)({
  now: Effect.sync(() => Date.now()),
  add: (a) => (b) => Effect.succeed(a + b),
})

const run = (n: number) =>
  addTwice(n).pipe(
    Effect.map((x) => `ok ${x}`),
    Effect.catchTag("Overflow", (e) => Effect.succeed(`overflow (limit ${e.limit})`)),
    Effect.provide(ClockLive),
    Effect.runPromise,
  )

assert((await run(10)) === "ok 40", "addTwice(10) = 40 through a curried service")
assert((await run(600)) === "overflow (limit 1000)", "an Overflow error from PureScript is caught by catchTag in TypeScript")
