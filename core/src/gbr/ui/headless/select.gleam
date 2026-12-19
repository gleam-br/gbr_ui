//// GBR: UI Headless Select — `<select>` ordenado sobre `List` (zero Dict).

import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute} as a
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Opcao ou grupo de opcoes preservando exatamente a ordem declarada.
pub type SelectOption {
  OptionItem(value: String, label: String, selected: Bool)
  OptionGroup(label: String, items: List(SelectOption))
}

/// Modelo do `<select>` headless.
pub opaque type Model {
  Model(
    id: String,
    name: Option(String),
    multiple: Bool,
    size: Option(Int),
    options: List(SelectOption),
    theme: UITheme(UILustre),
  )
}

/// Cria novo `<select>` vazio com `id`.
pub fn new(id: String) -> Model {
  Model(
    id:,
    name: None,
    multiple: False,
    size: None,
    options: [],
    theme: theme.new(),
  )
}

/// Atalho para criar um item de opcao simples.
pub fn item(value: String, label: String, selected: Bool) -> SelectOption {
  OptionItem(value:, label:, selected:)
}

/// Atalho para criar um grupo `<optgroup>`.
pub fn group(label: String, items: List(SelectOption)) -> SelectOption {
  OptionGroup(label:, items:)
}

pub fn with_id(model: Model, id: String) -> Model {
  Model(..model, id:)
}

pub fn with_name(model: Model, name: String) -> Model {
  Model(..model, name: Some(name))
}

pub fn with_multiple(model: Model, multiple: Bool) -> Model {
  Model(..model, multiple:)
}

pub fn with_size(model: Model, size: Int) -> Model {
  Model(..model, size: Some(size))
}

pub fn with_options(model: Model, options: List(SelectOption)) -> Model {
  Model(..model, options:)
}

pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

/// Renderiza `<select>` preservando 100% da ordem de `options`.
pub fn view(model: Model, attrs: List(Attribute(msg))) -> Element(msg) {
  let Model(id:, name:, multiple:, size:, options:, theme:) = model
  let name_attr =
    name
    |> option.map(a.name)
    |> option.unwrap(a.none())
  let size_attr =
    size
    |> option.map(fn(n) { a.size(int.to_string(n)) })
    |> option.unwrap(a.none())
  let all_attrs = [
    a.id(id),
    a.multiple(multiple),
    name_attr,
    size_attr,
    ..attrs
  ]
  let children = list.map(options, render_option)

  lustre.select(theme, all_attrs, children)
}

fn render_option(opt: SelectOption) -> Element(msg) {
  case opt {
    OptionItem(value:, label:, selected:) ->
      lustre.option(theme.new(), [a.value(value), a.selected(selected)], label)
    OptionGroup(label:, items:) ->
      lustre.optgroup(
        theme.new(),
        [a.attribute("label", label)],
        list.map(items, render_option),
      )
  }
}
