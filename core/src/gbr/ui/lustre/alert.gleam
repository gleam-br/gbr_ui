//// GBR: UI Alert elemento visual.

import gleam/bool
import gleam/option.{type Option, None, Some}
import lustre/attribute

import lustre/element

import gbr/ui/lustre
import gbr/ui/lustre/button
import gbr/ui/lustre/title
import gbr/ui/theme

pub opaque type Model {
  Model(
    open: Bool,
    link: Option(button.Model),
    theme: theme.UITheme(lustre.UILustre),
  )
}

pub fn new() {
  Model(theme: theme.new(), open: False, link: None)
}

pub fn with_open(model, open) {
  Model(..model, open:)
}

pub fn with_link(model, href, alt) {
  let link = button.link(href, alt) |> Some

  Model(..model, link:)
}

pub fn without_link(model) {
  Model(..model, link: None)
}

pub fn with_theme(model, map) {
  Model(..model, theme: map(model.theme))
}

pub type Render(msg) {
  Render(
    model: Model,
    title: title.Render(msg),
    title_render: #(List(attribute.Attribute(msg)), List(element.Element(msg))),
    link_render: #(List(attribute.Attribute(msg)), List(element.Element(msg))),
  )
}

pub fn render_title(render, title, a, e) {
  Render(..render, title:, title_render: #(a, e))
}

pub fn render_link(render, a, e) {
  Render(..render, link_render: #(a, e))
}

pub fn render_link_text(render, text, a) {
  Render(..render, link_render: #(a, [lustre.text(text)]))
}

pub fn view(render, a, e) {
  let Render(model:, title:, title_render:, link_render:) = render
  let Model(open:, link:, theme:) = model

  use <- bool.guard(!open, element.none())

  let #(title_attributes, title_elements) = title_render
  let title = title.view(title, title_attributes, title_elements)
  let #(link_attributes, link_elements) = link_render
  let link =
    link
    |> option.map(button.view(_, link_attributes, link_elements))
    |> option.unwrap(element.none())

  lustre.div(theme, a, [title, link, ..e])
}
