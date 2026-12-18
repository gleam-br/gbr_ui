//// GBR: UI Shell Layout — Container de tela cheia (`h-dvh`) headless.

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

pub opaque type Model {
  Model(theme: UITheme(UILustre))
}

pub fn new() -> Model {
  Model(theme: theme.new())
}

pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(theme: map(model.theme))
}

pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(theme: theme.with_recipe(model.theme, recipe))
}

pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(theme:) = model

  theme
  |> theme.prepend_base([
    lustre.Class("flex flex-col h-dvh w-full overflow-hidden"),
  ])
  |> lustre.div(attrs, children)
}
