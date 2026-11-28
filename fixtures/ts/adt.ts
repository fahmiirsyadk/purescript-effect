import { area, lookupAge, Rect, sample, shapes, sumTree, swap, Pair, cursor, type Shape, type Tree } from "../../output/Adt/index.js"
import { favorite } from "../../output/Edge/index.js"
import type { Maybe } from "../../output/Data.Maybe/index.js"
import type { Ref } from "../../output/Effect.Ref/index.js"

const assert = (ok: boolean, msg: string) => { if (!ok) throw new Error("FAILED: " + msg); console.log("✓", msg) }

function describe(s: Shape): string {
  if (s === "Empty") return "empty"
  switch (s.tag) {
    case "Circle": return `circle r=${s._1}`
    case "Rect": return `rect ${s._1}x${s._2}`
    default: { const never: never = s; return never }
  }
}
assert(shapes.map(describe).join(", ") === "circle r=1, rect 2x3, empty", "exhaustive switch over values built in PureScript")

assert(area({ tag: "Rect", _1: 2, _2: 5 }) === 10, "a TypeScript literal { tag, _1, _2 } is accepted by a PureScript function")
assert(area(Rect(3)(4)) === 12, "curried constructor exported from PureScript")
const t: Tree<number> = { tag: "Node", _1: "Leaf", _2: 40, _3: { tag: "Node", _1: "Leaf", _2: 2, _3: "Leaf" } }
assert(sumTree(t) === 42 && sumTree(sample) === 3, "recursive ADT Tree<A> in both directions")

const age = (m: Maybe<number>) => (m === "Nothing" ? "-" : String(m._1))
assert(age(lookupAge("ani")) === "30" && age(lookupAge("x")) === "-", "library Maybe as a union")
const p = swap(Pair(1)("one"))
assert(p._1 === "one" && p._2 === 1, "generic ADT Pair<A, B> with swap")
assert(cursor({ "next-cursor": "abc", total: 1 }) === "abc", "an unquoted Iris label becomes a quoted TypeScript property")
const c: "Red" | "Green" = favorite
assert(c === "Green", "a nullary ADT is a string literal")

export function typeProofs(r: Ref<number>) {
  // @ts-expect-error
  area({ tag: "Square", _1: 1 })
  // @ts-expect-error
  area({ tag: "Rect", _1: 1 })
  // @ts-expect-error
  const s: Ref<string> = r
  // @ts-expect-error
  const bad: typeof favorite = "Blue"
  return [s, bad]
}
