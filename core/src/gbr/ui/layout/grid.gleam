//// GBR: UI Layout Grid — Grade CSS headless.

import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/lustre/token/display
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo de grade CSS headless.
pub opaque type Model {
  Model(gap: Option(theme.UISize), theme: UITheme(UILustre))
}

/// Cria nova grade CSS headless.
pub fn new() -> Model {
  Model(gap: None, theme: theme.new())
}

/// Define o espacamento semantico entre celulas.
pub fn with_gap(model: Model, gap: theme.UISize) -> Model {
  Model(..model, gap: Some(gap))
}

/// Transforma o tema da grade de forma composicional.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

/// Mescla uma receita reutilizavel preservando `Style` e estrutura.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

/// Renderiza a grade preservando tokens do usuario.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(gap:, theme:) = model
  let gap_token =
    gap
    |> option.map(display.size_gap_token)
    |> option.unwrap(lustre.Empty)

  theme
  |> theme.prepend_base([display.grid_token(), gap_token])
  |> lustre.div(attrs, children)
}
