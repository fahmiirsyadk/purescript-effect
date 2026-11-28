-- Literal union: label, Eq, dan eliminator.
module Literals where

import Prelude

import Data.Unit (Unit)
import EffectTS.Literal (Literal, caseLiteral, literal, literalLabel, onLiteral)

type Theme = Literal ( light :: Unit, dark :: Unit )

light :: Theme
light = literal @"light"

toggle :: Theme -> Theme
toggle = caseLiteral
  # onLiteral @"light" (\_ -> literal @"dark")
  # onLiteral @"dark" (\_ -> literal @"light")

isLight :: Theme -> Boolean
isLight theme = theme == light

describe :: Theme -> String
describe theme = "theme " <> literalLabel theme
