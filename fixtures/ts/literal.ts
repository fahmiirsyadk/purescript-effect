import { describe, isLight, light, toggle } from "../../output/Literals/index.js"

const assert = (ok: boolean, msg: string) => { if (!ok) throw new Error("FAILED: " + msg); console.log("✓", msg) }

const dark: "light" | "dark" = toggle(light)
assert(dark === "dark", "toggle returns a string literal")
assert(isLight("light") && !isLight(dark), "Eq compares labels")
assert(describe("dark") === "theme dark", "literalLabel returns the label")
