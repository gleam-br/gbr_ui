//// GBR: UI Header elemento visual headless (`<header>`).

import gleam/option.{Some}

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/lustre/token/display
import gbr/ui/theme.{type Recipe, type UITheme}

pub opaque type Model {
  Model(theme: UITheme(UILustre), wrapper_theme: UITheme(UILustre))
}

pub fn new() -> Model {
  let header_theme =
    theme.new()
    |> theme.with_stacking(Some(theme.StackSticky))
    |> theme.with_stacking_to_tokens(fn(st) { [display.stacking_token(st)] })
    |> theme.with_base_to_tokens(fn() { [lustre.Class("sticky top-0 w-full")] })

  let wrapper_theme =
    theme.new()
    |> theme.with_base_to_tokens(fn() {
      [lustre.Class("flex w-full items-center justify-between")]
    })

  Model(theme: header_theme, wrapper_theme:)
}

pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.with_recipe(model.theme, recipe))
}

pub fn with_wrapper_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, wrapper_theme: map(model.wrapper_theme))
}

pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(theme:, wrapper_theme:) = model
  let inner = lustre.div(wrapper_theme, [], children)
  lustre.header(theme, attrs, [inner])
}
