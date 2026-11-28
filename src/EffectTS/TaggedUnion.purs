module EffectTS.TaggedUnion
  ( TaggedUnion
  , tagged
  , on
  , case_
  , expand
  ) where

import Data.Symbol (class IsSymbol, reflectSymbol)
import Prim.Row as Row
import Type.Proxy (Proxy(..))

foreign import data TaggedUnion :: Row Type -> Type

foreign import taggedImpl :: forall fields r. String -> Record fields -> TaggedUnion r

tagged
  :: forall @tag fields r' r
   . IsSymbol tag
  => Row.Cons tag (Record fields) r' r
  => Record fields
  -> TaggedUnion r
tagged = taggedImpl (reflectSymbol (Proxy :: Proxy tag))

foreign import onImpl :: forall fields rest r a. String -> (Record fields -> a) -> (TaggedUnion rest -> a) -> TaggedUnion r -> a

foreign import caseImpl :: forall a. TaggedUnion () -> a

on
  :: forall @tag fields rest r a
   . IsSymbol tag
  => Row.Cons tag (Record fields) rest r
  => (Record fields -> a)
  -> (TaggedUnion rest -> a)
  -> TaggedUnion r
  -> a
on = onImpl (reflectSymbol (Proxy :: Proxy tag))

case_ :: forall a. TaggedUnion () -> a
case_ = caseImpl

foreign import expandImpl :: forall small big. TaggedUnion small -> TaggedUnion big

expand :: forall small rest big. Row.Union small rest big => TaggedUnion small -> TaggedUnion big
expand = expandImpl
