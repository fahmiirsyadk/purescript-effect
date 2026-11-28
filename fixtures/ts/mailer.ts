import { Effect } from "effect"

export interface SmtpError { readonly _tag: "SmtpError"; readonly code: number }

export const sendEmail = (to: string) => (body: string): Effect.Effect<void, SmtpError> =>
  to.endsWith("@example.com")
    ? Effect.log(`[mailer] email to ${to}: ${body}`)
    : Effect.fail({ _tag: "SmtpError", code: 550 })
