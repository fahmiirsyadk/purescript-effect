import { Option, Schema } from "effect"
import { home, item, itemPath, pages, parsePage } from "../../output/Routes/index.js"

const assert = (ok: boolean, msg: string) => { if (!ok) throw new Error("FAILED: " + msg); console.log("✓", msg) }

assert(itemPath(7) === "/items/7", "print encodes a route's params into its path")

const parsed = Option.getOrThrow(parsePage("/items/7"))
assert(parsed._tag === "Item" && parsed.params.id === 7, "parse decodes the params of the matching route")
assert(Schema.is(pages)(item(7)) && Schema.is(pages)(home), "a constructed route is a value of the union")

const missing = Option.getOrThrow(parsePage("/items/x"))
assert(missing._tag === "Missing" && missing.params["*"] === "items/x", "a param that fails to decode falls through to the catch-all")
