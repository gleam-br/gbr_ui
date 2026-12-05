//// GBR: UI Cover layout.

import gbr/ui/lustre
import gbr/ui/lustre/box
import gbr/ui/lustre/token/display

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
  let flex = display.flex_col_token()
  use <- box.with_theme(box)

  [flex, lustre.Class("min-h-screen m-auto")]
}
