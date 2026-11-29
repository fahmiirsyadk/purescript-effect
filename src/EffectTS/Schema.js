import { Schema } from "effect";

export const decodeUnknown = (schema) => (input) => Schema.decodeUnknownEffect(schema)(input);

export const equivalence = (schema) => {
  const equals = Schema.toEquivalence(schema);
  return (a) => (b) => equals(a, b);
};

export const string = Schema.String;

export const number = Schema.Number;

export const int = Schema.Int;

export const boolean = Schema.Boolean;

/**
 * @template A
 * @param {import("effect").Schema.Codec<A, unknown>} value
 * @returns {import("effect").Schema.Codec<ReadonlyArray<A>, unknown>}
 */
export const array = (value) => Schema.Array(value);

/**
 * @template A
 * @param {import("effect").Schema.Codec<A, unknown>} value
 * @returns {import("effect").Schema.Codec<import("effect").Option.Option<A>, unknown>}
 */
export const option = (value) => Schema.Option(value);

/**
 * @template A
 * @param {import("effect").Schema.Codec<A, unknown>} value
 * @returns {import("effect").Schema.Codec<import("effect").Option.Option<A>, unknown>}
 */
export const optionFromNullOr = (value) => Schema.OptionFromNullOr(value);

/**
 * @template A
 * @param {import("effect").Schema.Codec<A, unknown>} value
 * @returns {import("effect").Schema.Codec<A | null, unknown>}
 */
export const nullOr = (value) => Schema.NullOr(value);

/**
 * @template A
 * @param {(unit: void) => import("effect").Schema.Codec<A, unknown>} schema
 * @returns {import("effect").Schema.Codec<A, unknown>}
 */
export const suspend = (schema) => Schema.suspend(() => schema(undefined));

export const structImpl = (fields) => Schema.Struct(fields);

export const literalsImpl = (labels) => Schema.Literals(labels);

export const taggedUnionImpl = (cases) => Schema.TaggedUnion(cases);
