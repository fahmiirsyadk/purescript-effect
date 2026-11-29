import { Command, Route, Router } from "@effect/ui";

export const pathImpl = (path) => Route.make(path);

export const makeImpl = (path) => (params) => Route.make(path, { params });

export const unionImpl = (routes) => Route.union(routes);

export const routeImpl = (tag) => (routes) => (params) => routes[tag]({ params });

export const schema = (routes) => routes;

export const parse = (routes) => (url) => routes.parse(url);

export const print = (routes) => (route) => routes.print(route);

export const push = (routes) => (route) => Router.push(routes, route).pipe(Command.asNoop);

export const subscription = (routes) => (held) => (changed) =>
  Router.subscription(routes, held, (route) => changed(route));
