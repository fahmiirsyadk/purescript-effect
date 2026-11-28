-- Kasus ADT untuk generator .d.ts (Iris: ADT -> discriminated union)
module Adt where

import Prelude

import Data.Maybe (Maybe(..))
import Effect.Ref as Ref

data Shape = Circle Number | Rect Number Number | Empty

data Pair a b = Pair a b

data Tree a = Leaf | Node (Tree a) a (Tree a)

data Wrapper = Wrapper { x :: Int }

area :: Shape -> Number
area = case _ of
  Circle r -> 3.0 * r * r
  Rect w h -> w * h
  Empty -> 0.0

shapes :: Array Shape
shapes = [ Circle 1.0, Rect 2.0 3.0, Empty ]

swap :: forall a b. Pair a b -> Pair b a
swap (Pair a b) = Pair b a

sumTree :: Tree Int -> Int
sumTree = case _ of
  Leaf -> 0
  Node l v r -> sumTree l + v + sumTree r

sample :: Tree Int
sample = Node (Node Leaf 1 Leaf) 2 Leaf

headOr :: forall a. a -> Array a -> a
headOr d _ = d

lookupAge :: String -> Maybe Int
lookupAge name = if name == "ani" then Just 30 else Nothing

cursor :: { "next-cursor" :: String, total :: Int } -> String
cursor r = r."next-cursor"

-- tipe foreign dari library (qualified import)
newCounter :: Ref.Ref Int -> Ref.Ref Int
newCounter r = r
