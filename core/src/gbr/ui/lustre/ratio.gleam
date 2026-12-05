//// GBR: UI Ratio layout.

import gbr/ui/lustre
import gbr/ui/lustre/box
import gbr/ui/lustre/token/layout
import gbr/ui/theme
import gbr/ui/theme/layout as theme_layout

pub opaque type Model {
  Model(box: box.Model, ratio: layout.Ratio)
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
  let layout = theme_layout.flow_items(theme.Center, theme.Center)
  let ratio = layout.ratio_token(ratio)
  let box = box |> box.with_theme_layout(layout)

  use <- box.with_theme(box)

  [lustre.Class("flex overflow-hidden"), ratio]
}
