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

pub fn view(render, inner, a, e) {
  let Render(model:, wrapper: wrapper_attributes) = render
  let Model(theme:) = model

  let header = theme |> grouped.get(IdHeader) |> result.unwrap(theme.new())
  let wrapper = theme |> grouped.get(IdWrapper) |> result.unwrap(theme.new())

  lustre.header(header, a, [lustre.div(wrapper, wrapper_attributes, inner), ..e])
}

// --- Internal

const header_token = lustre.Class("sticky top-0 w-full")

const wrapper_token = lustre.Class("grow xl:flex-row")

fn theme_header() {
  theme.new()
  |> theme.with_stacking(theme.StackSticky |> Some)
  |> theme.with_base_to_tokens(fn() { [header_token, display.flex_token()] })
  |> theme.with_stacking_to_tokens(fn(stack) { [display.stacking_token(stack)] })
}

fn theme_wrapper() {
  let layout = layout.flow_items(theme.Center, theme.SpaceBetween) |> Some

  theme.new()
  |> theme.with_layout(layout)
  |> theme.with_base_to_tokens(fn() {
    [display.flex_col_token(), wrapper_token]
  })
}
