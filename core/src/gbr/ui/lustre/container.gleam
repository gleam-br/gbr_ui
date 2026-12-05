//// GBR: UI Container layout.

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

  [lustre.Class("@container")]
}
