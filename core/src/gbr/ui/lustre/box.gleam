//// GBR: UI Box Layout.

import gleam/option.{type Option, None, Some}

import gbr/ui/lustre
import gbr/ui/lustre/token/layout
import gbr/ui/lustre/token/scale
import gbr/ui/theme

pub opaque type Model {
  Model(theme: theme.UITheme(lustre.UILustre), f: Bool)
}

pub fn new() {
  let theme =
    theme.new()
    |> theme.with_size_to_tokens(size_tokens)
    |> theme.with_shape_to_tokens(scale.shape_tokens)
    |> theme.with_stacking_to_tokens(stack_tokens)
    |> theme.with_elevation_to_tokens(scale.elevation_tokens)
    |> theme.with_layout_to_tokens(layout.layout_tokens)

  Model(theme:, f: True)
}

pub fn with_theme(model, base_tokens) {
  Model(..model, theme: model.theme |> theme.with_base_to_tokens(base_tokens))
}

pub fn with_theme_design(model, to_design) {
  Model(..model, theme: model.theme |> theme.with_design_to_tokens(to_design))
}

pub fn with_theme_size(model, size) {
  Model(..model, theme: model.theme |> theme.with_size(size |> Some))
}

pub fn with_theme_shape(model, shape) {
  Model(..model, theme: model.theme |> theme.with_shape(shape |> Some))
}

pub fn with_theme_stacking(model, stacking) {
  Model(..model, theme: model.theme |> theme.with_shape(stacking |> Some))
}

pub fn with_theme_elevation(model, elevation) {
  Model(..model, theme: model.theme |> theme.with_elevation(elevation |> Some))
}

pub fn with_theme_layout(model, layout) {
  Model(..model, theme: model.theme |> theme.with_layout(layout |> Some))
}

pub fn view(model, a, e) {
  let Model(theme:, ..) = model

  lustre.div(theme, a, e)
}

// --- Internal

fn size_tokens(size) {
  [layout.size_text_token(size)]
}

fn stack_tokens(stack) {
  [layout.stacking_token(stack)]
}
