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
  Content
}

pub opaque type Model {
  Model(theme: grouped.Grouped(Id, theme.UITheme(lustre.UILustre)), f: Bool)
}

pub fn new() {
  Model(theme: grouped.new(), f: True)
}

pub fn with_theme(model, map) {
  Model(..model, theme: grouped.map(model.theme, Main, map))
}

pub fn with_theme_sidebar(model, map) {
  Model(..model, theme: grouped.map(model.theme, Sidebar, map))
}

pub fn with_theme_content(model, map) {
  Model(..model, theme: grouped.map(model.theme, Content, map))
}

pub opaque type Render(msg) {
  Render(
    model: Model,
    sidebar_render: #(
      List(attribute.Attribute(msg)),
      List(element.Element(msg)),
    ),
    content_render: #(
      List(attribute.Attribute(msg)),
      List(element.Element(msg)),
    ),
  )
}

pub fn render(model) {
  Render(model:, sidebar_render: #([], []), content_render: #([], []))
}

pub fn view(render, a, e) {
  let Render(model:, sidebar_render:, content_render:) = render
  let Model(theme:, ..) = model

  let main =
    grouped.get(theme, Main)
    |> result.unwrap(theme.new())
  let sidebar =
    grouped.get(theme, Main)
    |> result.unwrap(theme.new())
  let content =
    grouped.get(theme, Main)
    |> result.unwrap(theme.new())

  let #(sidebar_attributes, sidebar_elements) = sidebar_render
  let #(content_attributes, content_elements) = content_render

  lustre.div(main, a, [
    lustre.aside(sidebar, sidebar_attributes, sidebar_elements),
    lustre.article(content, content_attributes, content_elements),
    ..e
  ])
}
