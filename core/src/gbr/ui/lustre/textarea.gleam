//// GBR: UI Textarea elemento visual.

import gleam/option.{type Option, None}
import gleam/string

import lustre/attribute

import gbr/ui/lustre
import gbr/ui/theme

pub const default_rows = 3

pub opaque type Model {
  Model(
    id: String,
    value: Option(String),
    rows: Int,
    theme: theme.UITheme(lustre.UILustre),
  )
}

pub fn new(id) {
  let theme = theme.new()

  Model(id:, value: None, theme:, rows: default_rows)
}

pub fn with_value(model, value) {
  Model(..model, value: string.to_option(value))
}

pub fn without_value(model) {
  Model(..model, value: None)
}

pub fn with_rows(model, rows) {
  Model(..model, rows:)
}

pub fn view(model, a) {
  let Model(theme:, id:, value:, rows:) = model

  let id = id |> attribute.id
  let value = value |> option.unwrap("")
  let rows = attribute.rows(rows)

  lustre.textarea(theme, value, [id, rows, ..a])
}
