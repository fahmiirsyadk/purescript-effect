// ADT PureScript sebagai discriminated union di TS (runtime Iris, tipe dari gen/dts-iris.ts).
import { area, lookupAge, Rect, sample, shapes, sumTree, swap, Pair, cursor, type Shape, type Tree } from "../../output/Adt/index.js"
import { favorite } from "../../output/Edge/index.js"
import type { Maybe } from "../../output/Data.Maybe/index.js"
import type { Ref } from "../../output/Effect.Ref/index.js"

const assert = (ok: boolean, msg: string) => { if (!ok) throw new Error("GAGAL: " + msg); console.log("✓", msg) }

// exhaustive switch: kalau PureScript menambah constructor, tsc menolak fungsi ini
function describe(s: Shape): string {
  if (s === "Empty") return "kosong"
  switch (s.tag) {
    case "Circle": return `lingkaran r=${s._1}`
    case "Rect": return `persegi ${s._1}x${s._2}`
    default: { const never: never = s; return never }
  }
}
assert(shapes.map(describe).join(", ") === "lingkaran r=1, persegi 2x3, kosong", "switch exhaustive atas nilai dari PureScript")

// nilai ADT dibangun di TS lalu dikirim ke PureScript
assert(area({ tag: "Rect", _1: 2, _2: 5 }) === 10, "literal TS { tag, _1, _2 } diterima fungsi PureScript")
assert(area(Rect(3)(4)) === 12, "constructor curried dari PureScript")
const t: Tree<number> = { tag: "Node", _1: "Leaf", _2: 40, _3: { tag: "Node", _1: "Leaf", _2: 2, _3: "Leaf" } }
assert(sumTree(t) === 42 && sumTree(sample) === 3, "ADT rekursif Tree<A> dua arah")

const age = (m: Maybe<number>) => (m === "Nothing" ? "-" : String(m._1))
assert(age(lookupAge("ani")) === "30" && age(lookupAge("x")) === "-", "Maybe dari library sebagai union")
const p = swap(Pair(1)("satu"))
assert(p._1 === "satu" && p._2 === 1, "generic ADT Pair<A,B> + swap")
assert(cursor({ "next-cursor": "abc", total: 1 }) === "abc", "label tanpa kutip di Iris -> properti dikutip di TS")
const c: "Red" | "Green" = favorite
assert(c === "Green", "ADT nullary = string literal")

export function typeProofs(r: Ref<number>) {
  // @ts-expect-error  tag tidak ada di Shape
  area({ tag: "Square", _1: 1 })
  // @ts-expect-error  Rect butuh _2
  area({ tag: "Rect", _1: 1 })
  // @ts-expect-error  Ref invariant: Ref<number> bukan Ref<string>
  const s: Ref<string> = r
  // @ts-expect-error  Color hanya "Red" | "Green"
  const bad: typeof favorite = "Blue"
  return [s, bad]
}
