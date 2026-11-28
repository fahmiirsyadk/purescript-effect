import { Schema } from "effect"

export const pointSchema = Schema.Struct({ x: Schema.Number, y: Schema.Number })

export const parseJson = (text: string) => (): unknown => JSON.parse(text)
