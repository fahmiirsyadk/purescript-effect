module Bytes (Bytes, Uint8Array, fromLength, byteLength, doubled, asView) where

import Prelude

foreign import data Bytes :: Type

foreign import fromLength :: Int -> Bytes

foreign import byteLength :: Bytes -> Int

doubled :: Bytes -> Int
doubled bytes = 2 * byteLength bytes

foreign import data Uint8Array :: Type

foreign import asView :: Bytes -> Uint8Array
