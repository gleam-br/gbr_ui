//// GBR: UI Site SEO — Meta tags OpenGraph e JSON-LD Schema.org seguro.

import gleam/list
import gleam/string

import lustre/attribute as attr
import lustre/element.{type Element, text}
import lustre/element/html as h

import gbr/ui/site/faq.{type FaqItem}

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
    operating_system: String,
    url: String,
    price: String,
    currency: String,
  )
}

/// Metadados institucionais para rich snippet `Organization`.
pub type OrganizationMeta {
  OrganizationMeta(
    name: String,
    url: String,
    logo_url: String,
    description: String,
    email: String,
    telephone: String,
    locality: String,
  )
}

/// Escapa caracteres especiais para embutir strings com seguranca em JSON.
pub fn escape_json(raw: String) -> String {
  raw
  |> string.replace("\\", "\\\\")
  |> string.replace("\"", "\\\"")
  |> string.replace("\r", "\\r")
  |> string.replace("\n", "\\n")
  |> string.replace("\t", "\\t")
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
  let offer_field = case string.trim(offer.price) {
    "" -> ""
    price ->
      ",\"offers\":{\"@type\":\"Offer\",\"price\":\""
      <> escape_json(price)
      <> "\",\"priceCurrency\":\""
      <> escape_json(offer.currency)
      <> "\"}"
  }
  let payload =
    "{\"@context\":\"https://schema.org\",\"@type\":\"SoftwareApplication\","
    <> "\"name\":\""
    <> escape_json(offer.name)
    <> "\",\"description\":\""
    <> escape_json(offer.description)
    <> "\",\"applicationCategory\":\""
    <> escape_json(offer.category)
    <> "\",\"operatingSystem\":\""
    <> escape_json(offer.operating_system)
    <> "\",\"url\":\""
    <> escape_json(offer.url)
    <> "\""
    <> offer_field
    <> "}"
  h.script([attr.type_("application/ld+json")], payload)
}

/// Gera `<script type="application/ld+json">` de `Organization`.
pub fn json_ld_organization(org: OrganizationMeta) -> Element(msg) {
  let phone_field = case string.trim(org.telephone) {
    "" -> ""
    tel -> ",\"telephone\":\"" <> escape_json(tel) <> "\""
  }
  let payload =
    "{\"@context\":\"https://schema.org\",\"@type\":\"Organization\","
    <> "\"name\":\""
    <> escape_json(org.name)
    <> "\",\"url\":\""
    <> escape_json(org.url)
    <> "\",\"logo\":\""
    <> escape_json(org.logo_url)
    <> "\",\"description\":\""
    <> escape_json(org.description)
    <> "\",\"email\":\""
    <> escape_json(org.email)
    <> "\""
    <> phone_field
    <> ",\"address\":{\"@type\":\"PostalAddress\",\"addressLocality\":\""
    <> escape_json(org.locality)
    <> "\"}}"
  h.script([attr.type_("application/ld+json")], payload)
}

/// Gera `<script type="application/ld+json">` de `FAQPage`.
pub fn json_ld_faq_page(items: List(FaqItem)) -> Element(msg) {
  let entries =
    items
    |> list.map(fn(item) {
      "{\"@type\":\"Question\",\"name\":\""
      <> escape_json(item.question)
      <> "\",\"acceptedAnswer\":{\"@type\":\"Answer\",\"text\":\""
      <> escape_json(item.answer)
      <> "\"}}"
    })
    |> string.join(",")
  let payload =
    "{\"@context\":\"https://schema.org\",\"@type\":\"FAQPage\","
    <> "\"mainEntity\":["
    <> entries
    <> "]}"
  h.script([attr.type_("application/ld+json")], payload)
}

/// Atalho para preview de JSON-LD em testes ou SSR.
pub fn script_text(node: Element(msg)) -> Element(msg) {
  h.div([], [node, text("")])
}
