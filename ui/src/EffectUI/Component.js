import { Command, Subscription } from "@effect/ui";
import { Html } from "@effect/ui/html";

/** @typedef {import("@effect/ui/html").Html.Elements} Elements */

/**
 * @template A
 * @typedef {import("effect").Schema.Codec<A, unknown>} Codec
 */

/**
 * @template Mo, Msg, E
 * @typedef {{
 *   readonly model: Mo,
 *   readonly commands: ReadonlyArray<import("@effect/ui").Command.Command<Msg | import("@effect/ui").Component.Noop, any>>,
 *   readonly events: ReadonlyArray<E>
 * }} Next
 */

/**
 * @template P, Mo
 * @typedef {{ readonly model: Mo, readonly props: P }} Current
 */

/**
 * @template P, Mo, Msg, E
 * @typedef {{
 *   readonly name: string,
 *   readonly props: Codec<P> | null,
 *   readonly model: Codec<Mo>,
 *   readonly message: Codec<Msg>,
 *   readonly events: Codec<E> | null,
 *   readonly restore: ((model: Mo) => Mo) | null,
 *   readonly init: (props: P) => Next<Mo, Msg, E>,
 *   readonly update: (current: Current<P, Mo>) => (message: Msg) => Next<Mo, Msg, E>,
 *   readonly subscriptions: ((current: Current<P, Mo>) => ReadonlyArray<import("@effect/ui").Subscription.Subscription<Msg, any>>) | null,
 *   readonly head: ((current: Current<P, Mo>) => ReadonlyArray<import("@effect/ui").View.HeadEntry<Elements>>) | null,
 *   readonly view: (h: import("@effect/ui/html").Html.H<Msg>) => (current: Current<P, Mo>) => import("@effect/ui").View.Content<Msg, never> | string | null
 * }} Spec
 */

const settle = ($, next) => {
  if (next.commands.length === 0 && next.events.length === 0) {
    return next.model;
  }
  const ran = next.commands.reduce((step, command) => step.run(command), $.set(next.model));
  return next.events.reduce((step, event) => step.emit(event), ran);
};

/**
 * @template P, Mo, Msg, E
 * @param {Spec<P, Mo, Msg, E>} spec
 * @returns {import("@effect/ui").Component.Component<string, P, Mo, Msg, E, any, Elements>}
 */
export const component = (spec) => {
  const { subscriptions, head, restore } = spec;
  return Html.component({
    name: spec.name,
    props: spec.props ?? undefined,
    model: spec.model,
    message: spec.message,
    events: spec.events ?? undefined,
    restore: restore === null ? undefined : (model) => restore(model),
  }).make({
    init: ($) => settle($, spec.init($.props)),
    update: ($, message) => settle($, spec.update({ model: $.model, props: $.props })(message)),
    subscriptions: subscriptions === null ? undefined : ({ model, props }) => subscriptions({ model, props }),
    head: head === null ? undefined : ({ model, props }) => head({ model, props }),
    view: (h, model) => spec.view(h)({ model, props: h.props }),
  });
};

const handlersFor = (events, onEmit) => {
  const cases = Reflect.get(events, "cases") ?? {};
  return Object.fromEntries(Object.keys(cases).map((tag) => [tag, onEmit]));
};

export const child = (component) => (h) => (onEmit) =>
  component(h, { onEmit: handlersFor(component.events, onEmit) });
export const keyedChild = (component) => (h) => (key) => (props) => (onEmit) =>
  component(h, { key, props, onEmit: handlersFor(component.events, onEmit) });
/**
 * @param {string} name
 * @returns {<A>(args: Codec<A>) => <M>(run: (args: A) => import("effect").Effect.Effect<M>) => import("@effect/ui").Command.Factory<A, M>}
 */
export const command = (name) => (args) => (run) => Command.make(name, { args }, run);
/**
 * @param {string} name
 * @returns {<M>(run: import("effect").Effect.Effect<M>) => import("@effect/ui").Command.Factory<{}, M>}
 */
export const plainCommand = (name) => (run) => Command.make(name, {}, () => run);
export const issue = (definition) => (args) => definition.make(args);
export const issuePlain = (definition) => definition.make();
/**
 * @template A, M, R
 * @param {import("@effect/ui").Command.Command<A | import("@effect/ui").Component.Noop, R>} command
 * @returns {import("@effect/ui").Command.Command<M | import("@effect/ui").Component.Noop, R>}
 */
export const silent = (command) => Command.asNoop(command);
export const subscription = (name) => (stream) => Subscription.make(name, true, () => stream);
