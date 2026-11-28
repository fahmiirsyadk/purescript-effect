module EffectTS.Schema
  ( Schema
  , decodeUnknown
  ) where

import EffectTS (Eff)
import Foreign (Foreign)

foreign import data Schema :: Type -> Type

foreign import decodeUnknown
  :: forall a e r. Schema a -> Foreign -> Eff ( "SchemaError" :: { message :: String } | e ) r a
