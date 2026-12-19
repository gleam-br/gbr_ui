//// GBR: UI Data Indicator — Ponto indicador semantico (`aria-hidden`).

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo de indicador headless.
pub opaque type Model {
  Model(theme: UITheme(UILustre))
}

/// Cria novo indicador.
pub fn new() -> Model {
  Model(theme: theme.new())
}

/// Transforma o tema do indicador.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(theme: map(model.theme))
}

/// Mescla uma receita visual ao indicador.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(theme: theme.merge_recipe(model.theme, recipe))
}

/// Renderiza o indicador como `<span aria-hidden="true">`.
pub fn view(model: Model, attrs: List(Attribute(msg))) -> Element(msg) {
  let Model(theme:) = model
  lustre.span(theme, [attribute.attribute("aria-hidden", "true"), ..attrs], [])
}
