export const literalImpl = (label) => label;

export const onLiteralImpl = (label) => (handler) => (rest) => (value) =>
  value === label ? handler(undefined) : rest(value);

export const caseLiteralImpl = (value) => {
  throw new Error("Literal.caseLiteral: nilai tidak dikenal: " + String(value));
};

export const literalLabel = (value) => value;

export const eqLiteralImpl = (left) => (right) => left === right;
