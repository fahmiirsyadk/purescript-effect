// Kode TypeScript biasa yang memakai fungsi tulisan PureScript.
// Tipe berasal dari output/Main/index.d.ts yang dibuat otomatis oleh gen/dts.ts.
import { Effect, Layer } from "effect"
import { getUserName, userRepo, type User } from "../../output/Main/index.js"

// Implementasi service ditulis di TS, dipakai oleh logika PureScript.
// `userRepo` adalah key yang sama dengan `key @"UserRepo"` di PureScript.
const UserRepoTest = Layer.succeed(userRepo)({
  findById: (id) =>
    id === 42
      ? Effect.succeed<User>({ id, name: "Citra (dari TS)" })
      : Effect.fail({ _tag: "UserNotFound" as const, userId: id }),
})

const main = Effect.gen(function* () {
  const a = yield* getUserName(42)
  const b = yield* getUserName(7) // UserNotFound ditangani di PureScript
  yield* Effect.log(`TS dapat: ${a}, ${b}`)
}).pipe(
  Effect.catchTag("NetworkError", (e) => Effect.log(`network: ${e.message}`)),
  Effect.provide(UserRepoTest),
)

Effect.runPromise(main)

// --- Bukti tipe (tidak dijalankan): setiap baris di bawah HARUS error di tsc ---
export function typeProofs() {
  // @ts-expect-error  UserRepo belum di-provide (R = ServiceId<"UserRepo">)
  Effect.runPromise(getUserName(1))

  // @ts-expect-error  "UserNotFound" sudah ditangani di PureScript, bukan tag yang valid lagi
  getUserName(1).pipe(Effect.catchTag("UserNotFound", () => Effect.succeed("x")))

  // @ts-expect-error  implementasi service salah: error dengan _tag yang tidak dideklarasikan di PureScript
  Layer.succeed(userRepo)({ findById: () => Effect.fail({ _tag: "Boom" as const }) })

  // @ts-expect-error  implementasi service salah: field `name` hilang dari User
  Layer.succeed(userRepo)({ findById: (id) => Effect.succeed({ id }) })
}
