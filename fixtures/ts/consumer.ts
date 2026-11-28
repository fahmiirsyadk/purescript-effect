import { Effect, Layer } from "effect"
import { getUserName, userRepo, type User } from "../../output/Main/index.js"

const UserRepoTest = Layer.succeed(userRepo)({
  findById: (id) =>
    id === 42
      ? Effect.succeed<User>({ id, name: "Citra (from TypeScript)" })
      : Effect.fail({ _tag: "UserNotFound" as const, userId: id }),
})

const main = Effect.gen(function* () {
  const a = yield* getUserName(42)
  const b = yield* getUserName(7)
  yield* Effect.log(`TypeScript received: ${a}, ${b}`)
}).pipe(
  Effect.catchTag("NetworkError", (e) => Effect.log(`network: ${e.message}`)),
  Effect.provide(UserRepoTest),
)

Effect.runPromise(main)

export function typeProofs() {
  // @ts-expect-error
  Effect.runPromise(getUserName(1))

  // @ts-expect-error
  getUserName(1).pipe(Effect.catchTag("UserNotFound", () => Effect.succeed("x")))

  // @ts-expect-error
  Layer.succeed(userRepo)({ findById: () => Effect.fail({ _tag: "Boom" as const }) })

  // @ts-expect-error
  Layer.succeed(userRepo)({ findById: (id) => Effect.succeed({ id }) })
}
