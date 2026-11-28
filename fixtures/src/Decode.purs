-- Schema dari TS, trySync, dan Nullable.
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

-- Dari `fixtures/ts/schemas.ts` (lihat `Decode.js`).
foreign import pointSchema :: Schema Point

-- `JSON.parse`, melempar untuk teks yang bukan JSON.
foreign import parseJson :: String -> Effect Foreign

readPoint
  :: String
  -> Eff ( "ParseFailed" :: { reason :: String }, "SchemaError" :: { message :: String } ) () Point
readPoint text = do
  json <- trySync @"ParseFailed" (\reason -> { reason }) (parseJson text)
  decodeUnknown pointSchema json

-- Semua error ditangani, jadi row error-nya kosong.
describePoint :: String -> Eff () () String
describePoint text =
  map (\point -> if point.x < point.y then "naik" else "datar") (readPoint text)
    # catchAll (\tag -> pure ("gagal: " <> tag))

nonEmpty :: String -> Nullable String
nonEmpty text = if text == "" then null else notNull text
