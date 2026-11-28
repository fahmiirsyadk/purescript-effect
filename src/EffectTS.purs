module EffectTS
  ( Eff
  , succeed
  , fail
  , die
  , catchTag
  , catchAll
  , orDie
  , Key
  , key
  , service
  , Layer
  , layerSucceed
  , provide
  , Schedule
  , exponential
  , spaced
  , retry
  , Promise
  , tryPromise
  , trySync
  , sleep
  , log
  , forEachPar
  , callback
  , never
  , forever
  , optional
  , timeoutOption
  , tapError
  , runSync
  , runMain
  ) where

import Prelude

import Data.Maybe (Maybe(..))
import Data.Symbol (class IsSymbol, reflectSymbol)
import Effect (Effect)
import Effect.Class (class MonadEffect)
import Prim.Row as Row
import Type.Proxy (Proxy(..))

foreign import data Eff :: Row Type -> Row Type -> Type -> Type

foreign import succeed :: forall e r a. a -> Eff e r a
foreign import mapImpl :: forall e r a b. (a -> b) -> Eff e r a -> Eff e r b
foreign import flatMapImpl :: forall e r a b. Eff e r a -> (a -> Eff e r b) -> Eff e r b
foreign import liftEffectImpl :: forall e r a. Effect a -> Eff e r a

instance Functor (Eff e r) where
  map = mapImpl

instance Apply (Eff e r) where
  apply = ap

instance Applicative (Eff e r) where
  pure = succeed

instance Bind (Eff e r) where
  bind = flatMapImpl

instance Monad (Eff e r)

instance MonadEffect (Eff e r) where
  liftEffect = liftEffectImpl

foreign import failImpl :: forall fields e r a. String -> Record fields -> Eff e r a

fail
  :: forall @tag fields e' e r a
   . IsSymbol tag
  => Row.Cons tag (Record fields) e' e
  => Record fields
  -> Eff e r a
fail = failImpl (reflectSymbol (Proxy :: Proxy tag))

foreign import catchTagImpl
  :: forall fields e e' r a. String -> (Record fields -> Eff e' r a) -> Eff e r a -> Eff e' r a

catchTag
  :: forall @tag fields e e' r a
   . IsSymbol tag
  => Row.Cons tag (Record fields) e' e
  => (Record fields -> Eff e' r a)
  -> Eff e r a
  -> Eff e' r a
catchTag = catchTagImpl (reflectSymbol (Proxy :: Proxy tag))

foreign import catchAllImpl :: forall e e' r a. (String -> Eff e' r a) -> Eff e r a -> Eff e' r a

catchAll :: forall e e' r a. (String -> Eff e' r a) -> Eff e r a -> Eff e' r a
catchAll = catchAllImpl

foreign import die :: forall e r a. String -> Eff e r a

foreign import orDie :: forall e r a. Eff e r a -> Eff () r a

foreign import data Key :: Symbol -> Type -> Type
foreign import keyImpl :: forall label shape. String -> Key label shape

key :: forall @label shape. IsSymbol label => Key label shape
key = keyImpl (reflectSymbol (Proxy :: Proxy label))

foreign import serviceImpl :: forall label shape e r. Key label shape -> Eff e r shape

service
  :: forall label shape r' r e
   . Row.Cons label shape r' r
  => Key label shape
  -> Eff e r shape
service = serviceImpl

foreign import data Layer :: Symbol -> Type -> Type
foreign import layerSucceed :: forall label shape. Key label shape -> shape -> Layer label shape

foreign import provideImpl :: forall label shape e r r' a. Layer label shape -> Eff e r' a -> Eff e r a

provide
  :: forall label shape e r r' a
   . Row.Cons label shape r r'
  => Layer label shape
  -> Eff e r' a
  -> Eff e r a
provide = provideImpl

foreign import data Schedule :: Type
foreign import exponential :: Number -> Schedule
foreign import spaced :: Number -> Schedule

foreign import retry :: forall e r a. Schedule -> Int -> Eff e r a -> Eff e r a

foreign import data Promise :: Type -> Type

foreign import tryPromiseImpl
  :: forall fields e r a. String -> (String -> Record fields) -> Effect (Promise a) -> Eff e r a

tryPromise
  :: forall @tag fields e' e r a
   . IsSymbol tag
  => Row.Cons tag (Record fields) e' e
  => (String -> Record fields)
  -> Effect (Promise a)
  -> Eff e r a
tryPromise = tryPromiseImpl (reflectSymbol (Proxy :: Proxy tag))

foreign import trySyncImpl
  :: forall fields e r a. String -> (String -> Record fields) -> Effect a -> Eff e r a

trySync
  :: forall @tag fields e' e r a
   . IsSymbol tag
  => Row.Cons tag (Record fields) e' e
  => (String -> Record fields)
  -> Effect a
  -> Eff e r a
trySync = trySyncImpl (reflectSymbol (Proxy :: Proxy tag))

foreign import sleep :: forall e r. Number -> Eff e r Unit
foreign import log :: forall e r. String -> Eff e r Unit

foreign import forEachPar :: forall e r a b. Array a -> (a -> Eff e r b) -> Eff e r (Array b)

foreign import runMain :: Eff () () Unit -> Effect Unit

foreign import callback :: forall e r a. ((a -> Effect Unit) -> Effect (Effect Unit)) -> Eff e r a

foreign import never :: forall e r a. Eff e r a

foreign import forever :: forall e r a b. Eff e r a -> Eff e r b

foreign import optionalImpl :: forall e e' r a. (a -> Maybe a) -> Maybe a -> Eff e r a -> Eff e' r (Maybe a)

optional :: forall e e' r a. Eff e r a -> Eff e' r (Maybe a)
optional = optionalImpl Just Nothing

foreign import timeoutOptionImpl :: forall e r a. (a -> Maybe a) -> Maybe a -> Number -> Eff e r a -> Eff e r (Maybe a)

timeoutOption :: forall e r a. Number -> Eff e r a -> Eff e r (Maybe a)
timeoutOption = timeoutOptionImpl Just Nothing

foreign import tapErrorImpl :: forall e r a. (String -> Eff () r Unit) -> Eff e r a -> Eff e r a

tapError :: forall e r a. (String -> Eff () r Unit) -> Eff e r a -> Eff e r a
tapError = tapErrorImpl

foreign import runSync :: forall a. Eff () () a -> Effect a
