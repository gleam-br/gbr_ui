//// GBR: UI Dropdown elemento visual.

import gleam/bool
import gleam/list
import lustre/attribute

import lustre/element

import gbr/ui/lustre
import gbr/ui/theme
import gbr/ui/theme/grouped

pub opaque type Model(item) {
  Model(
    theme: theme.UITheme(lustre.UILustre),
    open: Bool,
    items: grouped.Grouped(String, Item(item)),
  )
}

pub opaque type Item(item) {
  Item(item)
}

pub fn new() {
  let theme = theme.new()
  Model(theme:, open: False, items: grouped.new())
}

pub fn item(id, model) {
  #(id, Item(model))
}

pub fn with_open(model, open) {
  Model(..model, open:)
}

pub fn with_items(model, items) {
  Model(..model, items: grouped.from_list(items))
}

pub fn with_theme(model, map) {
  Model(..model, theme: map(model.theme))
}

pub opaque type Render(item, msg) {
  Render(
    model: Model(item),
    item_render: fn(#(String, item)) -> element.Element(msg),
    header: List(element.Element(msg)),
  )
}

pub fn render(model, item_render) {
  Render(model:, item_render:, header: [])
}

/// Ideal o retorno da função ser um `html.li`.
pub fn render_item(render, item_render) {
  Render(..render, item_render:)
}

/// Conjunto de elementos que formal o cabeçalho do dropdown.
pub fn render_header(render, header) {
  Render(..render, header:)
}

/// Retorna `html.ul`, sendo os items renderizados a parte.
pub fn view(render, a, e) {
  let Render(model:, item_render:, header:) = render
  let Model(theme:, open:, items:) = model

  use <- bool.guard(!open, element.none())

  let items =
    grouped.to_list(items)
    |> list.map(unwrap_item)
    |> list.map(item_render)
  let e =
    header
    |> list.append(items)
    |> list.append(e)

  lustre.ul(theme, a, e)
}

/// Retorna um `html.li` tematico.
/// Uso: `view_item(_, render_item, theme, [], [])`
/// `|> render(model, _) |> view([], [])`
pub fn view_item(item, render, theme, a, e) {
  let #(id, item) = item
  lustre.li(theme, [attribute.id(id), ..a], [render(item), e])
}

// --- Internal

fn unwrap_item(item) {
  let #(id, Item(item)) = item
  #(id, item)
}
