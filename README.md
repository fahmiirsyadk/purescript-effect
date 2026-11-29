# purescript-effect

PureScript bindings to [Effect](https://effect.website) 4 for the Iris compiler, accompanied by a TypeScript declaration generator and an FFI contract checker.

## Abstract

PureScript offers a sound type system, row polymorphism, and a concise syntax. Effect offers a mature runtime for typed errors, dependency injection, structured concurrency, and scheduling, together with a large TypeScript ecosystem. This package unites the two. A PureScript computation of type `Eff err req a` is, at runtime, an ordinary `Effect<A, E, R>` value. It needs no wrapper and no conversion at the language boundary. The error channel and the service requirements of a program are expressed as PureScript rows, so ordinary `do` notation accumulates them and the compiler verifies that each one is discharged. Two tools complete the integration. `ps-effect-dts` derives TypeScript declarations from the compiled PureScript modules. `ps-effect-check-ffi` proves that every foreign implementation conforms to the type that PureScript assigns to it. As a result, PureScript and TypeScript modules in a single codebase share one runtime, one set of values, and one consistent set of types.

## 1. Motivation

Mixed codebases usually treat the boundary between languages as a place where guarantees are lost. Values are marshalled into a common representation, types are restated by hand on the other side, and foreign functions are trusted without verification. This package removes each of these losses.

1. **Shared runtime representation.** Effects, options, literal unions, and tagged unions have the same runtime form as their Effect counterparts. A value produced in PureScript can be consumed by TypeScript code unchanged, and the converse holds as well.
2. **Derived declarations.** TypeScript types are generated from the compiler's own view of each module, so the two languages cannot drift apart.
3. **Verified foreign functions.** Each `foreign import` is checked against its implementation by the TypeScript compiler, so a foreign declaration is a verified contract and not an assumption.

## 2. Model

### 2.1 The `Eff` type

```purescript
foreign import data Eff :: Row Type -> Row Type -> Type -> Type
```

`Eff err req a` describes a computation that produces a value of type `a`. It may fail with one of the errors listed in `err`, and it requires the services listed in `req`. Both rows are open in every primitive, so composing two computations yields the union of their errors and the union of their requirements. This mirrors the union types that Effect uses in TypeScript.

`Eff` is an instance of `Functor`, `Apply`, `Applicative`, `Bind`, `Monad`, and `MonadEffect`.

### 2.2 Typed errors

Each label in the error row names the runtime `_tag` of an error, and the label's type gives the remaining fields of that error.

```purescript
type UserNotFound = { userId :: Int }

findUser :: forall e r. Int -> Eff ( "UserNotFound" :: UserNotFound | e ) r User
findUser id = fail @"UserNotFound" { userId: id }
```

`catchTag` handles a single error and removes its label from the row. `catchAll` handles every error and leaves the row empty. A program whose error row is empty therefore has no failure left unhandled.

```purescript
userName :: forall e r. Int -> Eff e r String
userName id = map _.name (findUser id)
  # catchTag @"UserNotFound" (\{ userId } -> pure ("unknown user " <> show userId))
```

### 2.3 Services

Each label in the requirement row is the string key of an Effect `Context.Service`. `key` creates the key, `service` requests the service and adds its label to the row, and `provide` supplies a `Layer` and removes the label again.

```purescript
newtype UserRepo = UserRepo
  { findById :: forall e r. Int -> Eff ( "UserNotFound" :: UserNotFound | e ) r User }

userRepo :: Key "UserRepo" UserRepo
userRepo = key @"UserRepo"

findUser :: forall e r. Int -> Eff ( "UserNotFound" :: UserNotFound | e ) ( "UserRepo" :: UserRepo | r ) User
findUser id = do
  UserRepo repo <- service userRepo
  repo.findById id
```

A service whose methods are polymorphic in their rows is declared as a `newtype`. The requirement row then holds a monotype, and the newtype is erased at runtime. The TypeScript side therefore sees the plain record of methods.

### 2.4 Entry point

```purescript
runMain :: Eff () () Unit -> Effect Unit
```

`runMain` accepts only a computation whose error row and requirement row are both empty. The compiler thus rejects any program that leaves an error unhandled or a service unprovided.

## 3. Modules

### 3.1 `EffectTS`

| Group | Functions |
|---|---|
| Construction | `succeed`, `fail`, `die`, `log`, `sleep`, `callback`, `never` |
| Error handling | `catchTag`, `catchAll`, `tapError`, `optional`, `orDie` |
| Services | `Key`, `key`, `service`, `Layer`, `layerSucceed`, `provide` |
| Scheduling | `Schedule`, `exponential`, `spaced`, `retry`, `forever`, `timeoutOption` |
| Concurrency | `forEachPar` |
| Interoperation | `Promise`, `tryPromise`, `trySync` |
| Execution | `runMain`, `runSync` |

- `tryPromise @tag` lifts a JavaScript promise, and `trySync @tag` lifts a synchronous effect that may throw, such as storage access or JSON parsing. Both turn a rejection or an exception into the typed error `tag`, built from the error message.
- `sleep` uses `Effect.sleep`, so it respects `TestClock` in tests.
- `forEachPar` runs its computations as concurrent fibers, with the semantics of `Effect.forEach` with `concurrency: "unbounded"`.
- `orDie` turns every typed error into a defect, which leaves the error row empty.
- `callback` registers a JavaScript callback and resumes with the first value it delivers. The registration returns a cleanup action, which runs when the computation is interrupted.
- `optional` and `timeoutOption` return `Maybe`, so PureScript code handles absence and expiry without an intermediate `Option`.

### 3.2 `EffectTS.Option`

`Option a` is the Effect `Option` itself: `{ _tag: "Some", value }` or `{ _tag: "None" }`. PureScript logic continues to use `Maybe`, and `fromMaybe` and `toMaybe` convert at the boundary to TypeScript.

### 3.3 `EffectTS.Literal`

`Literal r` is a union of string literals, equivalent to `Schema.Literals`. Its runtime value is the label itself.

```purescript
type Theme = Literal ( light :: Unit, dark :: Unit )

toggle :: Theme -> Theme
toggle = caseLiteral
  # onLiteral @"light" (\_ -> literal @"dark")
  # onLiteral @"dark" (\_ -> literal @"light")
```

`literal @l` constructs a value. `onLiteral` and `caseLiteral` form an exhaustive eliminator, so the compiler rejects a chain that omits a label. `literalLabel` returns the label as a `String`, and the `Eq` instance compares labels.

### 3.4 `EffectTS.TaggedUnion`

`TaggedUnion r` is a tagged union whose runtime form is `{ _tag, ...fields }`. This is the form produced by `Schema.TaggedStruct` and `Data.TaggedEnum`, so values move freely between PureScript and TypeScript.

```purescript
type Command = TaggedUnion ( "AdjustBy" :: { delta :: Int }, "SelectAt" :: { percent :: Int } )

describe :: Command -> String
describe = case_
  # on @"AdjustBy" (\{ delta } -> "adjust " <> show delta)
  # on @"SelectAt" (\{ percent } -> "select " <> show percent)
```

`tagged @tag` constructs a variant, and `on` and `case_` form an exhaustive eliminator. A variant without fields carries the empty record `{}`. `expand` widens a union to a row that contains it, without changing the value.

### 3.5 `EffectTS.Schema`

`Schema a` is an Effect schema. It is either defined in TypeScript and imported through the FFI, or built in PureScript from the constructors of this module, which produce the same runtime schemas as their TypeScript namesakes. `decodeUnknown` validates external data, such as JSON or stored values, inside `Eff`. On failure it produces Effect's own `SchemaError`. `equivalence` compares two values structurally.

```purescript
type Shape = TaggedUnion ( "Circle" :: { radius :: Number }, "Square" :: {} )

profileSchema :: Schema { followers :: Number, tone :: Literal ( calm :: Unit, loud :: Unit ) }
profileSchema = struct { followers: number, tone: literals @( calm :: Unit, loud :: Unit ) }

shapeSchema :: Schema Shape
shapeSchema = taggedUnion { "Circle": { radius: number }, "Square": {} }

loadProfile :: Foreign -> Eff ( "SchemaError" :: { message :: String } ) () { followers :: Number, tone :: Literal ( calm :: Unit, loud :: Unit ) }
loadProfile = decodeUnknown profileSchema
```

| Constructor | Effect schema |
|---|---|
| `string`, `number`, `int`, `boolean` | `Schema.String`, `Schema.Number`, `Schema.Int`, `Schema.Boolean` |
| `array`, `option`, `optionFromNullOr`, `nullOr` | `Schema.Array`, `Schema.Option`, `Schema.OptionFromNullOr`, `Schema.NullOr` |
| `struct` | `Schema.Struct` over a record of schemas |
| `literals @r` | `Schema.Literals` over the labels of `r` |
| `taggedUnion` | `Schema.TaggedUnion` over a record of field records |

### 3.6 `EffectTS.Scope`

A computation that acquires resources carries the label `"Scope"` in its requirement row. `scoped` supplies a fresh scope and removes the label again, so the compiler verifies that every acquisition is released.

```purescript
withSocket :: forall e r. String -> Eff e (Scoped r) Socket
withSocket url = acquireRelease (open url) close
```

| Function | Purpose |
|---|---|
| `acquireRelease`, `addFinalizer` | register a release action on the current scope |
| `scoped` | run a computation in a fresh scope that closes when it completes |
| `forkScoped` | start a fiber whose lifetime is bound to the current scope |
| `forkScope`, `provideScope`, `closeScope` | create a child scope, run work inside it, and close it on demand |
| `fiberRunner` | obtain a runner that starts each computation as a new fiber and interrupts the previous one |

### 3.7 `EffectTS.Stream`

`Stream err req a` is an Effect `Stream`. `callback` builds a stream from a JavaScript event source: the registration emits values through the supplied function and adds its cleanup to the stream's scope. `tick` emits on a fixed interval, `take` and `drop` bound a stream, `map` (through the `Functor` instance) transforms its elements, and `runCollect` gathers them into an `Array`.

### 3.8 `EffectUI.Html` (package `effect-ts-ui`)

The `effect-ts-ui` package, in `ui/`, binds the element builders of [Effect UI](https://github.com/Effect-TS/ui). `H m` is the `h` that an Effect UI view receives, and `element tag h` takes the builder for one tag. `Builder m` is that builder. `class_`, `attr`, `attrs`, `style`, `children`, `key`, `id` and `on` call the builder method of the same name, so the order of the calls is the order of the attributes in the rendered HTML. `onPointer` and `onKey` take a handler that returns `Maybe m` and send nothing for `Nothing`. `Child m` is one child: `node` wraps a builder, `text` a string, and `empty` stands for `null`. A mount is defined once at module level with `mountStream name stream`, where `stream` receives the mounted `Web.DOM.Element`, and issued in a view with `issue` (mapped to the view's message with `mapMount`) or `issueSilent` for a stream of `Void`. `EffectUI.Component` turns a record of Schemas, `init`, `update`, subscriptions, head entries and a view into an Effect UI component. `update` returns `Next = { model, commands, events }`, built with `stay`, `run` and `emit`; `command` and `plainCommand` define Commands, `issue` and `issuePlain` issue them, and `child` and `keyedChild` draw a component inside another view. `EffectUI.Head` builds the title, `lang`, canonical link and meta entries of a page. The services that Commands and Subscriptions need are not fixed by the package: the consumer's types file names them in its mapping of `EffectUI.Component.Command`, `Subscription` and `Component`. The package needs `@effect/ui`, an optional peer dependency. A consumer's types file maps the foreign types to Effect UI, for example `"EffectUI.Html.H": "import(\"@effect/ui/html\").Html.H<T0>"`.

## 4. Declaration generation

`ps-effect-dts` writes an `index.d.ts` next to each `index.js` that Iris emits for a workspace module. It obtains export signatures from `iris watch query`, reads type synonyms and newtypes from the module source, and resolves each type name through the module's imports. A library module referenced by a project module receives a declaration file that contains only the referenced types.

| PureScript | TypeScript |
|---|---|
| `Eff ("A" :: F \| e) ("S" :: Svc \| r) a` | `Effect<A, Tagged<"A", F> \| E, ServiceId<"S"> \| R>` |
| `Eff e ( "Scope" :: Scope \| r ) a` | `Effect<A, E, Scope.Scope \| R>` |
| `Stream e r a` | `Stream.Stream<A, E, R>` |
| `Key "S" Svc`, `Layer "S" Svc` | `Context.Service<ServiceId<"S">, Svc>`, `Layer.Layer<ServiceId<"S">>` |
| `Option a` | `Option<A>` |
| `Literal ( a :: Unit, b :: Unit )` | `"a" \| "b"` |
| `TaggedUnion ( "A" :: F, "B" :: G )` | `Tagged<"A", F> \| Tagged<"B", G>` |
| `Schema a` | `Schema.Codec<A, unknown>` |
| `Foreign` | `unknown` |
| `Unit`, `Void` | `void`, `never` |
| `Nullable a` | `A \| null`, parenthesised when `A` is a function |
| `NonEmptyArray a` | `readonly [A, ...A[]]` |
| `Array a` | `ReadonlyArray<A>` |
| `{ a :: T }` | `{ readonly a: T }` |
| `a -> b -> c` | `(arg: A) => (arg: B) => C` |
| an operator alias such as `(<+>)` | omitted; the function it names is declared |
| `Fn2 a b c` | `(arg0: A, arg1: B) => C` |
| `Effect a` | `() => A` |
| `newtype N = N T` | `T` |
| `data D = C1 T \| C2` | `{ readonly tag: "C1"; readonly _1: T } \| "C2"` |
| `foreign import data F :: Type -> Type` | a branded interface, invariant in its parameter |

A foreign data type may also stand for an existing TypeScript type, such as a DOM interface. The option `--types` names a JSON file that maps qualified PureScript names to TypeScript type expressions:

```json
{
  "App.Dom.Canvas": "HTMLCanvasElement",
  "App.Dom.Bytes": "Uint8Array"
}
```

A mapped type is declared as an alias of its TypeScript counterpart, qualified with `globalThis` when the two names coincide, so foreign implementations receive the real interface and `ps-effect-check-ffi` verifies them against it.

Curried PureScript functions remain curried in TypeScript, which matches their runtime form. A TypeScript implementation of a two-argument service method is accordingly written as `(a) => (b) => …`.

## 5. FFI contract verification

`ps-effect-check-ffi` verifies each exported `foreign import` against its implementation. For every module with foreign imports, it writes a contract file that assigns each implementation to the type declared in the generated `index.d.ts`. It then compiles all contracts in one `tsc` invocation and reports each diagnostic under the name of the foreign import that caused it. An implementation typed `any` is rejected explicitly, so a missing or untyped export cannot pass unnoticed.

The checker gives the strongest guarantee when a JavaScript FFI file re-exports a TypeScript implementation:

```javascript
export { sendEmail } from "../../ts/mailer.ts";
```

```typescript
export const sendEmail = (to: string) => (body: string): Effect.Effect<void, SmtpError> => mailer.send(to, body)
```

The FFI file must resolve this path both from its source directory and from `output/<Module>/`, so the source directory should sit at the same depth as the output directory. The process exits with a non-zero status if any implementation does not conform, which makes the checker suitable as a build gate.

## 6. Installation

Iris resolves packages through a Spago workspace, so the PureScript library is added as an extra package:

```yaml
package:
  dependencies:
    - effect-ts
workspace:
  extraPackages:
    effect-ts:
      git: https://github.com/fahmiirsyadk/purescript-effect.git
      ref: main
    effect-ts-ui:
      git: https://github.com/fahmiirsyadk/purescript-effect.git
      ref: main
      subdir: ui
```

`effect-ts-ui` is needed only for the Effect UI bindings.

The tools are installed from npm with `effect` as a peer dependency. Iris calls `spago` to resolve packages, so `spago` must also be available, for example as a development dependency.

```json
{
  "devDependencies": {
    "purescript-effect": "github:fahmiirsyadk/purescript-effect",
    "spago": "^1.0.5"
  },
  "scripts": {
    "ps:build": "cd ps && iris build && ps-effect-dts output",
    "ps:check-ffi": "cd ps && ps-effect-check-ffi output"
  }
}
```

During local development, `path:` in `spago.yaml` and a `file:` dependency in `package.json` can replace the git references.

## 7. Conventions

1. An error label equals the runtime `_tag`: `( "UserNotFound" :: { userId :: Int } | e )` corresponds to `{ _tag: "UserNotFound", userId }`.
2. A requirement label equals the service key: `key @"UserRepo"` corresponds to `Context.Service(...)("UserRepo")`.
3. A service with row-polymorphic methods is declared as a `newtype`.
4. Foreign implementations are written in TypeScript and re-exported from the JavaScript FFI file, so that `ps-effect-check-ffi` verifies them in full.
5. PureScript logic uses `Maybe`. `Option`, `Literal`, and `TaggedUnion` appear where values cross into TypeScript.

## 8. Development

```bash
npm install
```

```bash
npm test
```

`npm install` builds the tools into `dist/`. `npm test` runs the complete pipeline over the fixtures in `fixtures/` in this order:

1. compilation with Iris;
2. declaration generation;
3. FFI contract verification;
4. type checking of the TypeScript consumers, including assertions that ill-typed uses are rejected;
5. runtime tests in both directions across the language boundary.

## License

MIT
