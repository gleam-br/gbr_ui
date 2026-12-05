//// GBR: UI Hero layout.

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

pub fn view(model, a, start, end) {
  let Model(box:) = model

  box |> with_theme |> box.view(a, [start, end])
}

// --- Internal

fn with_theme(box) {
  let layout = layout.flow_items(theme.Center, theme.Center)
  let box = box |> box.with_theme_layout(layout)

  use <- box.with_theme(box)

  [lustre.Class("flex flex-wrap flex-col max-w-xs")]
}
