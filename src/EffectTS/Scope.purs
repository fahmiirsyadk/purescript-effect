module EffectTS.Scope
  ( Scope
  , Scoped
  , Closeable
  , acquireRelease
  , addFinalizer
  , scoped
  , forkScoped
  , forkScope
  , provideScope
  , closeScope
  , fiberRunner
  ) where

import Prelude

import Effect (Effect)
import EffectTS (Eff)

foreign import data Scope :: Type

type Scoped r = ( "Scope" :: Scope | r )

foreign import data Closeable :: Type

foreign import acquireRelease :: forall e r a. Eff e r a -> (a -> Eff () () Unit) -> Eff e (Scoped r) a

foreign import addFinalizer :: forall e r. Eff () () Unit -> Eff e (Scoped r) Unit

foreign import scoped :: forall e r a. Eff e (Scoped r) a -> Eff e r a

foreign import forkScoped :: forall e e' r a. Eff e r a -> Eff e' (Scoped r) Unit

foreign import forkScope :: forall e r. Eff e (Scoped r) Closeable

foreign import provideScope :: forall e r a. Closeable -> Eff e (Scoped r) a -> Eff e r a

foreign import closeScope :: Closeable -> Effect Unit

foreign import fiberRunner :: forall e r. Eff e (Scoped r) (Eff () () Unit -> Effect Unit)
