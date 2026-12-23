//// GBR: UI PDV Navigation — Header, bottom bar, tabs e status pill.

import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}

import lustre/attribute as attr
import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/headless/button as core_button
import gbr/ui/layout/header as core_header
import gbr/ui/lustre as ui
import gbr/ui/pdv/feedback
import gbr/ui/pdv/i18n.{type PdvLabels}
import gbr/ui/pdv/recipe
import gbr/ui/pdv/status.{type StatusTone}
import gbr/ui/theme.{type UIVariant}

/// Descritor generico de item de navegacao (desktop tabs + mobile bottom bar).
pub type NavItem(msg) {
  NavItem(
    label: String,
    active: Bool,
    badge_count: Int,
    icon: Element(msg),
    on_select: msg,
  )
}

/// Descritor pipeavel de sub-aba segmentada com icone e badge opcionais.
pub opaque type SegmentTab(msg) {
  SegmentTab(
    label: String,
    active: Bool,
    count: Int,
    badge_variant: UIVariant,
    icon: Option(Element(msg)),
    on_select: msg,
  )
}

pub fn segment_tab(
  label: String,
  active: Bool,
  on_select: msg,
) -> SegmentTab(msg) {
  SegmentTab(
    label: label,
    active: active,
    count: 0,
    badge_variant: theme.VariantWarning,
    icon: None,
    on_select: on_select,
  )
}

pub fn with_tab_count(
  t: SegmentTab(msg),
  count: Int,
  variant: UIVariant,
) -> SegmentTab(msg) {
  SegmentTab(..t, count: count, badge_variant: variant)
}

pub fn with_tab_icon(
  t: SegmentTab(msg),
  icon: Element(msg),
) -> SegmentTab(msg) {
  SegmentTab(..t, icon: Some(icon))
}

/// Cabecalho ancorado 56px com slot de marca, abas desktop e acoes a direita.
pub fn header_bar(
  brand: Element(msg),
  tabs: List(NavItem(msg)),
  right: Element(msg),
  labels: PdvLabels,
) -> Element(msg) {
  core_header.new()
  |> core_header.with_theme(fn(_) { recipe.header_theme() })
  |> core_header.with_wrapper_theme(fn(_) { recipe.header_wrapper_theme() })
  |> core_header.view([attr.attribute("data-print", "hide")], [
    brand,
    render_desktop_tabs(tabs, labels.desktop_tabs_aria),
    right,
  ])
}

/// Barra inferior fixa mobile (`<md`) otimizada para zona do polegar.
pub fn bottom_nav(tabs: List(NavItem(msg)), labels: PdvLabels) -> Element(msg) {
  ui.nav(
    recipe.bottom_nav_theme(),
    [
      attr.attribute("aria-label", labels.main_nav_aria),
      attr.attribute("data-print", "hide"),
    ],
    list.map(tabs, render_mobile_tab),
  )
}

/// Seletor segmentado de secoes internas com icone e badge semantica.
pub fn section_switcher(
  aria_label: String,
  tabs: List(SegmentTab(msg)),
) -> Element(msg) {
  let cls =
    "grid auto-cols-fr grid-flow-col gap-1 rounded-card bg-surface-subtle "
    <> "p-1 border border-border"
  ui.div(
    ui.styled(cls),
    [
      attr.attribute("role", "tablist"),
      attr.attribute("aria-label", aria_label),
    ],
    list.map(tabs, render_segment_tab),
  )
}

/// Pill compacta de status operacional (dot + rotulo).
pub fn status_pill(
  tone: StatusTone,
  pulse: Bool,
  label: String,
) -> Element(msg) {
  ui.div(
    ui.styled(
      "inline-flex items-center gap-1.5 rounded-full bg-anchor-950/70 "
      <> "border border-anchor-ink/15 px-2.5 py-1 text-xs font-semibold "
      <> "text-anchor-ink whitespace-nowrap",
    ),
    [],
    [feedback.status_dot(tone, pulse), text(label)],
  )
}

fn render_desktop_tabs(
  tabs: List(NavItem(msg)),
  aria_label: String,
) -> Element(msg) {
  ui.nav(
    ui.styled("hidden md:flex items-center gap-1"),
    [attr.attribute("aria-label", aria_label)],
    list.map(tabs, render_desktop_tab),
  )
}

fn render_desktop_tab(item: NavItem(msg)) -> Element(msg) {
  let aria = case item.active {
    True -> attr.attribute("aria-current", "page")
    False -> attr.none()
  }
  let state_cls = case item.active {
    True -> "bg-brand-600 text-anchor-ink shadow-xs"
    False -> "text-anchor-muted hover:bg-anchor-ink/10 hover:text-anchor-ink"
  }
  core_button.normal()
  |> core_button.with_theme(fn(_) {
    ui.styled(
      "inline-flex items-center gap-1.5 min-h-9 px-3 rounded-btn "
      <> "text-xs lg:text-sm font-semibold transition-colors cursor-pointer "
      <> state_cls,
    )
  })
  |> core_button.view([aria, event.on_click(item.on_select)], [
    item.icon,
    text(item.label),
    render_tab_badge(item.badge_count),
  ])
}

fn render_mobile_tab(item: NavItem(msg)) -> Element(msg) {
  let aria = case item.active {
    True -> attr.attribute("aria-current", "page")
    False -> attr.none()
  }
  let state_cls = case item.active {
    True -> "text-brand-600 font-bold"
    False -> "text-ink-muted hover:text-ink"
  }
  core_button.normal()
  |> core_button.with_theme(fn(_) {
    ui.styled(
      "relative flex flex-col items-center justify-center gap-0.5 py-2 "
      <> "min-h-14 text-[11px] transition-colors cursor-pointer "
      <> state_cls,
    )
  })
  |> core_button.view([aria, event.on_click(item.on_select)], [
    item.icon,
    ui.span(ui.styled("leading-none"), [], [text(item.label)]),
    render_mobile_badge(item.badge_count),
  ])
}

fn render_segment_tab(tab: SegmentTab(msg)) -> Element(msg) {
  let selected = case tab.active {
    True -> "true"
    False -> "false"
  }
  let cls = case tab.active {
    True -> "bg-surface text-ink shadow-xs font-bold"
    False -> "text-ink-muted hover:text-ink font-semibold"
  }
  let icon_el = option.unwrap(tab.icon, element.none())
  let badge_el = case tab.count > 0 {
    False -> element.none()
    True ->
      feedback.badge(
        tab.badge_variant,
        theme.AppearanceLight,
        int.to_string(tab.count),
      )
  }
  let btn_cls =
    "inline-flex items-center justify-center gap-2 min-h-10 rounded-btn "
    <> "px-3 text-sm transition-colors cursor-pointer "
    <> cls
  core_button.normal()
  |> core_button.with_theme(fn(_) { ui.styled(btn_cls) })
  |> core_button.view(
    [
      attr.attribute("role", "tab"),
      attr.attribute("aria-selected", selected),
      event.on_click(tab.on_select),
    ],
    [icon_el, text(tab.label), badge_el],
  )
}

fn render_tab_badge(count: Int) -> Element(msg) {
  case count > 0 {
    False -> element.none()
    True ->
      ui.span(
        ui.styled(
          "inline-flex min-w-5 h-5 items-center justify-center rounded-full "
          <> "bg-action-600 px-1.5 text-[11px] font-bold text-anchor-ink "
          <> "tabular-nums",
        ),
        [],
        [text(int.to_string(count))],
      )
  }
}

fn render_mobile_badge(count: Int) -> Element(msg) {
  case count > 0 {
    False -> element.none()
    True ->
      ui.span(
        ui.styled(
          "absolute top-1.5 right-3 inline-flex min-w-4 h-4 items-center "
          <> "justify-center rounded-full bg-brand-600 px-1 text-[10px] "
          <> "font-bold text-anchor-ink tabular-nums",
        ),
        [],
        [text(int.to_string(count))],
      )
  }
}
