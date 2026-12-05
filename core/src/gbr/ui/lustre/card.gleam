//// GBR: UI Card layout.

import gleam/option.{type Option, None, Some}

import gbr/ui/lustre
import gbr/ui/lustre/box
import gbr/ui/lustre/token/display
import gbr/ui/theme

pub opaque type Model {
  Model(box: box.Model, padding: Option(theme.UISize))
}

pub fn new(box) {
  Model(box:, padding: None)
}

pub fn with_padding(model, padding) {
  Model(..model, padding: padding |> Some)
}

pub fn without_padding(model) {
  Model(..model, padding: None)
}

pub fn view(model, a, e) {
  let Model(box:, padding:) = model

  with_theme(box, padding) |> box.view(a, e)
}

// --- Internal

fn with_theme(box, padding) {
  let padding =
    padding
    |> option.map(display.size_padding_token)
    |> option.unwrap(lustre.Empty)

  use <- box.with_theme(box)

  [lustre.Class("relative flex flex-col overflow-clip"), padding]
}
