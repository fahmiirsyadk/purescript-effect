module EffectUI.Head
  ( HeadEntry
  , title
  , lang
  , canonicalLink
  , namedMeta
  , propertyMeta
  ) where

foreign import data HeadEntry :: Type

foreign import title :: String -> HeadEntry

foreign import lang :: String -> HeadEntry

foreign import canonicalLink :: String -> HeadEntry

foreign import namedMeta :: String -> String -> HeadEntry

foreign import propertyMeta :: String -> String -> HeadEntry
