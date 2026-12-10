//// GBR: UI Web Page.

import gleam/option.{type Option, None, Some}
import gleam/string

import justin
import lustre/attribute
import modem

import gbr/ui/web/security

///
pub type Security(security) =
  Option(security.Model(security))

///
pub opaque type Model(layout, content, security) {
  Model(url: Url, shell: layout, main: content, security: Security(security))
}

pub opaque type Url {
  Url(name: String, slug: String, segments: List(String))
}

/// Cria nova página com nome, layout shell e content main genéricos.
pub fn page(name, layout shell, content main) {
  let slug = justin.kebab_case(name)
  let url = Url(name:, slug:, segments: [])

  Model(url:, shell:, main:, security: None)
}

/// Cria nova página, somente layout útil p/ páginas `404` , `401`.
pub fn layout(name, layout) {
  page(name, layout, Nil)
}

///
pub fn with_name(model, name) {
  let slug = justin.kebab_case(name)
  Model(..model, url: Url(..model.url, name:, slug:))
}

///
pub fn with_layout(model, layout) {
  Model(..model, shell: layout)
}

///
pub fn with_content(model, content) {
  Model(..model, main: content)
}

///
pub fn with_segments(model, segments) {
  Model(..model, url: Url(..model.url, segments:))
}

/// Inclui na página a gestão dos dados de segurança.
pub fn with_security(model, security) {
  Model(..model, security: Some(security))
}

///
pub fn push(model) {
  modem.push(path(model), None, None)
}

///
pub fn path(model) -> String {
  let Model(url:, ..) = model

  url |> url_to_path
}

pub fn href(model) {
  attribute.href(path(model))
}

// --- Internal

fn url_to_path(url) {
  let Url(name:, slug:, segments:) = url

  segments |> string.join("/") <> slug
}
