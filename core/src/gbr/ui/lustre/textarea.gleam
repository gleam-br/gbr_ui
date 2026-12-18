//// GBR: UI Textarea elemento visual headless.

import gleam/option.{type Option, None}
import gleam/string

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

pub const default_rows = 3

pub opaque type Model {
  Model(id: String, value: Option(String), rows: Int, theme: UITheme(UILustre))
}

pub fn new(id: String) -> Model {
  Model(id:, value: None, theme: theme.new(), rows: default_rows)
}

pub fn with_value(model: Model, value: String) -> Model {
  Model(..model, value: string.to_option(value))
}

pub fn without_value(model: Model) -> Model {
  Model(..model, value: None)
}

pub fn with_rows(model: Model, rows: Int) -> Model {
  Model(..model, rows:)
}

pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.with_recipe(model.theme, recipe))
}

pub fn view(model: Model, attrs: List(Attribute(msg))) -> Element(msg) {
  let Model(theme:, id:, value:, rows:) = model
  let content = option.unwrap(value, "")
  lustre.textarea(theme, content, [
    attribute.id(id),
    attribute.rows(rows),
    ..attrs
  ])
}
