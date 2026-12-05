//// GBR: UI Stepper

import gleam/option.{type Option}

import gbr/ui/lustre
import gbr/ui/theme
import gbr/ui/theme/grouped

pub opaque type Model(identifier, model) {
  Model(
    active: Option(identifier),
    steps: grouped.Grouped(identifier, model),
    theme: theme.UITheme(lustre.UILustre),
  )
}

pub fn view(model, steps_render, a, e) {
  let Model(active:, steps:, theme:) = model

  let step = steps_render(steps, active)

  lustre.nav(theme, a, [step, ..e])
}
