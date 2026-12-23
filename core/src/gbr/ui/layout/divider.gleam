//// GBR: UI Layout Divider — Divisor horizontal headless (`<hr>`).

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo de divisor headless.
pub opaque type Model {
  Model(theme: UITheme(UILustre))
}

/// Cria novo divisor horizontal.
pub fn new() -> Model {
  Model(theme: theme.new())
}

/// Transforma o tema do divisor.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(theme: map(model.theme))
}

/// Mescla uma receita visual ao divisor.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(theme: theme.merge_recipe(model.theme, recipe))
}

/// Renderiza o divisor como `<hr>`.
pub fn view(model: Model, attrs: List(Attribute(msg))) -> Element(msg) {
  let Model(theme:) = model
  lustre.hr(theme, attrs)
}
