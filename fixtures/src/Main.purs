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

--------------------------------------------------------------------------------
-- Domain

type User = { id :: Int, name :: String }

-- Error bertipe: label row = `_tag` di runtime.
type UserNotFound = { userId :: Int }
type NetworkError = { message :: String }

type RepoErrors e = ("UserNotFound" :: UserNotFound, "NetworkError" :: NetworkError | e)

-- Service: shape-nya record of functions (polimorfik di row agar bisa dipakai di mana saja).
-- newtype agar row requirement berisi monotype (newtype dihapus di runtime).
newtype UserRepo = UserRepo
  { findById :: forall e r. Int -> Eff (RepoErrors e) r User }

userRepo :: Key "UserRepo" UserRepo
userRepo = key @"UserRepo"

--------------------------------------------------------------------------------
-- Logika bisnis (murni deskripsi; tidak ada yang jalan sampai runMain)

findUser :: forall e r. Int -> Eff (RepoErrors e) ("UserRepo" :: UserRepo | r) User
findUser id = do
  UserRepo repo <- service userRepo
  repo.findById id

-- | Diekspor juga ke TypeScript (tipe di index.d.ts, dibuat gen/dts.ts atau gen/dts-iris.ts).
-- | `UserNotFound` sudah ditangani, jadi hanya `NetworkError` yang tersisa di row.
getUserName :: forall e r. Int -> Eff ("NetworkError" :: NetworkError | e) ("UserRepo" :: UserRepo | r) String
getUserName id =
  findUser id
    # map _.name
    # catchTag @"UserNotFound" (\{ userId } -> pure ("<tidak ada #" <> show userId <> ">"))

program :: forall e r. Eff e ("UserRepo" :: UserRepo | r) Unit
program = do
  log "Mulai: ambil 3 user secara paralel"
  names <- forEachPar [ 1, 2, 3 ] \id ->
    getUserName id
      # retry (exponential 50.0) 5
      # catchTag @"NetworkError" (\{ message } -> pure ("<gagal: " <> message <> ">"))
  log ("Hasil: " <> show names)
  for_ [ "tim@contoh.id", "luar@lain.com" ] \to ->
    sendEmail to ("hasil " <> show names)
      # catchTag @"SmtpError" (\{ code } -> log ("email ke " <> to <> " gagal, kode " <> show code))

--------------------------------------------------------------------------------
-- Implementasi service (flaky: 2 panggilan pertama gagal) + entry point

users :: Array User
users = [ { id: 1, name: "Ani" }, { id: 2, name: "Budi" } ]

flakyFindById :: Ref Int -> forall e r. Int -> Eff (RepoErrors e) r User
flakyFindById calls id = do
  n <- liftEffect (Ref.modify (_ + 1) calls)
  sleep 20.0
  when (n <= 2) do
    log ("panggilan #" <> show n <> " untuk user " <> show id <> " -> NetworkError")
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
