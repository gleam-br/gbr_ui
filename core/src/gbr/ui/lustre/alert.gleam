//// GBR: UI Alert elemento visual headless (`role="status"`).

import gleam/bool

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

pub opaque type Model {
  Model(open: Bool, theme: UITheme(UILustre))
}

pub fn new() -> Model {
  Model(open: True, theme: theme.new())
}

pub fn with_open(model: Model, open: Bool) -> Model {
  Model(..model, open:)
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

pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(open:, theme:) = model
  use <- bool.guard(!open, element.none())

  lustre.div(theme, [attribute.attribute("role", "status"), ..attrs], children)
}
