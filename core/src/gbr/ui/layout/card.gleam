//// GBR: UI Layout Card — Superficie estrutural headless (Layout != Styling).

import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/lustre/token/display
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo de cartão headless (nao sobrescreve tokens do chamador).
pub opaque type Model {
  Model(padding: Option(theme.UISize), theme: UITheme(UILustre))
}

/// Cria um cartão headless limpo.
pub fn new() -> Model {
  Model(padding: None, theme: theme.new())
}

/// Define padding semantico interno opcional.
pub fn with_padding(model: Model, padding: theme.UISize) -> Model {
  Model(..model, padding: Some(padding))
}

/// Remove padding interno.
pub fn without_padding(model: Model) -> Model {
  Model(..model, padding: None)
}

/// Transforma o tema do cartão de forma composicional.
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

/// Renderiza o cartão como `<section>` preservando tokens do usuario.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(padding:, theme:) = model
  let pad_token =
    padding
    |> option.map(display.size_padding_token)
    |> option.unwrap(lustre.Empty)

  theme
  |> theme.prepend_base([
    lustre.Class("relative flex flex-col overflow-clip"),
    pad_token,
  ])
  |> lustre.section(attrs, children)
}
