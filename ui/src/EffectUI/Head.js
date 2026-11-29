import { Head } from "@effect/ui";
import { HtmlHead } from "@effect/ui/html";

export const title = (text) => Head.title(text);
export const lang = (code) => HtmlHead.lang(code);
export const canonicalLink = (href) => HtmlHead.link({ rel: "canonical", href });
export const namedMeta = (name) => (content) => HtmlHead.meta({ name, content });
export const propertyMeta = (property) => (content) => HtmlHead.meta({ property, content });
export const toJsonLd = (value) => value;
export const jsonLd = (value) => HtmlHead.jsonLd(value);
