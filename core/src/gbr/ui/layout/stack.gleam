//// GBR: UI Layout Stack — Composicao linear vertical ou horizontal.

import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/lustre/token/display
import gbr/ui/theme.{type Recipe, type UITheme}

/// Direcao principal do stack.
pub type Direction {
  Vertical
  Horizontal
}

/// Modelo de stack flex puro (Layout != Styling).
pub opaque type Model {
  Model(
    direction: Direction,
    gap: Option(theme.UISize),
    theme: UITheme(UILustre),
  )
}

/// Cria um stack vertical (`flex flex-col`).
pub fn vertical() -> Model {
  Model(direction: Vertical, gap: None, theme: theme.new())
}

/// Cria um stack horizontal (`flex flex-row`).
pub fn horizontal() -> Model {
  Model(direction: Horizontal, gap: None, theme: theme.new())
}

/// Define o espacamento (`gap`) semantico entre filhos.
pub fn with_gap(model: Model, gap: theme.UISize) -> Model {
  Model(..model, gap: Some(gap))
}

/// Transforma o tema do stack preservando a estrutura flex.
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

/// Renderiza o stack como `<div>` flexivel.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(direction:, gap:, theme:) = model
  let dir_token = case direction {
    Vertical -> display.flex_col_token()
    Horizontal -> display.flex_row_token()
  }
  let gap_token =
    gap
    |> option.map(display.size_gap_token)
    |> option.unwrap(lustre.Empty)

  theme
  |> theme.prepend_base([display.flex_token(), dir_token, gap_token])
  |> lustre.div(attrs, children)
}
