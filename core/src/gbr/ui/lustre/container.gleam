//// GBR: UI Container Layout — Limitador centralizado de largura.

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo de container responsivo headless.
pub opaque type Model {
  Model(theme: UITheme(UILustre))
}

/// Cria novo container headless.
pub fn new() -> Model {
  Model(theme: theme.new())
}

/// Transforma o tema do container de forma composicional.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(theme: map(model.theme))
}

/// Aplica uma receita reutilizavel preservando o `Style`.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(theme: theme.with_recipe(model.theme, recipe))
}

/// Renderiza o container centralizado preservando tokens do usuario.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(theme:) = model

  theme
  |> theme.prepend_base([lustre.Class("mx-auto w-full")])
  |> lustre.div(attrs, children)
}
