//// GBR: UI Sidebar elemento visual.

import gleam/result

import lustre/attribute
import lustre/element

import gbr/ui/lustre
import gbr/ui/theme
import gbr/ui/theme/grouped

type Id {
  Main
  Sidebar
  Article
}

pub opaque type Model {
  Model(theme: grouped.Grouped(Id, theme.UITheme(lustre.UILustre)), open: Bool)
}

pub opaque type Render(msg) {
  Render(
    model: Model,
    sidebar: #(List(attribute.Attribute(msg)), List(element.Element(msg))),
    article: #(List(attribute.Attribute(msg)), List(element.Element(msg))),
  )
}

pub fn render(model) {
  Render(model:, sidebar: #([], []), article: #([], []))
}

pub fn new() {
  Model(theme: grouped.new(), open: True)
}

pub fn with_open(model, open) {
  Model(..model, open:)
}

pub fn with_theme(model, map) {
  Model(..model, theme: grouped.map(model.theme, Main, map))
}

pub fn with_theme_sidebar(model, map) {
  Model(..model, theme: grouped.map(model.theme, Sidebar, map))
}

pub fn with_theme_article(model, map) {
  Model(..model, theme: grouped.map(model.theme, Article, map))
}

pub fn view(render, a, e) {
  let Render(model:, sidebar:, article:) = render
  let Model(theme:, ..) = model

  let #(sidebar_attributes, sidebar_elements) = sidebar
  let #(content_attributes, content_elements) = article

  let main =
    grouped.get(theme, Main)
    |> result.unwrap(theme.new())
  let sidebar =
    grouped.get(theme, Sidebar)
    |> result.unwrap(theme.new())
  let content =
    grouped.get(theme, Article)
    |> result.unwrap(theme.new())

  lustre.div(main, a, [
    lustre.aside(sidebar, sidebar_attributes, sidebar_elements),
    lustre.article(content, content_attributes, content_elements),
    ..e
  ])
}
