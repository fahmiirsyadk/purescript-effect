module Schemas
  ( Shape
  , Card
  , shapeSchema
  , cardSchema
  , sameCard
  , readCard
  , unitCircle
  ) where

import Data.Nullable (Nullable)
import Data.Unit (Unit)
import EffectTS (Eff)
import EffectTS.Literal (Literal)
import EffectTS.Option (Option)
import EffectTS.Schema (Schema, array, boolean, decodeUnknown, equivalence, int, literals, nullOr, number, option, optionFromNullOr, string, struct, taggedUnion)
import EffectTS.TaggedUnion (TaggedUnion, expand, tagged)
import Foreign (Foreign)

type Shape = TaggedUnion
  ( "Circle" :: { radius :: Number }
  , "Square" :: {}
  )

type Card =
  { title :: String
  , count :: Int
  , pinned :: Boolean
  , tone :: Literal ( calm :: Unit, loud :: Unit )
  , tags :: Array String
  , note :: Option String
  , cover :: Option String
  , owner :: Nullable String
  , shape :: Shape
  }

shapeSchema :: Schema Shape
shapeSchema = taggedUnion { "Circle": { radius: number }, "Square": {} }

cardSchema :: Schema Card
cardSchema = struct
  { title: string
  , count: int
  , pinned: boolean
  , tone: literals @( calm :: Unit, loud :: Unit )
  , tags: array string
  , note: option string
  , cover: optionFromNullOr string
  , owner: nullOr string
  , shape: shapeSchema
  }

sameCard :: Card -> Card -> Boolean
sameCard = equivalence cardSchema

readCard :: Foreign -> Eff ( "SchemaError" :: { message :: String } ) () Card
readCard = decodeUnknown cardSchema

unitCircle :: Shape
unitCircle = expand (tagged @"Circle" { radius: 1.0 } :: TaggedUnion ( "Circle" :: { radius :: Number } ))
