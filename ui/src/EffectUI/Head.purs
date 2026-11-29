module EffectUI.Head
  ( HeadEntry
  , JsonLd
  , title
  , lang
  , canonicalLink
  , namedMeta
  , propertyMeta
  , toJsonLd
  , jsonLd
  ) where

foreign import data HeadEntry :: Type

foreign import data JsonLd :: Type

foreign import title :: String -> HeadEntry

foreign import lang :: String -> HeadEntry

foreign import canonicalLink :: String -> HeadEntry

foreign import namedMeta :: String -> String -> HeadEntry

foreign import propertyMeta :: String -> String -> HeadEntry

foreign import toJsonLd :: forall r. Record r -> JsonLd

foreign import jsonLd :: JsonLd -> HeadEntry
