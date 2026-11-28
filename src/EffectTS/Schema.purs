-- | `Schema` Effect sebagai decoder: nilainya dibuat di TypeScript (`Schema.Struct(...)`,
-- | dsb.) lalu dibawa ke PureScript lewat FFI, dan dipakai untuk memeriksa data dari luar
-- | (JSON, storage) di dalam `Eff`.
-- |
-- | ```purescript
-- | foreign import profileSchema :: Schema { followers :: Number }
-- |
-- | loadProfile :: Eff ( "SchemaError" :: { message :: String } ) () { followers :: Number }
-- | loadProfile = decodeUnknown profileSchema =<< fetchJson url
-- | ```
module EffectTS.Schema
  ( Schema
  , decodeUnknown
  ) where

import EffectTS (Eff)
import Foreign (Foreign)

-- | Di TypeScript menjadi `Schema.Decoder<A>`: schema apa pun yang hasil decode-nya `A`
-- | dan tidak butuh service.
foreign import data Schema :: Type -> Type

-- | `Schema.decodeUnknownEffect`. Gagal dengan `SchemaError` asli Effect (`_tag` dan
-- | `message`-nya terbaca dari PureScript).
foreign import decodeUnknown
  :: forall a e r. Schema a -> Foreign -> Eff ( "SchemaError" :: { message :: String } | e ) r a
