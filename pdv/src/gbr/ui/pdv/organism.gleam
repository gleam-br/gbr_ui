//// GBR: UI PDV Organisms — Organismos de navegacao, dialogo e ciclo de boot
//// 100% agnosticos de dominio.

import gleam/int
import gleam/list

import lustre/attribute.{type Attribute} as attr
import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/lustre as ui
import gbr/ui/lustre/button as core_button
import gbr/ui/lustre/header as core_header
import gbr/ui/lustre/modal as core_modal
import gbr/ui/lustre/svg/lucide
import gbr/ui/pdv/molecule
import gbr/ui/pdv/recipe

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

/// Cabecalho ancorado 56px com slot de marca, abas desktop e acoes a direita.
pub fn header_bar(
  brand: Element(msg),
  tabs: List(NavItem(msg)),
  right: Element(msg),
) -> Element(msg) {
  core_header.new()
  |> core_header.with_theme(fn(_) { recipe.header_theme() })
  |> core_header.with_wrapper_theme(fn(_) { recipe.header_wrapper_theme() })
  |> core_header.view([attr.attribute("data-print", "hide")], [
    brand,
    render_desktop_tabs(tabs),
    right,
  ])
}

/// Barra inferior fixa mobile (`<md`) otimizada para zona do polegar.
pub fn bottom_nav(tabs: List(NavItem(msg))) -> Element(msg) {
  ui.nav(
    recipe.bottom_nav_theme(),
    [
      attr.attribute("aria-label", "Navegacao principal"),
      attr.attribute("data-print", "hide"),
    ],
    list.map(tabs, render_mobile_tab),
  )
}

/// Dialogo modal white-label sobre `<dialog>`.
pub fn dialog(
  open: Bool,
  attrs: List(Attribute(msg)),
  card_attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  core_modal.new()
  |> core_modal.with_open(open)
  |> core_modal.with_theme(fn(_) { recipe.modal_theme() })
  |> core_modal.view(attrs, [
    ui.div(
      ui.styled(
        "w-full max-w-md max-h-[90dvh] overflow-y-auto rounded-card "
        <> "bg-surface text-ink border border-border shadow-2xl p-5 "
        <> "flex flex-col gap-4",
      ),
      card_attrs,
      children,
    ),
  ])
}

/// Tela de inicializacao com logo, titulo, subtitulo e checklist de etapas.
pub fn boot_screen(
  logo_el: Element(msg),
  heading: String,
  subtitle: String,
  steps: List(#(String, Bool)),
) -> Element(msg) {
  ui.div(
    ui.styled(
      "flex flex-1 flex-col items-center justify-center gap-5 p-6 text-center",
    ),
    [],
    [
      ui.div(
        ui.styled(
          "flex size-16 items-center justify-center rounded-2xl bg-surface "
          <> "p-2.5 shadow-md border border-border",
        ),
        [],
        [logo_el],
      ),
      ui.div(ui.styled("flex flex-col gap-1"), [], [
        ui.h2(ui.styled("text-lg font-bold text-ink"), [], [text(heading)]),
        ui.p(ui.styled("text-sm text-ink-muted"), [], [text(subtitle)]),
      ]),
      ui.div(
        ui.styled("grid grid-cols-2 gap-2 w-full max-w-sm"),
        [],
        list.map(steps, render_boot_step),
      ),
    ],
  )
}

/// Tela de falha fatal durante inicializacao.
pub fn halted_screen(
  heading: String,
  detail: String,
  actions: List(Element(msg)),
) -> Element(msg) {
  ui.div(
    ui.styled(
      "flex flex-1 items-center justify-center p-6 mx-auto max-w-lg w-full",
    ),
    [],
    [molecule.empty_card(lucide.alert(26), heading, detail, actions)],
  )
}

// --- Internal ---------------------------------------------------------------

fn render_desktop_tabs(tabs: List(NavItem(msg))) -> Element(msg) {
  ui.nav(
    ui.styled("hidden md:flex items-center gap-1"),
    [attr.attribute("aria-label", "Abas principais")],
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

fn render_boot_step(step: #(String, Bool)) -> Element(msg) {
  let #(label, done) = step
  let box_cls = case done {
    True -> "border-action-200 bg-action-50 text-action-ink"
    False -> "border-border bg-surface text-ink-muted"
  }
  let icon_el = case done {
    True -> lucide.check(14)
    False -> lucide.clock(14)
  }
  ui.div(
    ui.styled(
      "flex items-center gap-2 rounded-btn border px-3 py-2 text-xs "
      <> "font-semibold "
      <> box_cls,
    ),
    [],
    [icon_el, text(label)],
  )
}
