//// GBR: UI Overlay layout.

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
  use <- box.with_theme(box)

  [display.absolute_token(), lustre.Class("inset-0")]
}
