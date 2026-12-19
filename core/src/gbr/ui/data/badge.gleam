//// GBR: UI Data Badge — Etiqueta/selo semantico headless (`<span>`).

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo de badge headless.
pub opaque type Model {
  Model(theme: UITheme(UILustre))
}

/// Cria novo badge neutro.
pub fn new() -> Model {
  Model(theme: theme.new())
}

/// Transforma o tema do badge.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(theme: map(model.theme))
}

/// Mescla uma receita visual ao badge.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(theme: theme.merge_recipe(model.theme, recipe))
}

/// Renderiza o badge como `<span>`.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(theme:) = model
  lustre.span(theme, attrs, children)
}
