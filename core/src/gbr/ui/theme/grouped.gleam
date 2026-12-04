//// GBR: UI Grouped temas ou elementos visuais.
////
//// ```gleam
//// import gbr/ui/theme
//// import gbr/ui/theme/grouped
////
//// let grouped = grouped.new()
////  |> grouped.insert(1, theme.new())
////  |> grouped.insert(2, theme.new())
////  |> grouped.insert(3, theme.new())
//// ```

import gleam/dict
import gleam/option.{None, Some}

pub opaque type Grouped(identifier, model) {
  Grouped(data: dict.Dict(identifier, model), f: Bool)
}

pub fn new() {
  from_list([])
}

pub fn from_list(list) {
  Grouped(data: dict.from_list(list), f: True)
}

pub fn insert(grouped, id, model) {
  Grouped(..grouped, data: dict.insert(grouped.data, id, model))
}

pub fn upsert(grouped, id, model) {
  Grouped(..grouped, data: dict.upsert(grouped.data, id, model))
}

pub fn delete(grouped, id) {
  Grouped(..grouped, data: dict.delete(grouped.data, id))
}

pub fn filter(grouped, filter) {
  let Grouped(data:, ..) = grouped
  let data = dict.filter(data, filter)

  Grouped(..grouped, data:)
}

pub fn map_values(grouped, mapper) {
  let Grouped(data:, ..) = grouped
  let data = dict.map_values(data, mapper)

  Grouped(..grouped, data:)
}

pub fn is_empty(grouped) {
  let Grouped(data:, ..) = grouped
  dict.is_empty(data)
}

pub fn size(grouped) {
  let Grouped(data:, ..) = grouped
  dict.size(data)
}

pub fn map(grouped, identifier, mapper) {
  case get(grouped, identifier) {
    Ok(select) ->
      Grouped(
        ..grouped,
        data: dict.insert(grouped.data, identifier, mapper(select)),
      )
    Error(Nil) -> grouped
  }
}

pub fn set(grouped, identifier, new_value, setter) {
  case get(grouped, identifier) {
    Ok(model) ->
      Grouped(
        ..grouped,
        data: dict.insert(grouped.data, identifier, setter(model, new_value)),
      )
    Error(Nil) -> grouped
  }
}

pub fn has_key(grouped, identifier) {
  let Grouped(data:, ..) = grouped
  dict.has_key(data, identifier)
}

pub fn get(grouped, identifier) {
  let Grouped(data:, ..) = grouped
  dict.get(data, identifier)
}

pub fn transform(grouped, identifier, transform) {
  let Grouped(data:, ..) = grouped

  case dict.get(data, identifier) {
    Ok(select) -> transform(select) |> Some
    Error(Nil) -> None
  }
}

pub fn each(grouped, consume) {
  let Grouped(data:, ..) = grouped
  let Nil = dict.each(data, consume)
}

pub fn to_list(grouped) {
  let Grouped(data:, ..) = grouped
  dict.to_list(data)
}
