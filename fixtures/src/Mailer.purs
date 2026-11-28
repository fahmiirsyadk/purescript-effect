module Mailer (SmtpError, sendEmail) where

import Prelude

import EffectTS (Eff)

type SmtpError = { code :: Int }

foreign import sendEmail :: forall e r. String -> String -> Eff ("SmtpError" :: SmtpError | e) r Unit
