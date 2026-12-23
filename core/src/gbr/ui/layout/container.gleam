//// GBR: UI Layout Container — Limitador centralizado de largura.

import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/lustre/token/display
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo de container responsivo headless.
pub opaque type Model {
  Model(max_width: Option(theme.UISize), theme: UITheme(UILustre))
}

/// Cria novo container headless.
pub fn new() -> Model {
  Model(max_width: None, theme: theme.new())
}

/// Define largura maxima semantica (`max-w-xs`..`max-w-7xl`).
pub fn with_max_width(model: Model, max_width: theme.UISize) -> Model {
  Model(..model, max_width: Some(max_width))
}

/// Transforma o tema do container de forma composicional.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(model.max_width, theme: map(model.theme))
}

/// Mescla uma receita reutilizavel preservando `Style` e estrutura.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

/// Renderiza o container centralizado preservando tokens do usuario.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(max_width:, theme:) = model
  let width_token =
    max_width
    |> option.map(display.size_max_width_token)
    |> option.unwrap(lustre.Empty)

  theme
  |> theme.prepend_base([lustre.Class("mx-auto w-full"), width_token])
  |> lustre.div(attrs, children)
}
