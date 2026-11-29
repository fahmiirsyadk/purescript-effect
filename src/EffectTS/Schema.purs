module EffectTS.Schema
  ( Schema
  , decodeUnknown
  , equivalence
  , string
  , number
  , int
  , boolean
  , array
  , option
  , optionFromNullOr
  , nullOr
  , suspend
  , class StructFields
  , struct
  , class LiteralLabels
  , literalLabels
  , literals
  , class TaggedCases
  , taggedUnion
  ) where

import Prelude

import Data.Nullable (Nullable)
import Data.Symbol (class IsSymbol, reflectSymbol)
import EffectTS (Eff)
import EffectTS.Literal (Literal)
import EffectTS.Option (Option)
import EffectTS.TaggedUnion (TaggedUnion)
import Foreign (Foreign)
import Prim.Row as Row
import Prim.RowList (class RowToList, Cons, Nil, RowList)
import Type.Proxy (Proxy(..))

foreign import data Schema :: Type -> Type

type role Schema representational

foreign import decodeUnknown
  :: forall a e r. Schema a -> Foreign -> Eff ( "SchemaError" :: { message :: String } | e ) r a

foreign import equivalence :: forall a. Schema a -> a -> a -> Boolean

foreign import string :: Schema String

foreign import number :: Schema Number

foreign import int :: Schema Int

foreign import boolean :: Schema Boolean

foreign import array :: forall a. Schema a -> Schema (Array a)

foreign import option :: forall a. Schema a -> Schema (Option a)

foreign import optionFromNullOr :: forall a. Schema a -> Schema (Option a)

foreign import nullOr :: forall a. Schema a -> Schema (Nullable a)

foreign import suspend :: forall a. (Unit -> Schema a) -> Schema a

foreign import structImpl :: forall schemas a. Record schemas -> Schema a

foreign import literalsImpl :: forall a. Array String -> Schema a

foreign import taggedUnionImpl :: forall cases a. Record cases -> Schema a

class StructFields :: RowList Type -> Row Type -> Constraint
class StructFields list types | list -> types

instance StructFields Nil ()

instance
  ( StructFields tail rest
  , Row.Cons label a rest types
  , Row.Lacks label rest
  ) =>
  StructFields (Cons label (Schema a) tail) types

struct
  :: forall schemas list types
   . RowToList schemas list
  => StructFields list types
  => Record schemas
  -> Schema (Record types)
struct = structImpl

class LiteralLabels :: RowList Type -> Constraint
class LiteralLabels list where
  literalLabels :: forall proxy. proxy list -> Array String

instance LiteralLabels Nil where
  literalLabels _ = []

instance (IsSymbol label, LiteralLabels tail) => LiteralLabels (Cons label Unit tail) where
  literalLabels _ = [ reflectSymbol (Proxy :: Proxy label) ] <> literalLabels (Proxy :: Proxy tail)

literals :: forall @r list. RowToList r list => LiteralLabels list => Schema (Literal r)
literals = literalsImpl (literalLabels (Proxy :: Proxy list))

class TaggedCases :: RowList Type -> Row Type -> Constraint
class TaggedCases list cases | list -> cases

instance TaggedCases Nil ()

instance
  ( RowToList schemas fieldList
  , StructFields fieldList fields
  , TaggedCases tail rest
  , Row.Cons tag (Record fields) rest cases
  , Row.Lacks tag rest
  ) =>
  TaggedCases (Cons tag (Record schemas) tail) cases

taggedUnion
  :: forall schemas list cases
   . RowToList schemas list
  => TaggedCases list cases
  => Record schemas
  -> Schema (TaggedUnion cases)
taggedUnion = taggedUnionImpl
