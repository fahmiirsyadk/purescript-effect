module EffectTS.Literal
  ( Literal
  , literal
  , onLiteral
  , caseLiteral
  , literalLabel
  ) where

import Data.Eq (class Eq)
import Data.Symbol (class IsSymbol, reflectSymbol)
import Data.Unit (Unit)
import Prim.Row as Row
import Type.Proxy (Proxy(..))

foreign import data Literal :: Row Type -> Type

foreign import literalImpl :: forall r. String -> Literal r

literal :: forall @l r' r. IsSymbol l => Row.Cons l Unit r' r => Literal r
literal = literalImpl (reflectSymbol (Proxy :: Proxy l))

foreign import onLiteralImpl :: forall rest r a. String -> (Unit -> a) -> (Literal rest -> a) -> Literal r -> a

foreign import caseLiteralImpl :: forall a. Literal () -> a

onLiteral
  :: forall @l rest r a
   . IsSymbol l
  => Row.Cons l Unit rest r
  => (Unit -> a)
  -> (Literal rest -> a)
  -> Literal r
  -> a
onLiteral = onLiteralImpl (reflectSymbol (Proxy :: Proxy l))

caseLiteral :: forall a. Literal () -> a
caseLiteral = caseLiteralImpl

foreign import literalLabel :: forall r. Literal r -> String

foreign import eqLiteralImpl :: forall r. Literal r -> Literal r -> Boolean

instance Eq (Literal r) where
  eq = eqLiteralImpl
