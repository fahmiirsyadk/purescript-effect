module Edge where

import Prelude

import Data.Maybe (Maybe(..))
import EffectTS (Eff, Key, fail, key, service)

twice :: forall a. (a -> a) -> a -> a
twice f x = f (f x)

type Page a = { items :: Array a, "next-cursor" :: String, total :: Int }

firstPage :: Page Int
firstPage = { items: [ 1, 2 ], "next-cursor": "abc", total: 2 }

newtype Box a = Box { value :: a }

boxed :: Box String
boxed = Box { value: "contents" }

data Color = Red | Green

favorite :: Color
favorite = Green

findMaybe :: Int -> Maybe Int
findMaybe n = if n > 0 then Just n else Nothing

describe :: forall a. Show a => a -> String
describe = show

newtype Clock = Clock
  { now :: forall e r. Eff e r Number
  , add :: forall e r. Number -> Number -> Eff ("Overflow" :: { limit :: Number } | e) r Number
  }

clock :: Key "Clock" Clock
clock = key @"Clock"

addTwice :: forall e r. Number -> Eff ("Overflow" :: { limit :: Number } | e) ("Clock" :: Clock | r) Number
addTwice n = do
  Clock c <- service clock
  x <- c.add n n
  if x > 1000.0 then fail @"Overflow" { limit: 1000.0 } else c.add x x
