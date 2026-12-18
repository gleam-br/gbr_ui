//// GBR: UI Tooltip elemento visual.
//// ```gleam
//// import lustre/element/html
//// import lustre/attribute
////
//// fn testing() {
////   html.div([attribute.class("group")],[
////     new()
////     |> right_top()
////     |> view([], [html.text("Tooltip here...")])
////   ])
//// }
//// ```

import gleam/option.{Some}

import gbr/ui/lustre
import gbr/ui/lustre/token/display
import gbr/ui/theme

pub opaque type Model {
  Model(theme: theme.UITheme(lustre.UILustre))
}

pub fn new() {
  let theme =
    theme.new()
    |> theme.with_base_to_tokens(base_tokens)
    |> theme.with_layout_to_tokens(layout_tokens)

  Model(theme:)
}

pub fn left(model) {
  display.layout_absolute_x_start() |> with_layout(model, _)
}

pub fn right(model) {
  display.layout_absolute_x_end() |> with_layout(model, _)
}

pub fn top(model) {
  display.layout_absolute_y_start() |> with_layout(model, _)
}

pub fn bottom(model) {
  display.layout_absolute_y_end() |> with_layout(model, _)
}

pub fn left_top(model) {
  display.layout_absolute_start_start() |> with_layout(model, _)
}

pub fn left_bottom(model) {
  display.layout_absolute_start_end() |> with_layout(model, _)
}

pub fn right_top(model) {
  display.layout_absolute_end_start() |> with_layout(model, _)
}

pub fn right_bottom(model) {
  display.layout_absolute_end_end() |> with_layout(model, _)
}

pub fn with_theme(
  model: Model,
  map: fn(theme.UITheme(lustre.UILustre)) -> theme.UITheme(lustre.UILustre),
) -> Model {
  Model(theme: map(model.theme))
}

pub fn with_recipe(
  model: Model,
  recipe: theme.Recipe(lustre.UILustre),
) -> Model {
  Model(theme: theme.with_recipe(model.theme, recipe))
}

pub fn view(model: Model, a, e) {
  let Model(theme:) = model

  lustre.div(theme, a, e)
}

// --- Internal ---------------------------------------------------------------

fn with_layout(model: Model, layout) {
  Model(theme: theme.with_layout(model.theme, Some(layout)))
}

fn base_tokens() {
  [display.absolute_token(), lustre.Class("hidden group-hover:block")]
}

fn layout_tokens(layout) {
  case layout {
    theme.LayoutAbsolute(position) -> position_to_tooltip_class(position)
    _ -> []
  }
}

fn position_to_tooltip_class(position) {
  case position {
    theme.Axis(x, y) -> [horizontal(x), vertical(y)]
    theme.AxisX(align) -> [horizontal(align)]
    theme.AxisY(align) -> [vertical(align)]
  }
}

fn horizontal(x) {
  lustre.Classes([
    #("-translate-y-1/2 top-1/2", True),
    #("right-full", x == theme.Start),
    #("left-full", x != theme.Start),
  ])
}

fn vertical(y) {
  lustre.Classes([
    #("-translate-x-1/2 left-1/2", True),
    #("bottom-full", y == theme.Start),
    #("top-full", y != theme.Start),
  ])
}
