//// GBR: UI Grid layout.

import gbr/ui/lustre
import gbr/ui/lustre/box
import gbr/ui/theme
import gbr/ui/theme/layout

pub opaque type Model {
  Model(box: box.Model)
}

pub fn new(box) {
  Model(box:)
}

pub fn view(model, a, e) {
  let Model(box:) = model

  box |> with_theme |> box.view(a, e)
}

fn with_theme(box) {
  let layout = layout.flow_cross_items(theme.Center)
  let box = box |> box.with_theme_layout(layout)

  use <- box.with_theme(box)

  [lustre.Class("grid min-w-xs")]
}
