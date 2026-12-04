//// GBR: UI Textarea elemento visual.

import gleam/option

import lustre/attribute

import gbr/ui/lustre
import gbr/ui/lustre/input
import gbr/ui/theme

pub const default_rows = 3

pub opaque type Model {
  Model(input: input.Model, rows: Int, theme: theme.UITheme(lustre.UILustre))
}

pub fn new(id) {
  let input =
    input.new(id)
    |> input.with_type(input.Hidden)
  let theme = theme.new()

  Model(input:, theme:, rows: default_rows)
}

pub fn with_value(model, value) {
  Model(..model, input: input.with_value(model.input, value))
}

pub fn without_value(model) {
  Model(..model, input: input.without_value(model.input))
}

pub fn with_rows(model, rows) {
  Model(..model, rows:)
}

pub fn view(model, a) {
  let Model(theme:, input:, rows:) = model

  let id =
    input.id(input)
    |> attribute.id
  let type_ = attribute.type_("text")
  let rows = attribute.rows(rows)
  let value =
    input.value(input)
    |> option.unwrap("")

  lustre.textarea(theme, value, [id, type_, rows, ..a])
}
