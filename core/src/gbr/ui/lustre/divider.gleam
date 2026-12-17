//// GBR: UI Divider elemento visual.

import gbr/ui/lustre
import gbr/ui/theme

pub opaque type Model {
  Model(theme: theme.UITheme(lustre.UILustre), f: Bool)
}

pub fn new() {
  Model(theme: theme.new(), f: True)
}

/// Transforma o tema do divisor `<hr>`.
pub fn with_theme(model, map) {
  Model(..model, theme: map(model.theme))
}

pub fn view(model, a) {
  let Model(theme:, ..) = model
  lustre.hr(theme, a)
}
