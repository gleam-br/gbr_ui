//// GBR: UI Site SEO — Meta tags OpenGraph e JSON-LD SoftwareApplication.

import lustre/attribute as attr
import lustre/element.{type Element, text}
import lustre/element/html as h

/// Metadados canonicos da pagina para SEO e compartilhamento social.
pub type PageMeta {
  PageMeta(
    title: String,
    description: String,
    canonical_url: String,
    og_image: String,
  )
}

/// Metadados de oferta comercial para rich snippets `SoftwareApplication`.
pub type SoftwareOfferMeta {
  SoftwareOfferMeta(
    name: String,
    description: String,
    category: String,
    url: String,
    price_brl: String,
  )
}

/// Emite tags `<title>`, `<meta description>`, canonical e OpenGraph.
pub fn meta_tags(meta: PageMeta) -> List(Element(msg)) {
  [
    h.title([], meta.title),
    h.meta([attr.name("description"), attr.content(meta.description)]),
    h.link([attr.rel("canonical"), attr.href(meta.canonical_url)]),
    h.meta([
      attr.attribute("property", "og:title"),
      attr.content(meta.title),
    ]),
    h.meta([
      attr.attribute("property", "og:description"),
      attr.content(meta.description),
    ]),
    h.meta([
      attr.attribute("property", "og:url"),
      attr.content(meta.canonical_url),
    ]),
    h.meta([
      attr.attribute("property", "og:image"),
      attr.content(meta.og_image),
    ]),
    h.meta([attr.attribute("property", "og:type"), attr.content("website")]),
  ]
}

/// Gera `<script type="application/ld+json">` de `SoftwareApplication`.
pub fn json_ld_software_app(offer: SoftwareOfferMeta) -> Element(msg) {
  let payload =
    "{\"@context\":\"https://schema.org\",\"@type\":\"SoftwareApplication\","
    <> "\"name\":\""
    <> offer.name
    <> "\",\"description\":\""
    <> offer.description
    <> "\",\"applicationCategory\":\""
    <> offer.category
    <> "\",\"operatingSystem\":\"Web, PWA\",\"url\":\""
    <> offer.url
    <> "\",\"offers\":{\"@type\":\"Offer\",\"price\":\""
    <> offer.price_brl
    <> "\",\"priceCurrency\":\"BRL\"}}"

  h.script([attr.type_("application/ld+json")], payload)
}

/// Atalho para texto de preview de JSON-LD em testes ou SSR.
pub fn script_text(node: Element(msg)) -> Element(msg) {
  ui_wrap(node)
}

fn ui_wrap(node: Element(msg)) -> Element(msg) {
  h.div([], [node, text("")])
}
