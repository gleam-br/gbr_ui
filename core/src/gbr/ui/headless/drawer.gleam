//// GBR: UI Headless Drawer — Painel deslizante lateral ou inferior.

import gleam/bool
import gleam/option.{Some}

import lustre/attribute.{type Attribute} as a
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/lustre/token/display
import gbr/ui/theme.{type Recipe, type UITheme}

/// Lado de ancoragem do drawer.
pub type Side {
  Left
  Right
  Bottom
}

/// Modelo do drawer headless (`role="dialog"` + `aria-modal="true"`).
pub opaque type Model {
  Model(
    side: Side,
    open: Bool,
    backdrop_theme: UITheme(UILustre),
    panel_theme: UITheme(UILustre),
  )
}

/// Cria novo drawer fechado ancorado em `side`.
pub fn new(side: Side) -> Model {
  let structural =
    theme.recipe_new()
    |> theme.recipe_with_base([lustre.Class(backdrop_base_class(side))])
    |> theme.recipe_stacking(fn(st) { [display.stacking_token(st)] })

  let backdrop =
    theme.from_recipe(structural)
    |> theme.with_stacking(Some(theme.StackModal))

  Model(
    side:,
    open: False,
    backdrop_theme: backdrop,
    panel_theme: lustre.styled(panel_base_class(side)),
  )
}

pub fn with_open(model: Model, open: Bool) -> Model {
  Model(..model, open:)
}

pub fn with_backdrop_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, backdrop_theme: map(model.backdrop_theme))
}

pub fn with_panel_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, panel_theme: map(model.panel_theme))
}

pub fn with_panel_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, panel_theme: theme.merge_recipe(model.panel_theme, recipe))
}

/// Renderiza o drawer com backdrop quando `open` for `True`.
pub fn view(
  model: Model,
  panel_attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(open:, backdrop_theme:, panel_theme:, ..) = model
  use <- bool.guard(!open, element.none())

  let panel =
    lustre.div(
      panel_theme,
      [
        a.attribute("role", "dialog"),
        a.attribute("aria-modal", "true"),
        ..panel_attrs
      ],
      children,
    )
  lustre.div(backdrop_theme, [], [panel])
}

fn backdrop_base_class(side: Side) -> String {
  case side {
    Left -> "fixed inset-0 flex justify-start"
    Right -> "fixed inset-0 flex justify-end"
    Bottom -> "fixed inset-0 flex items-end justify-center"
  }
}

fn panel_base_class(side: Side) -> String {
  case side {
    Left | Right -> "h-dvh w-full overflow-y-auto flex flex-col"
    Bottom -> "w-full max-h-[90dvh] overflow-y-auto flex flex-col"
  }
}
