//// GBR: UI Title elemento visual.

import gleam/option.{type Option, None, Some}
import gleam/result

import lustre/attribute
import lustre/element

import gbr/ui/lustre
import gbr/ui/lustre/typo
import gbr/ui/theme
import gbr/ui/theme/grouped

pub opaque type Model {
  Model(
    title: typo.Model,
    subtitle: Option(typo.Model),
    theme: theme.UITheme(lustre.UILustre),
  )
}

pub opaque type Render(msg) {
  Render(
    model: Model,
    title_render: #(List(attribute.Attribute(msg)), List(element.Element(msg))),
    subtitle_render: #(
      List(attribute.Attribute(msg)),
      List(element.Element(msg)),
    ),
  )
}

pub fn new(title) {
  Model(title:, theme: theme.new(), subtitle: None)
}

pub fn with_title(model, title) {
  Model(..model, title:)
}

pub fn with_subtitle(model, subtitle) {
  Model(..model, subtitle: Some(subtitle))
}

pub fn without_subtitle(model) {
  Model(..model, subtitle: None)
}

pub fn with_theme(model, map) {
  Model(..model, theme: map(model.theme))
}

pub fn render(model) {
  Render(model:, title_render: #([], []), subtitle_render: #([], []))
}

pub fn render_title(render, a, e) {
  Render(..render, title_render: #(a, e))
}

pub fn render_subtitle(render, a, e) {
  Render(..render, subtitle_render: #(a, e))
}

pub fn render_title_text(render, text, a) {
  render_title(render, a, [lustre.text(text)])
}

pub fn render_subtitle_text(render, text, a) {
  render_subtitle(render, a, [lustre.text(text)])
}

pub fn view(render, a, e) {
  let Render(model:, title_render:, subtitle_render:) = render
  let Model(title:, subtitle:, theme:) = model

  let #(title_attributes, title_elements) = title_render
  let #(subtitle_attributes, subtitle_elements) = subtitle_render
  let title = typo.view(title, title_attributes, title_elements)
  let subtitle =
    subtitle
    |> option.map(typo.view(_, subtitle_attributes, subtitle_elements))
    |> option.unwrap(element.none())

  lustre.div(theme, a, [title, subtitle, ..e])
}
