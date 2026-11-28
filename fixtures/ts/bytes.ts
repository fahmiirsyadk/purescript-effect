export const fromLength = (length: number): Uint8Array => new Uint8Array(length)

export const byteLength = (bytes: Uint8Array): number => bytes.byteLength

export const asView = (bytes: Uint8Array): Uint8Array => bytes
