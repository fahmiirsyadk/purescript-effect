import { Mount } from "@effect/ui";
import { Html } from "@effect/ui/html";

const record = (entries) => Object.fromEntries(entries.map(({ name, value }) => [name, value]));

export const element = (tag) => (h) => Reflect.get(h, tag);
export const text = (value) => value;
export const empty = null;
export const node = (builder) => builder;
export const class_ = (value) => (builder) =>
  builder instanceof Html.Element ? builder.class(value) : builder.attr("class", value);
export const attr = (name) => (value) => (builder) => builder.attr(name, value);
export const attrs = (entries) => (builder) => builder.attrs(record(entries));
export const style = (entries) => (builder) =>
  builder instanceof Html.Element ? builder.style(record(entries)) : builder;
export const children = (items) => (builder) =>
  builder instanceof Html.Element ? builder.children(...items) : builder;
export const key = (value) => (builder) => builder.key(value);
export const id = (value) => (builder) => (builder instanceof Html.Element ? builder.id(value) : builder);
export const on = (event) => (message) => (builder) => builder.on(event, message);
export const onPointerImpl = (event) => (preventDefault) => (handler) => (builder) =>
  builder.on(event, (payload) => handler(payload) ?? undefined, { preventDefault });
export const onKeyImpl = (event) => (preventDefault) => (handler) => (builder) =>
  builder.on(event, (payload) => handler(payload) ?? undefined, { preventDefault });
export const onMount = (mount) => (builder) => builder.onMount(mount);
/**
 * @param {string} name
 * @returns {<A>(attach: (element: Element) => import("effect").Stream.Stream<A>) => import("@effect/ui").Mount.Factory<{}, A, any, never>}
 */
export const mountStream = (name) => (attach) => Mount.makeStream(name, {}, (element) => attach(element));
export const issue = (factory) => factory();
export const issueSilent = (factory) => factory();
export const mapMount = (f) => (mount) => mount.pipe(Mount.map(f));
