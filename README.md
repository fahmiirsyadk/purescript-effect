# purescript-effect

Binding PureScript ke [Effect](https://effect.website) v4 untuk compiler Iris, plus dua tool:
generator `.d.ts` dan checker kontrak FFI. Sintaks dan type checker dari PureScript, runtime dari Effect:
`Eff err req a` di PureScript adalah objek `Effect<A, E, R>` asli di runtime.

## Isi

| Bagian | Isi |
|---|---|
| `src/EffectTS.purs` | `Eff`: Monad, error bertipe (`fail`/`catchTag`/`catchAll`), service (`key`/`service`/`provide`), `retry`, `forEachPar`, `tryPromise`, `sleep` |
| `src/EffectTS/Option.purs` | `Option` Effect asli; logika PureScript tetap memakai `Maybe` |
| `src/EffectTS/Schema.purs` | `Schema` Effect dari TS sebagai decoder (`decodeUnknown`) |
| `src/EffectTS/Literal.purs` | Union string literal (`Schema.Literals`): `Literal ( light :: Unit, dark :: Unit )` = `"light" \| "dark"` |
| `src/EffectTS/TaggedUnion.purs` | Tagged union `{ _tag, ...fields }` (`Schema.TaggedStruct`, `TaggedEnum`) |
| `ps-effect-dts` | Menulis `index.d.ts` di samping setiap modul output Iris, dari `iris watch query` |
| `ps-effect-check-ffi` | Memastikan implementasi setiap `foreign import` cocok dengan tipe yang diklaim PureScript |
| `fixtures/` | Package contoh dan uji: ADT, kasus tepi generator, service, FFI dari TS |

## Memakai dari project lain

Iris membaca workspace Spago, jadi package ini ditambahkan sebagai `extraPackages`. Selama repo belum
di-push, pakai path lokal; setelahnya, git ref:

```yaml
# spago.yaml project
package:
  dependencies:
    - effect-ts
workspace:
  extraPackages:
    effect-ts:
      path: ../purescript-effect
      # atau:
      # git: https://github.com/<owner>/purescript-effect.git
      # ref: v0.1.0
```

Tooling-nya dari npm (atau `file:` / git dependency), dengan `effect` sebagai peer dependency:

```json
{
  "devDependencies": { "purescript-effect": "file:../purescript-effect" },
  "scripts": {
    "ps:build": "cd ps && iris build && ps-effect-dts output",
    "ps:check-ffi": "cd ps && ps-effect-check-ffi output"
  }
}
```

Iris memanggil `spago` untuk me-resolve package, jadi `spago` harus ada di `PATH` (mis. sebagai devDependency).

## Aturan konvensi

- Label row error = nilai `_tag` di runtime: `("UserNotFound" :: { userId :: Int } | e)`.
- Label row requirement = key string `Context.Service`: `key @"UserRepo"` ↔ `Context.Service(...)("UserRepo")`.
- Service yang method-nya polimorfik dibungkus `newtype`, karena `Row.Cons` tidak menerima tipe rank-N.
- Fungsi PureScript di-curry, dan `.d.ts` hasil generator mencerminkan hal itu: implementasi service di TS
  untuk method dua argumen ditulis `(a) => (b) => …`.
- `runMain` hanya menerima `Eff () () Unit`. Program yang lupa `provide` atau lupa menangani error ditolak compiler.
- File FFI boleh me-re-export dari file `.ts`. Path-nya harus benar dari folder source maupun dari
  `output/<Modul>/` (keduanya dua level di bawah root workspace), dan checker lalu memeriksa tipenya penuh.

## Pemetaan generator (PS → TS)

| PureScript | TypeScript |
|---|---|
| `Eff ("A" :: F \| e) ("S" :: Svc \| r) a` | `Effect<A, Tagged<"A", F> \| E, ServiceId<"S"> \| R>` |
| `Key "S" Svc` / `Layer "S" Svc` | `Context.Service<ServiceId<"S">, Svc>` / `Layer.Layer<ServiceId<"S">>` |
| `Option a`, `Literal r`, `TaggedUnion r` | `Option<A>`, union literal, union `Tagged<…>` |
| `Schema a` (`EffectTS.Schema`) | `Schema.Decoder<A>` |
| `Foreign` (`foreign`), `Nullable a` (`nullable`) | `unknown`, `A \| null` |
| `NonEmptyArray a` | `readonly [A, ...A[]]` |
| `a -> b -> c` | `(arg: A) => (arg: B) => C` (curried, sesuai runtime) |
| `{ a :: T }`, `Array a` | `{ readonly a: T }`, `ReadonlyArray<A>` |
| `Effect a` | `() => A` |
| ADT | discriminated union sesuai runtime Iris (`{ tag, _1, … }`, nullary = string) |

## Jebakan semantik `Number` di Iris

- Tulis perbandingan dengan `<` / `<=`. Iris mengompilasi `a > b` menjadi `!(a <= b)`, yang true untuk NaN.
- `mod` pada `Number` selalu 0. Pakai `%` dari `Data.Number`.
- `show 120.0` adalah `"120.0"`. Untuk `String(n)` JS pakai `Data.Number.Format.toString`.
- `min`/`max` dari Prelude tidak meneruskan NaN; `Data.Number.min`/`max` meneruskan.

## Pengembangan

```bash
npm install   # juga membangun tool ke dist/ (prepare)
npm test      # build fixture -> .d.ts -> cek FFI -> tsc -> uji runtime
```
