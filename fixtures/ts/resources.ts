import { Effect, Option, type Stream } from "effect"
import {
  childScopes,
  countedForever,
  firstOf,
  joinWords,
  neverEmits,
  lifecycle,
  newEvents,
  numbers,
  ticks,
  readEvents,
  recoveredTag,
  runnerOutcome,
  slowValue,
  syncValue,
  waitForSignal,
} from "../../output/Resources/index.js"

const assert = (ok: boolean, msg: string) => { if (!ok) throw new Error("FAILED: " + msg); console.log("✓", msg) }
const same = (a: unknown, b: unknown) => JSON.stringify(a) === JSON.stringify(b)

const lifecycleEvents = newEvents()
await Effect.runPromise(lifecycle(lifecycleEvents))
assert(same(readEvents(lifecycleEvents)(), ["acquire", "use 1", "finalize", "release"]), "acquireRelease and addFinalizer run in reverse order when the scope closes")

const signalEvents = newEvents()
const signal = await Effect.runPromise(waitForSignal((resume) => () => { setTimeout(() => resume("ready")(), 5) })(signalEvents))
assert(signal === "ready", "callback resumes with the registered value")

const interruptEvents = newEvents()
const interrupted = await Effect.runPromise(Effect.timeoutOption(waitForSignal(() => () => undefined)(interruptEvents), "10 millis"))
assert(Option.isNone(interrupted) && same(readEvents(interruptEvents)(), ["cleanup"]), "callback runs its cleanup on interruption")

assert((await Effect.runPromise(firstOf)) === "Nothing", "optional turns a failure into Nothing")
assert(same(await Effect.runPromise(slowValue(5)), "Nothing"), "timeoutOption gives Nothing past the limit")
assert(same(await Effect.runPromise(slowValue(200)), { tag: "Just", _1: "late" }), "timeoutOption gives Just within the limit")

const tickEvents = newEvents()
await Effect.runPromise(countedForever(tickEvents))
assert(readEvents(tickEvents)().length >= 3, "forever repeats until interrupted")

const childEvents = newEvents()
await Effect.runPromise(childScopes(childEvents))
assert(same(readEvents(childEvents)(), ["child open", "child closed", "after close"]), "a child scope closes on demand")

const runnerEvents = newEvents()
await Effect.runPromise(runnerOutcome(runnerEvents))
assert(same(readEvents(runnerEvents)(), ["first", "second"]), "fiberRunner interrupts the previous fiber")

assert(same(await Effect.runPromise(numbers), [1, 2, 3]), "Stream.callback emits into the stream")
assert(same(await Effect.runPromise(ticks), ["tick", "tick"]), "Stream.tick, drop and map compose")

const tapEvents = newEvents()
assert((await Effect.runPromise(recoveredTag(tapEvents))) === "recovered Broken" && same(readEvents(tapEvents)(), ["saw Broken"]), "tapError observes the tag before catchAll")

assert(syncValue() === 42, "runSync runs an Eff synchronously")

assert(joinWords("left")("right") === "left right", "an exported operator leaves its function in the declarations")

const silent: Stream.Stream<never> = neverEmits
assert(silent !== undefined, "Void is declared as never")
