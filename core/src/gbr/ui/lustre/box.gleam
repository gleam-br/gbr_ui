//// GBR: UI Box Layout — Primitiva estrutural headless.

import gleam/option.{Some}

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/lustre/token/display
import gbr/ui/lustre/token/scale
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo de caixa estrutural headless.
pub opaque type Model {
  Model(theme: UITheme(UILustre))
}

/// Cria uma caixa com mapeadores estruturais padrao (tamanho, forma, Z,
/// elevacao, layout).
pub fn new() -> Model {
  let base_theme =
    theme.new()
    |> theme.with_size_to_tokens(size_tokens)
    |> theme.with_shape_to_tokens(scale.shape_tokens)
    |> theme.with_stacking_to_tokens(stack_tokens)
    |> theme.with_elevation_to_tokens(scale.elevation_tokens)
    |> theme.with_layout_to_tokens(display.layout_tokens)

  Model(theme: base_theme)
}

/// Transforma o tema da caixa de forma composicional.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(theme: map(model.theme))
}

/// Aplica uma receita reutilizavel a caixa preservando seu `Style`.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(theme: theme.with_recipe(model.theme, recipe))
}

/// Define o tamanho semantico da caixa.
pub fn with_size(model: Model, size: theme.UISize) -> Model {
  Model(theme: theme.with_size(model.theme, Some(size)))
}

/// Define o formato semantico da caixa.
pub fn with_shape(model: Model, shape: theme.UIShape) -> Model {
  Model(theme: theme.with_shape(model.theme, Some(shape)))
}

/// Define o empilhamento Z semantico da caixa.
pub fn with_stacking(model: Model, stacking: theme.UIStacking) -> Model {
  Model(theme: theme.with_stacking(model.theme, Some(stacking)))
}

/// Define a elevacao semantica da caixa.
pub fn with_elevation(model: Model, elevation: theme.UIElevation) -> Model {
  Model(theme: theme.with_elevation(model.theme, Some(elevation)))
}

/// Define o posicionamento semantico da caixa.
pub fn with_layout(model: Model, layout: theme.UILayout) -> Model {
  Model(theme: theme.with_layout(model.theme, Some(layout)))
}

/// Renderiza a caixa como `<div>` tematico.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(theme:) = model
  lustre.div(theme, attrs, children)
}

// --- Internal ---------------------------------------------------------------

fn size_tokens(size: theme.UISize) -> List(UILustre) {
  [display.size_text_token(size)]
}

fn stack_tokens(stack: theme.UIStacking) -> List(UILustre) {
  [display.stacking_token(stack)]
}
