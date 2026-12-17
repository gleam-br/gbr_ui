//// GBR: UI Indicator.

import gbr/ui/lustre
import gbr/ui/lustre/token/display
import gbr/ui/theme

pub opaque type Model {
  Model(theme: theme.UITheme(lustre.UILustre), f: Bool)
}

pub fn new() {
  let theme =
    theme.new()
    |> theme.with_base_to_tokens(fn() {
      [
        display.absolute_token(),
        indicator_token,
      ]
    })

  Model(theme:, f: True)
}

pub fn with_design(model, design) {
  Model(..model, theme: model.theme |> theme.with_design_to_tokens(design))
}

/// Transforma o tema do indicador.
pub fn with_theme(model, map) {
  Model(..model, theme: map(model.theme))
}

pub fn view(model) {
  let Model(theme:, ..) = model

  lustre.span(theme, [], [])
}

// --- Internal

const indicator_token =
  lustre.Class("bottom-0 right-0 " <> "h-4 max-w-4 rounded-full")
