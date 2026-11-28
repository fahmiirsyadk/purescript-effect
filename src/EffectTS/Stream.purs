module EffectTS.Stream
  ( Stream
  , callback
  , take
  , drop
  , tick
  , runCollect
  ) where

import Prelude

import Effect (Effect)
import EffectTS (Eff)
import EffectTS.Scope (Scoped)

foreign import data Stream :: Row Type -> Row Type -> Type -> Type

foreign import callback :: forall e r a. ((a -> Effect Unit) -> Eff e (Scoped r) Unit) -> Stream e r a

foreign import runCollect :: forall e r a. Stream e r a -> Eff e r (Array a)

foreign import take :: forall e r a. Int -> Stream e r a -> Stream e r a

foreign import drop :: forall e r a. Int -> Stream e r a -> Stream e r a

foreign import tick :: forall e r. Number -> Stream e r Unit

foreign import mapImpl :: forall e r a b. (a -> b) -> Stream e r a -> Stream e r b

instance Functor (Stream e r) where
  map = mapImpl
