module Main where

import Prelude

import Data.Array (find)
import Data.Foldable (for_)
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Ref (Ref)
import Effect.Ref as Ref
import EffectTS (Eff, Key, catchTag, exponential, fail, forEachPar, key, layerSucceed, log, provide, retry, runMain, service, sleep)
import Mailer (sendEmail)

type User = { id :: Int, name :: String }

type UserNotFound = { userId :: Int }
type NetworkError = { message :: String }

type RepoErrors e = ("UserNotFound" :: UserNotFound, "NetworkError" :: NetworkError | e)

newtype UserRepo = UserRepo
  { findById :: forall e r. Int -> Eff (RepoErrors e) r User }

userRepo :: Key "UserRepo" UserRepo
userRepo = key @"UserRepo"

findUser :: forall e r. Int -> Eff (RepoErrors e) ("UserRepo" :: UserRepo | r) User
findUser id = do
  UserRepo repo <- service userRepo
  repo.findById id

getUserName :: forall e r. Int -> Eff ("NetworkError" :: NetworkError | e) ("UserRepo" :: UserRepo | r) String
getUserName id =
  findUser id
    # map _.name
    # catchTag @"UserNotFound" (\{ userId } -> pure ("<no user #" <> show userId <> ">"))

program :: forall e r. Eff e ("UserRepo" :: UserRepo | r) Unit
program = do
  log "Start: fetching 3 users in parallel"
  names <- forEachPar [ 1, 2, 3 ] \id ->
    getUserName id
      # retry (exponential 50.0) 5
      # catchTag @"NetworkError" (\{ message } -> pure ("<failed: " <> message <> ">"))
  log ("Result: " <> show names)
  for_ [ "team@example.com", "someone@example.org" ] \to ->
    sendEmail to ("result " <> show names)
      # catchTag @"SmtpError" (\{ code } -> log ("email to " <> to <> " failed with code " <> show code))

users :: Array User
users = [ { id: 1, name: "Ani" }, { id: 2, name: "Budi" } ]

flakyFindById :: Ref Int -> forall e r. Int -> Eff (RepoErrors e) r User
flakyFindById calls id = do
  n <- liftEffect (Ref.modify (_ + 1) calls)
  sleep 20.0
  when (n <= 2) do
    log ("call #" <> show n <> " for user " <> show id <> " -> NetworkError")
    fail @"NetworkError" { message: "timeout" }
  case find (\u -> u.id == id) users of
    Just u -> pure u
    Nothing -> fail @"UserNotFound" { userId: id }

main :: Effect Unit
main = do
  calls <- Ref.new 0
  let
    repo :: UserRepo
    repo = UserRepo { findById: flakyFindById calls }
  runMain (program # provide (layerSucceed userRepo repo))
