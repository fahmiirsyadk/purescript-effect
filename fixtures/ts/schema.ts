import { Effect, Option, Schema } from "effect"
import { cardSchema, readCard, sameCard, shapeSchema, unitCircle } from "../../output/Schemas/index.js"

const assert = (ok: boolean, msg: string) => { if (!ok) throw new Error("FAILED: " + msg); console.log("✓", msg) }

const card = await Effect.runPromise(
  readCard({ title: "a", count: 2, pinned: true, tone: "calm", tags: ["x"], note: Option.none(), cover: null, owner: null, shape: { _tag: "Square" } }),
)
assert(card.count === 2 && card.tone === "calm" && Option.isNone(card.cover), "struct decodes every field kind")

const encoded = Schema.encodeSync(cardSchema)({ ...card, cover: Option.some("c.png") })
assert(JSON.stringify(encoded).includes('"cover":"c.png"'), "optionFromNullOr encodes Some as its value")

const circle = Schema.decodeUnknownSync(shapeSchema)({ _tag: "Circle", radius: 3 })
assert(circle._tag === "Circle" && circle.radius === 3, "taggedUnion decodes a case by its _tag")

const failed = await Effect.runPromise(Effect.flip(readCard({ title: 1 })))
assert(failed._tag === "SchemaError", "a malformed struct fails with SchemaError")

assert(sameCard(card)({ ...card, tags: ["x"] }) && !sameCard(card)({ ...card, count: 3 }), "equivalence compares by value")

assert(unitCircle._tag === "Circle" && Schema.is(shapeSchema)(unitCircle), "expand widens a union without changing the value")
