import { Schema } from "effect";

export const decodeUnknown = (schema) => (input) => Schema.decodeUnknownEffect(schema)(input);
