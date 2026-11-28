import { Effect, Queue, Stream } from "effect";

export const callback = (register) =>
  Stream.callback((queue) =>
    register((a) => () => {
      Queue.offerUnsafe(queue, a);
    }),
  );
export const runCollect = (stream) => Effect.map(Stream.runCollect(stream), (xs) => Array.from(xs));
export const take = (n) => (stream) => Stream.take(stream, n);
export const drop = (n) => (stream) => Stream.drop(stream, n);
export const tick = (milliseconds) => Stream.tick(milliseconds);
export const mapImpl = (f) => (stream) => Stream.map(stream, f);
