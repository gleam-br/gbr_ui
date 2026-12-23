//// GBR: UI Headless Input — Campo `<input>` tipado e acessivel.

import gleam/int
import gleam/option.{type Option, None, Some}
import gleam/string

import lustre/attribute.{type Attribute} as a
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo do input headless.
pub opaque type Model {
  Model(
    id: String,
    type_: Kind,
    value: Option(String),
    name: Option(String),
    required: Option(Bool),
    invalid: Bool,
    described_by: Option(String),
    theme: UITheme(UILustre),
  )
}

/// Variantes semanticas de `<input>`.
pub type Kind {
  Hidden
  Checkbox(checked: Option(Bool))
  Tel
  Email
  Text
  Password
  Radio(name: String, checked: Option(Bool))
  Url
  Color
  Range
  Number(min: Option(Int), max: Option(Int))
  Date
  Time
  Week
  Month
  DateTimeLocal
  Search
  File
}

/// Cria input de texto padrao com `id`.
pub fn new(id: String) -> Model {
  Model(
    id:,
    type_: Text,
    value: None,
    name: None,
    required: None,
    invalid: False,
    described_by: None,
    theme: theme.new(),
  )
}

/// Cria input com tipo explicito.
pub fn new_typed(id: String, type_: Kind) -> Model {
  new(id) |> with_type(type_)
}

pub fn text(id: String) -> Model {
  new_typed(id, Text)
}

pub fn password(id: String) -> Model {
  new_typed(id, Password)
}

pub fn hidden(id: String) -> Model {
  new_typed(id, Hidden)
}

pub fn checkbox(id: String, checked: Option(Bool)) -> Model {
  new_typed(id, Checkbox(checked:))
}

pub fn email(id: String) -> Model {
  new_typed(id, Email)
}

pub fn tel(id: String) -> Model {
  new_typed(id, Tel)
}

pub fn search(id: String) -> Model {
  new_typed(id, Search)
}

pub fn number(id: String, min: Option(Int), max: Option(Int)) -> Model {
  new_typed(id, Number(min:, max:))
}

pub fn with_id(model: Model, id: String) -> Model {
  Model(..model, id:)
}

pub fn with_type(model: Model, type_: Kind) -> Model {
  Model(..model, type_:)
}

pub fn with_name(model: Model, name: String) -> Model {
  Model(..model, name: Some(name))
}

pub fn with_required(model: Model, required: Bool) -> Model {
  Model(..model, required: Some(required))
}

pub fn with_invalid(model: Model, invalid: Bool) -> Model {
  Model(..model, invalid:)
}

pub fn with_described_by(model: Model, target_id: String) -> Model {
  Model(..model, described_by: string.to_option(target_id))
}

pub fn with_value(model: Model, value: String) -> Model {
  Model(..model, value: string.to_option(value))
}

pub fn without_value(model: Model) -> Model {
  Model(..model, value: None)
}

pub fn with_theme(
  model: Model,
  transform: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: transform(model.theme))
}

pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

pub fn id(model: Model) -> String {
  model.id
}

pub fn type_(model: Model) -> Kind {
  model.type_
}

pub fn name(model: Model) -> Option(String) {
  model.name
}

pub fn required(model: Model) -> Option(Bool) {
  model.required
}

pub fn value(model: Model) -> Option(String) {
  model.value
}

/// Renderiza o `<input>` com atributos A11y derivados.
pub fn view(
  model: Model,
  with attributes: List(Attribute(msg)),
) -> Element(msg) {
  let Model(
    id:,
    type_:,
    value:,
    name:,
    required:,
    invalid:,
    described_by:,
    theme:,
  ) = model

  let typed_attrs = type_to_attributes(type_, attributes)
  let #(min_attr, max_attr) = range_attrs(type_)
  let invalid_attr = case invalid {
    True -> a.attribute("aria-invalid", "true")
    False -> a.none()
  }
  let desc_attr =
    described_by
    |> option.map(a.attribute("aria-describedby", _))
    |> option.unwrap(a.none())

  lustre.input(theme, [
    a.id(id),
    a.type_(kind_to_type(type_)),
    a.value(option.unwrap(value, "")),
    option.map(name, a.name) |> option.unwrap(a.none()),
    option.map(required, a.required) |> option.unwrap(a.none()),
    invalid_attr,
    desc_attr,
    min_attr,
    max_attr,
    ..typed_attrs
  ])
}

fn range_attrs(type_: Kind) -> #(Attribute(msg), Attribute(msg)) {
  case type_ {
    Number(min:, max:) -> #(
      option.map(min, fn(v) { a.min(int.to_string(v)) })
        |> option.unwrap(a.none()),
      option.map(max, fn(v) { a.max(int.to_string(v)) })
        |> option.unwrap(a.none()),
    )
    _ -> #(a.none(), a.none())
  }
}

fn type_to_attributes(
  type_: Kind,
  attributes: List(Attribute(msg)),
) -> List(Attribute(msg)) {
  case type_ {
    Radio(name:, checked:) -> [
      a.name(name),
      checked |> option.map(a.checked) |> option.unwrap(a.none()),
      ..attributes
    ]
    Checkbox(checked:) -> [
      checked |> option.map(a.checked) |> option.unwrap(a.none()),
      ..attributes
    ]
    _ -> attributes
  }
}

fn kind_to_type(type_: Kind) -> String {
  case type_ {
    Tel -> "tel"
    Email -> "email"
    Text -> "text"
    Password -> "password"
    Url -> "url"
    Color -> "color"
    Range -> "range"
    Number(_, _) -> "number"
    Date -> "date"
    Time -> "time"
    Week -> "week"
    Month -> "month"
    DateTimeLocal -> "datetime-local"
    Search -> "search"
    Radio(_, _) -> "radio"
    File -> "file"
    Hidden -> "hidden"
    Checkbox(_) -> "checkbox"
  }
}
