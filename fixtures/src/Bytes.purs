module Bytes (Bytes, fromLength, byteLength, doubled) where

import Prelude

foreign import data Bytes :: Type

foreign import fromLength :: Int -> Bytes

foreign import byteLength :: Bytes -> Int

doubled :: Bytes -> Int
doubled bytes = 2 * byteLength bytes
