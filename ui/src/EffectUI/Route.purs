module EffectUI.Route
  ( RouteDef
  , Routes
  , class RouteCases
  , path
  , make
  , catchAll
  , union
  , route
  , schema
  , parse
  , print
  , push
  , subscription
  ) where

import Data.Symbol (class IsSymbol, reflectSymbol)
import EffectTS.Option (Option)
import EffectTS.Schema (Schema, class StructFields)
import EffectTS.TaggedUnion (TaggedUnion)
import EffectUI.Component (Command, Subscription)
import Prim.Row as Row
import Prim.RowList (class RowToList, Cons, Nil, RowList)
import Type.Proxy (Proxy(..))

foreign import data RouteDef :: Row Type -> Type

foreign import data Routes :: Type -> Type

foreign import pathImpl :: forall params. String -> RouteDef params

foreign import makeImpl :: forall schemas params. String -> Record schemas -> RouteDef params

foreign import unionImpl :: forall defs a. Record defs -> Routes a

foreign import routeImpl :: forall params a. String -> Routes a -> Record params -> a

path :: String -> RouteDef ()
path = pathImpl

make
  :: forall schemas list params
   . RowToList schemas list
  => StructFields list params
  => String
  -> Record schemas
  -> RouteDef params
make = makeImpl

catchAll :: String -> RouteDef ( "*" :: String )
catchAll = pathImpl

class RouteCases :: RowList Type -> Row Type -> Constraint
class RouteCases list cases | list -> cases

instance RouteCases Nil ()

instance
  ( RouteCases tail rest
  , Row.Cons tag { params :: Record params, search :: {} } rest cases
  , Row.Lacks tag rest
  ) =>
  RouteCases (Cons tag (RouteDef params) tail) cases

union
  :: forall defs list cases
   . RowToList defs list
  => RouteCases list cases
  => Record defs
  -> Routes (TaggedUnion cases)
union = unionImpl

route
  :: forall @tag params rest cases
   . IsSymbol tag
  => Row.Cons tag { params :: Record params, search :: {} } rest cases
  => Routes (TaggedUnion cases)
  -> Record params
  -> TaggedUnion cases
route = routeImpl (reflectSymbol (Proxy :: Proxy tag))

foreign import schema :: forall a. Routes a -> Schema a

foreign import parse :: forall a. Routes a -> String -> Option a

foreign import print :: forall a. Routes a -> a -> String

foreign import push :: forall a m. Routes a -> a -> Command m

foreign import subscription :: forall a m. Routes a -> a -> (a -> m) -> Subscription m
