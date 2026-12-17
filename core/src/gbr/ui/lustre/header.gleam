//// GBR: UI Header elemento visual.

import gleam/option.{Some}
import gleam/result

import lustre/attribute

import gbr/ui/lustre
import gbr/ui/lustre/token/display
import gbr/ui/theme
import gbr/ui/theme/grouped
import gbr/ui/theme/layout

type ThemeId {
  IdHeader
  IdWrapper
}

pub opaque type Model {
  Model(theme: grouped.Grouped(ThemeId, theme.UITheme(lustre.UILustre)))
}

pub opaque type Render(msg) {
  Render(model: Model, wrapper: List(attribute.Attribute(msg)))
}

pub fn new() {
  let header = #(IdHeader, theme_header())
  let wrapper = #(IdWrapper, theme_wrapper())
  let theme =
    grouped.from_list([
      header,
      wrapper,
    ])

  Model(theme:)
}

pub fn render(model) {
  Render(model:, wrapper: [])
}

pub fn render_wrapper(render, wrapper) {
  Render(..render, wrapper:)
}

/// Transforma o tema do elemento `<header>`.
pub fn with_theme(model: Model, map) -> Model {
  Model(theme: grouped.map(model.theme, IdHeader, map))
}

/// Transforma o tema do wrapper interno do cabecalho.
pub fn with_theme_wrapper(model: Model, map) -> Model {
  Model(theme: grouped.map(model.theme, IdWrapper, map))
}

pub fn view(render, inner, a, e) {
  let Render(model:, wrapper: wrapper_attributes) = render
  let Model(theme:) = model

  let header = theme |> grouped.get(IdHeader) |> result.unwrap(theme.new())
  let wrapper = theme |> grouped.get(IdWrapper) |> result.unwrap(theme.new())

  let inner_div = lustre.div(wrapper, wrapper_attributes, inner)
  lustre.header(header, a, [inner_div, ..e])
}

// --- Internal

const header_token = lustre.Class("sticky top-0 w-full")

const wrapper_token = lustre.Class("grow xl:flex-row")

fn theme_header() {
  let to_stack = fn(stack) { [display.stacking_token(stack)] }
  theme.new()
  |> theme.with_stacking(theme.StackSticky |> Some)
  |> theme.with_base_to_tokens(fn() { [header_token, display.flex_token()] })
  |> theme.with_stacking_to_tokens(to_stack)
}

fn theme_wrapper() {
  let layout = layout.flow_items(theme.Center, theme.SpaceBetween) |> Some

  theme.new()
  |> theme.with_layout(layout)
  |> theme.with_base_to_tokens(fn() {
    [display.flex_col_token(), wrapper_token]
  })
}
