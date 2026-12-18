//// GBR: UI Tabel elemento visual.

import gleam/bool
import gleam/list
import gleam/result

import lustre/attribute
import lustre/element

import gbr/ui/lustre
import gbr/ui/theme
import gbr/ui/theme/grouped

type ThemeId {
  Table
  THead
  TBody
  TFoot
  Th
  Tr
}

pub opaque type Model(column, item) {
  Model(
    data: Data(column, item),
    theme: grouped.Grouped(ThemeId, theme.UITheme(lustre.UILustre)),
  )
}

pub opaque type Data(column, item) {
  Data(columns: List(column), items: grouped.Grouped(String, item))
}

/// Builder efemero de renderizacao da tabela administrativa.
pub opaque type Render(column, item, message) {
  Render(
    model: Model(column, item),
    empty: List(element.Element(message)),
    body: #(List(attribute.Attribute(message)), List(element.Element(message))),
    head: #(List(attribute.Attribute(message)), List(element.Element(message))),
    foot: #(List(attribute.Attribute(message)), List(element.Element(message))),
    tr: List(attribute.Attribute(message)),
    th: List(attribute.Attribute(message)),
    // ports
    column: fn(column) -> element.Element(message),
    row: fn(#(column, String, item)) -> element.Element(message),
  )
}

pub fn new(columns, items) {
  Model(theme: grouped.new(), data: Data(columns:, items:))
}

pub fn render(model, column, row) {
  Render(
    model:,
    column:,
    row:,
    th: [],
    tr: [],
    empty: [],
    body: #([], []),
    head: #([], []),
    foot: #([], []),
  )
}

pub fn with_columns(model, columns) {
  Model(..model, data: Data(..model.data, columns:))
}

pub fn with_items(model, items) {
  Model(..model, data: Data(..model.data, items: grouped.from_list(items)))
}

pub fn with_theme(model, map) {
  Model(..model, theme: grouped.map(model.theme, Table, map))
}

pub fn with_theme_head(model, map) {
  Model(..model, theme: grouped.map(model.theme, THead, map))
}

pub fn with_theme_body(model, map) {
  Model(..model, theme: grouped.map(model.theme, TBody, map))
}

pub fn with_theme_foot(model, map) {
  Model(..model, theme: grouped.map(model.theme, TFoot, map))
}

pub fn with_theme_data_row(model, map) {
  Model(..model, theme: grouped.map(model.theme, Tr, map))
}

pub fn with_theme_head_row(model, map) {
  Model(..model, theme: grouped.map(model.theme, Th, map))
}

pub fn render_head(render, a, e) {
  Render(..render, head: #(a, e))
}

pub fn render_body(render, a, e) {
  Render(..render, body: #(a, e))
}

pub fn render_foot(render, a, e) {
  Render(..render, foot: #(a, e))
}

pub fn render_empty(render, empty) {
  Render(..render, empty:)
}

pub fn render_column(render, column_render) {
  Render(..render, column: column_render)
}

pub fn render_row(render, row_render) {
  Render(..render, row: row_render)
}

pub fn view(render, a, e) {
  let Render(model:, column:, row:, tr:, th:, empty:, body:, head:, foot:) =
    render
  let Model(theme:, data:) = model
  let Data(columns:, items:) = data

  let table =
    grouped.get(theme, Table)
    |> result.unwrap(theme.new())
  let thead =
    grouped.get(theme, THead)
    |> result.unwrap(theme.new())
  let tbody =
    grouped.get(theme, TBody)
    |> result.unwrap(theme.new())
  let tfoot =
    grouped.get(theme, TFoot)
    |> result.unwrap(theme.new())
  let data_row =
    grouped.get(theme, Tr)
    |> result.unwrap(theme.new())
  let head_row =
    grouped.get(theme, Th)
    |> result.unwrap(theme.new())
  let #(thead_attributes, thead_elements) = head
  let #(tbody_attributes, tbody_elements) = body
  let #(tfoot_attributes, tfoot_elements) = foot

  use <- bool.guard(list.is_empty(columns), element.none())

  let items = view_items(items, columns, data_row, row, empty, tr)
  let columns = view_columns(columns, head_row, column, th)
  let head =
    lustre.thead(
      thead,
      thead_attributes,
      thead_elements |> list.append([columns]),
    )
  let body =
    lustre.tbody(tbody, tbody_attributes, items |> list.append(tbody_elements))
  let foot = lustre.tfoot(tfoot, tfoot_attributes, tfoot_elements)

  lustre.table(table, a, [head, body, foot, ..e])
}

/// Retorna `html.th` para o cabecalho.
/// Uso: `view_column(_, column_render, theme, [], [])`
/// `|> render(model, _, item_render)`
pub fn view_column(column, render, theme, a, e) {
  lustre.th(theme, a, [render(column), e])
}

/// Retorna `html.td` para a celula da linha.
/// Uso: `view_row(_, item_render, theme, [], [])`
/// `|> render(model, column_render, _)`
pub fn view_row(row, render, theme, a, e) {
  let #(id, item) = row
  lustre.td(theme, [attribute.id(id), ..a], [render(item), e])
}

// --- Internal

fn view_columns(columns, theme, column_render, a) {
  columns |> list.map(column_render) |> lustre.tr(theme, a, _)
}

fn view_items(items, columns, theme, row_render, empty, a) {
  case grouped.is_empty(items) {
    False -> {
      use item <- list.map(grouped.to_list(items))
      let items = {
        use column <- list.map(columns)
        let #(id, item) = item
        #(column, id, item) |> row_render
      }
      lustre.tr(theme, a, items)
    }
    True -> empty
  }
}
