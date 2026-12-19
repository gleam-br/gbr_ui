//// GBR: UI Site Showcase — Tour interativo por abas + moldura de dispositivo.

import gleam/list

import lustre/element.{type Element, text}

import gbr/ui/headless/tabs
import gbr/ui/lustre as ui
import gbr/ui/theme

/// Aba de demonstracao de produto.
pub type ShowcaseTab(msg) {
  ShowcaseTab(
    id: String,
    label: String,
    active: Bool,
    content: Element(msg),
    on_select: msg,
  )
}

/// Tour por abas acessiveis (`gbr/ui/headless/tabs`) dentro de moldura.
pub fn product_showcase(
  aria_label: String,
  items: List(ShowcaseTab(msg)),
) -> Element(msg) {
  let tab_items =
    list.map(items, fn(item) {
      tabs.TabItem(item.id, text(item.label), item.active, item.on_select)
    })

  let tablist =
    tabs.view_tablist(
      aria_label,
      ui.styled("flex flex-wrap justify-center gap-2 mb-6"),
      fn(active) {
        case active {
          True ->
            ui.styled(
              "min-h-10 rounded-full px-4 text-sm font-semibold "
              <> "bg-brand-600 text-anchor-ink shadow-xs cursor-pointer",
            )
          False ->
            ui.styled(
              "min-h-10 rounded-full px-4 text-sm font-semibold "
              <> "bg-surface text-ink-muted border border-border "
              <> "hover:bg-surface-subtle cursor-pointer",
            )
        }
      },
      tab_items,
    )

  let active_panel = case list.find(items, fn(i) { i.active }) {
    Ok(item) ->
      tabs.view_panel(item.id, theme.new(), [], [device_frame(item.content)])
    Error(Nil) -> element.none()
  }

  ui.div(ui.styled("flex flex-col w-full"), [], [tablist, active_panel])
}

/// Moldura CSS pura de browser/aplicacao para prints ou previews vivos.
pub fn device_frame(child: Element(msg)) -> Element(msg) {
  let chrome =
    ui.div(
      ui.styled(
        "flex items-center gap-1.5 border-b border-border bg-surface-subtle "
        <> "px-4 py-2.5",
      ),
      [],
      [
        dot("bg-status-error"),
        dot("bg-status-warn"),
        dot("bg-status-ok"),
      ],
    )

  ui.div(
    ui.styled(
      "rounded-card border border-border bg-surface shadow-xl overflow-hidden",
    ),
    [],
    [chrome, ui.div(ui.styled("p-4 sm:p-6"), [], [child])],
  )
}

fn dot(color_cls: String) -> Element(msg) {
  ui.span(ui.styled("size-2.5 rounded-full " <> color_cls), [], [])
}
