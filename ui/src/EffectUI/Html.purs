module EffectUI.Html
  ( H
  , Builder
  , Child
  , Mount
  , MountDef
  , Attr
  , Pointer
  , Key
  , attribute
  , (:=)
  , element
  , text
  , empty
  , node
  , class_
  , attr
  , attrs
  , style
  , children
  , key
  , id
  , on
  , onPointer
  , onKey
  , onMount
  , mountStream
  , issue
  , issueSilent
  , mapMount
  ) where

import Prelude

import Data.Maybe (Maybe)
import Data.Nullable (Nullable, toNullable)
import Data.Void (Void)
import EffectTS.Stream (Stream)
import Web.DOM.Element (Element)

foreign import data H :: Type -> Type

foreign import data Builder :: Type -> Type

foreign import data Child :: Type -> Type

foreign import data Mount :: Type -> Type

foreign import data MountDef :: Type -> Type

type Attr = { name :: String, value :: String }

type Pointer = { button :: Int, shift :: Boolean, ctrl :: Boolean, alt :: Boolean, meta :: Boolean }

type Key = { key :: String }

attribute :: String -> String -> Attr
attribute name value = { name, value }

infix 4 attribute as :=

foreign import element :: forall m. String -> H m -> Builder m

foreign import text :: forall m. String -> Child m

foreign import empty :: forall m. Child m

foreign import node :: forall m. Builder m -> Child m

foreign import class_ :: forall m. String -> Builder m -> Builder m

foreign import attr :: forall m. String -> String -> Builder m -> Builder m

foreign import attrs :: forall m. Array Attr -> Builder m -> Builder m

foreign import style :: forall m. Array Attr -> Builder m -> Builder m

foreign import children :: forall m. Array (Child m) -> Builder m -> Builder m

foreign import key :: forall m. String -> Builder m -> Builder m

foreign import id :: forall m. String -> Builder m -> Builder m

foreign import on :: forall m. String -> m -> Builder m -> Builder m

foreign import onPointerImpl :: forall m. String -> Boolean -> (Pointer -> Nullable m) -> Builder m -> Builder m

foreign import onKeyImpl :: forall m. String -> Boolean -> (Key -> Nullable m) -> Builder m -> Builder m

onPointer :: forall m. String -> Boolean -> (Pointer -> Maybe m) -> Builder m -> Builder m
onPointer event preventDefault handler = onPointerImpl event preventDefault (handler >>> toNullable)

onKey :: forall m. String -> Boolean -> (Key -> Maybe m) -> Builder m -> Builder m
onKey event preventDefault handler = onKeyImpl event preventDefault (handler >>> toNullable)

foreign import onMount :: forall m. Mount m -> Builder m -> Builder m

foreign import mountStream :: forall a. String -> (Element -> Stream () () a) -> MountDef a

foreign import issue :: forall a. MountDef a -> Mount a

foreign import issueSilent :: forall m. MountDef Void -> Mount m

foreign import mapMount :: forall a m. (a -> m) -> Mount a -> Mount m
