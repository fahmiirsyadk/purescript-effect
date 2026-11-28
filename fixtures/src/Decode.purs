module Decode
  ( Point
  , pointSchema
  , parseJson
  , readPoint
  , describePoint
  , nonEmpty
  ) where

import Prelude

import Data.Nullable (Nullable, notNull, null)
import Effect (Effect)
import EffectTS (Eff, catchAll, trySync)
import EffectTS.Schema (Schema, decodeUnknown)
import Foreign (Foreign)

type Point = { x :: Number, y :: Number }

foreign import pointSchema :: Schema Point

foreign import parseJson :: String -> Effect Foreign

readPoint
  :: String
  -> Eff ( "ParseFailed" :: { reason :: String }, "SchemaError" :: { message :: String } ) () Point
readPoint text = do
  json <- trySync @"ParseFailed" (\reason -> { reason }) (parseJson text)
  decodeUnknown pointSchema json

describePoint :: String -> Eff () () String
describePoint text =
  map (\point -> if point.x < point.y then "rising" else "flat") (readPoint text)
    # catchAll (\tag -> pure ("failed: " <> tag))

nonEmpty :: String -> Nullable String
nonEmpty text = if text == "" then null else notNull text
