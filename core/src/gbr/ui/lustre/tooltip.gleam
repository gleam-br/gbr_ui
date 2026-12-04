//// GBR: UI Tooltip elemento visual.

import gleam/option.{Some}

import gbr/ui/lustre
import gbr/ui/lustre/token/layout
import gbr/ui/theme

pub opaque type Model {
  Model(theme: theme.UITheme(lustre.UILustre), f: Bool)
}

pub fn new() {
  let theme =
    theme.new()
    |> theme.with_base_to_tokens(base_tokens)
    |> theme.with_layout_to_tokens(layout_tokens)

  Model(theme:, f: True)
}

pub fn with_direction(model, absolute) {
  let layout =
    absolute
    |> layout.layout_absolute
    |> Some

  Model(..model, theme: theme.with_layout(model.theme, layout))
}

pub fn view(model, a, e) {
  let Model(theme:, ..) = model

  lustre.div(theme, a, e)
}

// --- Internal ---------------------------------------------------------------

fn base_tokens() {
  [layout.absolute_token(), lustre.Class("hidden group-hover:block")]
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
