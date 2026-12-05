//// GBR: UI Mansory layout.

import gbr/ui/lustre
import gbr/ui/lustre/box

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

  [lustre.Class("columns-2 md:columns-4 gap-4 space-y-4")]
}
