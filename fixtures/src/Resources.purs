module Resources
  ( Events
  , newEvents
  , readEvents
  , lifecycle
  , waitForSignal
  , firstOf
  , slowValue
  , countedForever
  , childScopes
  , runnerOutcome
  , numbers
  , ticks
  , recoveredTag
  , syncValue
  , joinWords
  , (<+>)
  , neverEmits
  ) where

import Prelude

import Data.Maybe (Maybe)
import Data.Void (Void)
import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Ref (Ref)
import Effect.Ref as Ref
import EffectTS (Eff, callback, catchAll, fail, forever, optional, runSync, sleep, tapError, timeoutOption)
import EffectTS.Scope (acquireRelease, addFinalizer, closeScope, fiberRunner, forkScope, provideScope, scoped)
import EffectTS.Stream (Stream)
import EffectTS.Stream as Stream

type Events = Ref (Array String)

newEvents :: Effect Events
newEvents = Ref.new []

readEvents :: Events -> Effect (Array String)
readEvents = Ref.read

record :: forall e r. Events -> String -> Eff e r Unit
record events entry = liftEffect (Ref.modify_ (_ <> [ entry ]) events)

lifecycle :: Events -> Eff () () Unit
lifecycle events = scoped do
  value <- acquireRelease (record events "acquire" $> 1) (\_ -> record events "release")
  addFinalizer (record events "finalize")
  record events ("use " <> show value)

waitForSignal :: ((String -> Effect Unit) -> Effect Unit) -> Events -> Eff () () String
waitForSignal subscribe events = callback \resume -> do
  subscribe resume
  pure (Ref.modify_ (_ <> [ "cleanup" ]) events)

firstOf :: Eff () () (Maybe Int)
firstOf = optional (fail @"Missing" {} :: Eff ( "Missing" :: {} ) () Int)

slowValue :: Number -> Eff () () (Maybe String)
slowValue limit = timeoutOption limit (sleep 50.0 $> "late")

countedForever :: Events -> Eff () () (Maybe Unit)
countedForever events = timeoutOption 35.0 (forever (record events "tick" *> sleep 10.0))

childScopes :: Events -> Eff () () Unit
childScopes events = scoped do
  child <- forkScope
  provideScope child (addFinalizer (record events "child closed"))
  record events "child open"
  liftEffect (closeScope child)
  record events "after close"

runnerOutcome :: Events -> Eff () () Unit
runnerOutcome events = scoped do
  run <- fiberRunner
  liftEffect (run (record events "first" *> sleep 1000.0 *> record events "never"))
  liftEffect (run (record events "second"))
  sleep 20.0

numbers :: Eff () () (Array Int)
numbers = Stream.runCollect (Stream.take 3 source)
  where
  source :: Stream () () Int
  source = Stream.callback \emit -> liftEffect (emit 1 *> emit 2 *> emit 3)

ticks :: Eff () () (Array String)
ticks = Stream.runCollect (Stream.take 2 (map (\_ -> "tick") (Stream.drop 1 (Stream.tick 5.0))))

recoveredTag :: Events -> Eff () () String
recoveredTag events =
  (fail @"Broken" {} :: Eff ( "Broken" :: {} ) () String)
    # tapError (\tag -> record events ("saw " <> tag))
    # catchAll (\tag -> pure ("recovered " <> tag))

syncValue :: Effect Int
syncValue = runSync (pure 41 <#> (_ + 1))

joinWords :: String -> String -> String
joinWords left right = left <> " " <> right

infixr 5 joinWords as <+>

neverEmits :: Stream () () Void
neverEmits = Stream.callback \_ -> pure unit
