//// GBR: UI Headless Tabs — Abas WAI-ARIA (`tablist`, `tab`, `tabpanel`).

import gleam/list

import lustre/attribute.{type Attribute} as a
import lustre/element.{type Element}
import lustre/event

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type UITheme}

/// Descritor tipado de uma aba.
pub type TabItem(msg) {
  TabItem(id: String, label: Element(msg), active: Bool, on_select: msg)
}

/// Renderiza uma barra `role="tablist"` acessivel.
pub fn view_tablist(
  aria_label: String,
  list_theme: UITheme(UILustre),
  tab_theme_fn: fn(Bool) -> UITheme(UILustre),
  items: List(TabItem(msg)),
) -> Element(msg) {
  let tabs =
    list.map(items, fn(item) {
      let selected = case item.active {
        True -> "true"
        False -> "false"
      }
      let tab_index = case item.active {
        True -> "0"
        False -> "-1"
      }
      lustre.button(
        tab_theme_fn(item.active),
        [
          a.type_("button"),
          a.id(item.id <> "-tab"),
          a.attribute("role", "tab"),
          a.attribute("aria-selected", selected),
          a.attribute("aria-controls", item.id <> "-panel"),
          a.attribute("tabindex", tab_index),
          event.on_click(item.on_select),
        ],
        [item.label],
      )
    })

  lustre.div(
    list_theme,
    [a.attribute("role", "tablist"), a.attribute("aria-label", aria_label)],
    tabs,
  )
}

/// Renderiza o painel correspondente `role="tabpanel"`.
pub fn view_panel(
  id: String,
  panel_theme: UITheme(UILustre),
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  lustre.div(
    panel_theme,
    [
      a.id(id <> "-panel"),
      a.attribute("role", "tabpanel"),
      a.attribute("aria-labelledby", id <> "-tab"),
      ..attrs
    ],
    children,
  )
}
