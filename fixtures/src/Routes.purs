module Routes
  ( Page
  , pages
  , home
  , item
  , itemPath
  , parsePage
  ) where

import EffectTS.Option (Option)
import EffectTS.Schema (int)
import EffectTS.TaggedUnion (TaggedUnion)
import EffectUI.Route (Routes, catchAll, make, parse, path, print, route, union)

type Page = TaggedUnion
  ( "Home" :: { params :: {}, search :: {} }
  , "Item" :: { params :: { id :: Int }, search :: {} }
  , "Missing" :: { params :: { "*" :: String }, search :: {} }
  )

pages :: Routes Page
pages = union
  { "Home": path "/"
  , "Item": make "/items/:id" { id: int }
  , "Missing": catchAll "/*"
  }

home :: Page
home = route @"Home" pages {}

item :: Int -> Page
item id = route @"Item" pages { id }

itemPath :: Int -> String
itemPath id = print pages (item id)

parsePage :: String -> Option Page
parsePage = parse pages
