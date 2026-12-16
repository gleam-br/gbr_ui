//// GBR: UI App Router.

import gleam/list
import gleam/string

import justin
import lustre/attribute

/// Modelo de dados de uma rota da app.
/// - url: Endereço e/ou caminho url p/ a rota.
/// - shell: Dado genérico do layout principal da rota.
/// - content: Dado genérico do conteúdo principal da rota (dentro do layout).
pub opaque type Model(layout, content) {
  Model(url: Url, shell: layout, main: content)
}

/// Modelo de dados de um endereço de rota, url.
/// - name: Nome canônico da rota.
/// - slug: Nome `slugado` da rota.
/// - segments: Lista de segmentos da rota, e.g. `["menu1", "menu2"]`.
pub opaque type Url {
  Url(name: String, slug: String, segments: List(String))
}

/// Cria nova página com nome, layout shell e content main genéricos.
pub fn new(name, layout shell, content main) {
  let slug = justin.kebab_case(name)
  let url = Url(name:, slug:, segments: [])

  Model(url:, shell:, main:)
}

/// Cria nova página, somente layout útil p/ páginas `404` , `401`.
pub fn layout(name, layout) {
  new(name, layout, Nil)
}

/// Altera o nome da rota, e consequentemente o seu `slug` formatado em `kebab_case`.
pub fn with_name(model, name) {
  let slug = justin.kebab_case(name)
  Model(..model, url: Url(..model.url, name:, slug:))
}

/// Altera o dado do layout principal da rota.
pub fn with_layout(model, layout) {
  Model(..model, shell: layout)
}

/// Altera o dado do conteúdo principal (dentro do layout) da rota.
pub fn with_content(model, content) {
  Model(..model, main: content)
}

/// Altera os segmentos (paths) até a rota.
pub fn with_segments(model, segments) {
  Model(..model, url: Url(..model.url, segments:))
}

/// Converte uma rota para um caminho (path).
pub fn path(model) -> String {
  let Model(url:, ..) = model

  url |> url_to_path
}

/// Converte uma rota para um atributo lustre.
pub fn href(model) {
  attribute.href(path(model))
}

// --- Internal

fn url_to_path(url) {
  let Url(slug:, segments:, ..) = url

  segments
  |> list.map(justin.kebab_case)
  |> string.join("/")
  <> slug
}
