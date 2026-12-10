//// GBR: UI Ratio layout.

import gbr/ui/lustre
import gbr/ui/lustre/box
import gbr/ui/lustre/token/display
import gbr/ui/theme
import gbr/ui/theme/layout

pub opaque type Model {
  Model(box: box.Model, ratio: display.Ratio)
}

pub fn new(box, ratio) {
  box |> Model(ratio:)
}

pub fn with_ratio(model, ratio) {
  Model(..model, ratio:)
}

pub fn view(model, a, e) {
  let Model(box:, ratio:) = model

  with_theme(box, ratio) |> box.view(a, e)
}

fn with_theme(box, ratio) {
  let layout = layout.flow_items(theme.Center, theme.Center)
  let box = box |> box.with_theme_layout(layout)
  let flex = display.flex_token()
  let ratio = display.ratio_token(ratio)

  use <- box.with_theme(box)

  [flex, ratio, lustre.Class("overflow-hidden")]
}
