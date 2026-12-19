//// GBR: UI Data Table — Tabela ordenada sobre `List` com `TableThemes`.

import gleam/bool
import gleam/list

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type UITheme}

/// Temas individuais para cada slot estrutural da tabela.
pub type TableThemes {
  TableThemes(
    table: UITheme(UILustre),
    head: UITheme(UILustre),
    body: UITheme(UILustre),
    foot: UITheme(UILustre),
    head_row: UITheme(UILustre),
    data_row: UITheme(UILustre),
    head_cell: UITheme(UILustre),
    data_cell: UITheme(UILustre),
  )
}

/// Cria `TableThemes` neutros.
pub fn default_themes() -> TableThemes {
  TableThemes(
    table: theme.new(),
    head: theme.new(),
    body: theme.new(),
    foot: theme.new(),
    head_row: theme.new(),
    data_row: theme.new(),
    head_cell: theme.new(),
    data_cell: theme.new(),
  )
}

/// Renderiza uma tabela HTML preservando 100% da ordem de `columns` e `rows`.
pub fn view(
  themes: TableThemes,
  attrs: List(Attribute(msg)),
  columns: List(col),
  rows: List(row),
  render_head_cell: fn(col) -> Element(msg),
  render_cell: fn(col, row) -> Element(msg),
  empty_state: List(Element(msg)),
) -> Element(msg) {
  use <- bool.guard(list.is_empty(columns), element.none())

  let head_cells =
    list.map(columns, fn(col) {
      lustre.th(themes.head_cell, [], [render_head_cell(col)])
    })
  let head =
    lustre.thead(themes.head, [], [
      lustre.tr(themes.head_row, [], head_cells),
    ])

  let body_rows = case rows {
    [] -> empty_state
    _ ->
      list.map(rows, fn(row) {
        let cells =
          list.map(columns, fn(col) {
            lustre.td(themes.data_cell, [], [render_cell(col, row)])
          })
        lustre.tr(themes.data_row, [], cells)
      })
  }
  let body = lustre.tbody(themes.body, [], body_rows)

  lustre.table(themes.table, attrs, [head, body])
}
