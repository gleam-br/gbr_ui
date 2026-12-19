//// GBR: UI Layout Header — Cabecalho sticky headless (`<header>`).

import gleam/option.{Some}

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/lustre/token/display
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo de cabecalho headless com wrapper interno.
pub opaque type Model {
  Model(theme: UITheme(UILustre), wrapper_theme: UITheme(UILustre))
}

/// Cria cabecalho sticky preservando mapeador de stacking.
pub fn new() -> Model {
  let header_recipe =
    theme.recipe_new()
    |> theme.recipe_with_base([lustre.Class("sticky top-0 w-full")])
    |> theme.recipe_stacking(fn(st) { [display.stacking_token(st)] })

  let header_theme =
    theme.from_recipe(header_recipe)
    |> theme.with_stacking(Some(theme.StackSticky))

  let wrapper_theme = lustre.styled("flex w-full items-center justify-between")

  Model(theme: header_theme, wrapper_theme:)
}

/// Transforma o tema do `<header>`.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

/// Mescla uma receita visual no `<header>` preservando stacking estrutural.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

/// Transforma o tema do wrapper interno.
pub fn with_wrapper_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, wrapper_theme: map(model.wrapper_theme))
}

/// Renderiza o `<header>` com wrapper interno.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(theme:, wrapper_theme:) = model
  let inner = lustre.div(wrapper_theme, [], children)
  lustre.header(theme, attrs, [inner])
}
