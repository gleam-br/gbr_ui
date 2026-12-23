//// GBR: UI Headless Tooltip — Posicionamento ortogonal em 8 pontos + A11y.

import gleam/option.{Some}

import lustre/attribute.{type Attribute} as a
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/lustre/token/display
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo do tooltip headless.
pub opaque type Model {
  Model(theme: UITheme(UILustre))
}

/// Cria tooltip preservando `absolute`, `group-hover:block` e posicionamento.
pub fn new() -> Model {
  let structural =
    theme.recipe_new()
    |> theme.recipe_with_base([
      display.absolute_token(),
      lustre.Class("hidden group-hover:block"),
    ])
    |> theme.recipe_stacking(fn(st) { [display.stacking_token(st)] })
    |> theme.recipe_layout(layout_tokens)

  let base_theme =
    theme.from_recipe(structural)
    |> theme.with_stacking(Some(theme.StackTooltip))

  Model(theme: base_theme)
}

pub fn left(model: Model) -> Model {
  display.layout_absolute_x_start() |> with_layout(model, _)
}

pub fn right(model: Model) -> Model {
  display.layout_absolute_x_end() |> with_layout(model, _)
}

pub fn top(model: Model) -> Model {
  display.layout_absolute_y_start() |> with_layout(model, _)
}

pub fn bottom(model: Model) -> Model {
  display.layout_absolute_y_end() |> with_layout(model, _)
}

pub fn left_top(model: Model) -> Model {
  display.layout_absolute_start_start() |> with_layout(model, _)
}

pub fn left_bottom(model: Model) -> Model {
  display.layout_absolute_start_end() |> with_layout(model, _)
}

pub fn right_top(model: Model) -> Model {
  display.layout_absolute_end_start() |> with_layout(model, _)
}

pub fn right_bottom(model: Model) -> Model {
  display.layout_absolute_end_end() |> with_layout(model, _)
}

pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(theme: map(model.theme))
}

/// Mescla uma receita visual preservando posicionamento ortogonal e stacking.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(theme: theme.merge_recipe(model.theme, recipe))
}

/// Renderiza o tooltip com `role="tooltip"`.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(theme:) = model
  lustre.div(theme, [a.attribute("role", "tooltip"), ..attrs], children)
}

fn with_layout(model: Model, layout: theme.UILayout) -> Model {
  Model(theme: theme.with_layout(model.theme, Some(layout)))
}

fn layout_tokens(layout: theme.UILayout) -> List(UILustre) {
  case layout {
    theme.LayoutAbsolute(position) -> position_to_classes(position)
    _ -> []
  }
}

fn position_to_classes(position: theme.UIAbsolute) -> List(UILustre) {
  case position {
    theme.AxisX(theme.Start) -> [
      lustre.Class("right-full top-1/2 -translate-y-1/2"),
    ]
    theme.AxisX(_) -> [lustre.Class("left-full top-1/2 -translate-y-1/2")]
    theme.AxisY(theme.Start) -> [
      lustre.Class("bottom-full left-1/2 -translate-x-1/2"),
    ]
    theme.AxisY(_) -> [lustre.Class("top-full left-1/2 -translate-x-1/2")]
    theme.Axis(theme.Start, theme.Start) -> [
      lustre.Class("right-full bottom-full"),
    ]
    theme.Axis(theme.Start, _) -> [lustre.Class("right-full top-full")]
    theme.Axis(_, theme.Start) -> [lustre.Class("left-full bottom-full")]
    theme.Axis(_, _) -> [lustre.Class("left-full top-full")]
  }
}
