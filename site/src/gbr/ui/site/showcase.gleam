//// GBR: UI Site Showcase — Tour interativo por abas + moldura de dispositivo.

import gleam/list
import gleam/option.{type Option, None, Some}

import lustre/element.{type Element, text}

import gbr/ui/headless/tabs
import gbr/ui/lustre as ui
import gbr/ui/theme

/// Aba pipeavel de demonstracao de produto.
pub opaque type ShowcaseTab(msg) {
  ShowcaseTab(
    id: String,
    label: String,
    active: Bool,
    on_select: msg,
    content: Element(msg),
    icon: Option(Element(msg)),
    badge: Option(String),
  )
}

pub fn tab(
  id: String,
  label: String,
  active: Bool,
  on_select: msg,
  content: Element(msg),
) -> ShowcaseTab(msg) {
  ShowcaseTab(
    id: id,
    label: label,
    active: active,
    on_select: on_select,
    content: content,
    icon: None,
    badge: None,
  )
}

pub fn with_tab_icon(
  t: ShowcaseTab(msg),
  icon: Element(msg),
) -> ShowcaseTab(msg) {
  ShowcaseTab(..t, icon: Some(icon))
}

pub fn with_tab_badge(t: ShowcaseTab(msg), badge: String) -> ShowcaseTab(msg) {
  ShowcaseTab(..t, badge: Some(badge))
}

/// Tour por abas acessiveis (`gbr/ui/headless/tabs`).
pub fn product_showcase(
  aria_label: String,
  items: List(ShowcaseTab(msg)),
) -> Element(msg) {
  let tab_items =
    list.map(items, fn(item) {
      tabs.TabItem(item.id, render_tab_label(item), item.active, item.on_select)
    })
  let tablist =
    tabs.view_tablist(
      aria_label,
      ui.styled("flex flex-wrap justify-center gap-2 mb-6"),
      tab_button_theme,
      tab_items,
    )
  let active_panel = case list.find(items, fn(i) { i.active }) {
    Ok(item) -> tabs.view_panel(item.id, theme.new(), [], [item.content])
    Error(Nil) -> element.none()
  }
  ui.div(ui.styled("flex flex-col w-full"), [], [tablist, active_panel])
}

/// Configuracao pipeavel de moldura CSS de navegador/aplicacao.
pub opaque type DeviceFrame(msg) {
  DeviceFrame(
    child: Element(msg),
    url_bar: Option(String),
    status: Option(Element(msg)),
  )
}

pub fn device_frame(child: Element(msg)) -> DeviceFrame(msg) {
  DeviceFrame(child: child, url_bar: None, status: None)
}

pub fn with_url_bar(f: DeviceFrame(msg), url: String) -> DeviceFrame(msg) {
  DeviceFrame(..f, url_bar: Some(url))
}

pub fn with_frame_status(
  f: DeviceFrame(msg),
  status: Element(msg),
) -> DeviceFrame(msg) {
  DeviceFrame(..f, status: Some(status))
}

pub fn view_frame(f: DeviceFrame(msg)) -> Element(msg) {
  let url_el = case f.url_bar {
    None -> element.none()
    Some(url) ->
      ui.div(
        ui.styled(
          "mx-auto flex-1 max-w-xs truncate rounded-md bg-surface border "
          <> "border-border px-2.5 py-0.5 text-center font-mono text-[11px] "
          <> "text-ink-muted",
        ),
        [],
        [text(url)],
      )
  }
  let status_el = option.unwrap(f.status, element.none())
  let chrome =
    ui.div(
      ui.styled(
        "flex items-center gap-2 border-b border-border bg-surface-subtle "
        <> "px-4 py-2.5",
      ),
      [],
      [
        ui.div(ui.styled("flex items-center gap-1.5 shrink-0"), [], [
          dot("bg-status-error"),
          dot("bg-status-warn"),
          dot("bg-status-ok"),
        ]),
        url_el,
        ui.div(ui.styled("shrink-0"), [], [status_el]),
      ],
    )
  ui.div(
    ui.styled(
      "rounded-card border border-border bg-surface shadow-xl overflow-hidden",
    ),
    [],
    [chrome, ui.div(ui.styled("p-4 sm:p-6"), [], [f.child])],
  )
}

fn render_tab_label(item: ShowcaseTab(msg)) -> Element(msg) {
  let icon_el = option.unwrap(item.icon, element.none())
  let badge_el = case item.badge {
    None -> element.none()
    Some(b) ->
      ui.span(
        ui.styled(
          "rounded-full bg-anchor-ink/20 px-1.5 py-0.5 text-[10px] font-bold",
        ),
        [],
        [text(b)],
      )
  }
  ui.span(ui.styled("inline-flex items-center gap-1.5"), [], [
    icon_el,
    text(item.label),
    badge_el,
  ])
}

fn tab_button_theme(active: Bool) -> theme.UITheme(ui.UILustre) {
  case active {
    True ->
      ui.styled(
        "min-h-10 rounded-full px-4 text-sm font-semibold "
        <> "bg-brand-600 text-anchor-ink shadow-xs cursor-pointer "
        <> "inline-flex items-center",
      )
    False ->
      ui.styled(
        "min-h-10 rounded-full px-4 text-sm font-semibold "
        <> "bg-surface text-ink-muted border border-border "
        <> "hover:bg-surface-subtle cursor-pointer inline-flex items-center",
      )
  }
}

fn dot(color_cls: String) -> Element(msg) {
  ui.span(ui.styled("size-2.5 rounded-full " <> color_cls), [], [])
}
