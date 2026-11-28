import { Effect, Exit, FiberHandle, Scope } from "effect";

export const acquireRelease = (acquire) => (release) => Effect.acquireRelease(acquire, (a) => release(a));
export const addFinalizer = (finalizer) => Effect.addFinalizer(() => finalizer);
export const scoped = (fa) => Effect.scoped(fa);
export const forkScoped = (fa) => Effect.asVoid(Effect.forkScoped()(fa));
export const forkScope = Effect.flatMap(Effect.service(Scope.Scope), (scope) => Effect.sync(() => Scope.forkUnsafe(scope)));
export const provideScope = (scope) => (fa) => Scope.provide(fa, scope);
export const closeScope = (scope) => () => Effect.runSync(Scope.close(scope, Exit.void));
export const fiberRunner = Effect.flatMap(FiberHandle.make(), (handle) =>
  Effect.map(FiberHandle.runtime(handle)(), (run) => (fa) => () => {
    run(fa);
  }),
);
