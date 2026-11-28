// Uji runtime vs tipe hasil generator untuk Literal.
import { describe, isLight, light, toggle } from "../../output/Literals/index.js"

const assert = (ok: boolean, msg: string) => { if (!ok) throw new Error("GAGAL: " + msg); console.log("✓", msg) }

const dark: "light" | "dark" = toggle(light)
assert(dark === "dark", "toggle menghasilkan string literal")
assert(isLight("light") && !isLight(dark), "Eq membandingkan label")
assert(describe("dark") === "theme dark", "literalLabel mengembalikan labelnya")
