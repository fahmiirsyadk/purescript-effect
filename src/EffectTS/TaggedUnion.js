export const taggedImpl = (tag) => (fields) => ({ _tag: tag, ...fields });

export const onImpl = (tag) => (handler) => (rest) => (value) =>
  value._tag === tag ? handler(value) : rest(value);

export const caseImpl = (value) => {
  throw new Error("TaggedUnion.case_: unknown _tag: " + String(value._tag));
};

export const expandImpl = (value) => value;
