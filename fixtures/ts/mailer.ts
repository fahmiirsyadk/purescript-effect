// Infrastruktur yang ditulis tim TS dengan Effect biasa.
import { Effect } from "effect"

export interface SmtpError { readonly _tag: "SmtpError"; readonly code: number }

export const sendEmail = (to: string) => (body: string): Effect.Effect<void, SmtpError> =>
  to.endsWith("@contoh.id")
    ? Effect.log(`[mailer] email ke ${to}: ${body}`)
    : Effect.fail({ _tag: "SmtpError", code: 550 })
