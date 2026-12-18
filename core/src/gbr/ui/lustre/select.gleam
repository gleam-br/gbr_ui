//// GBR: UI Select

import gleam/int
import gleam/list
import gleam/option.{type Option, None}

import lustre/attribute
import lustre/element

import gbr/ui/lustre
import gbr/ui/theme
import gbr/ui/theme/grouped

pub opaque type Model {
  Model(
    id: String,
    name: Option(String),
    multiple: Bool,
    size: Option(Int),
    options: grouped.Grouped(String, Item),
    theme: theme.UITheme(lustre.UILustre),
  )
}

pub opaque type Item {
  Item(text: String, selected: Bool)
  Group(label: String, items: grouped.Grouped(String, Item))
}

pub opaque type Render(option, msg) {
  Render(model: Model, option: fn(#(String, Item)) -> element.Element(msg))
}

pub fn new(id) {
  Model(
    id:,
    theme: theme.new(),
    options: grouped.new(),
    multiple: False,
    name: None,
    size: None,
  )
}

pub fn item(value, text, selected) {
  #(value, Item(text:, selected:))
}

pub fn group(label, items) {
  Group(label:, items: grouped.from_list(items))
}

pub fn render(model, option) {
  Render(model:, option:)
}

pub fn multiple(model) {
  Model(..model, multiple: True)
}

pub fn single(model) {
  Model(..model, multiple: False)
}

pub fn with_id(model, id) {
  Model(..model, id:)
}

pub fn with_name(model, name) {
  Model(..model, name:)
}

pub fn with_size(model, size) {
  Model(..model, size:)
}

pub fn with_options(model, options) {
  Model(..model, options: grouped.from_list(options))
}

pub fn with_theme(model, map) {
  Model(..model, theme: map(model.theme))
}

pub fn view(render, a, e) {
  let Render(model:, option:) = render
  let Model(theme:, id:, name:, multiple:, size:, options:) = model
  let id = attribute.id(id)
  let multiple = attribute.multiple(multiple)
  let name =
    name |> option.map(attribute.name) |> option.unwrap(attribute.none())
  let size =
    size
    |> option.map(int.to_string)
    |> option.map(attribute.size)
    |> option.unwrap(attribute.none())
  let options = options |> grouped.to_list |> list.map(option)
  let a = [id, multiple, name, size, ..a]
  let e = options |> list.append(e)

  lustre.select(theme, a, e)
}

pub fn view_option(item, theme, a) {
  let #(value, item) = item

  case item {
    Item(text:, selected:) ->
      lustre.option(
        theme,
        [attribute.value(value), attribute.selected(selected), ..a],
        text,
      )
    Group(label:, items:) ->
      lustre.optgroup(
        theme,
        [attribute.attribute("label", label), ..a],
        items |> grouped.to_list |> list.map(view_option(_, theme, a)),
      )
  }
}
