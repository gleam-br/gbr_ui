//// GBR: UI PDV Ticket — Painel, cabecalho, linhas, extras e dock mobile.

import lustre/attribute as attr
import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/headless/disclosure
import gbr/ui/lustre as ui
import gbr/ui/media/lucide
import gbr/ui/pdv/control
import gbr/ui/pdv/density.{type Density, Comfortable, Compact}
import gbr/ui/pdv/i18n.{type PdvLabels}
import gbr/ui/pdv/icons as pdv_icons
import gbr/ui/theme

/// Painel responsivo do ticket (lateral em `lg+`, sheet fullscreen em `<lg`).
pub opaque type TicketPanel(msg) {
  TicketPanel(
    sheet_open: Bool,
    header: Element(msg),
    boost_zone: Element(msg),
    body: Element(msg),
    footer: Element(msg),
  )
}

pub fn panel(
  sheet_open: Bool,
  header: Element(msg),
  body: Element(msg),
  footer: Element(msg),
) -> TicketPanel(msg) {
  TicketPanel(sheet_open, header, element.none(), body, footer)
}

pub fn with_boost_zone(
  p: TicketPanel(msg),
  boost_zone: Element(msg),
) -> TicketPanel(msg) {
  TicketPanel(..p, boost_zone: boost_zone)
}

pub fn view_panel(p: TicketPanel(msg)) -> Element(msg) {
  let cls = case p.sheet_open {
    True ->
      "fixed inset-0 z-40 flex flex-col bg-surface lg:static lg:z-auto "
      <> "lg:border-l lg:border-border lg:min-h-0"
    False ->
      "hidden lg:flex lg:flex-col bg-surface lg:border-l lg:border-border "
      <> "lg:min-h-0"
  }
  ui.aside(ui.styled(cls), [], [p.header, p.boost_zone, p.body, p.footer])
}

/// Cabecalho pipeavel do painel de ticket.
pub opaque type TicketHeader(msg) {
  TicketHeader(
    title: String,
    origin_badge: Element(msg),
    actions: List(Element(msg)),
  )
}

pub fn header(title: String, origin_badge: Element(msg)) -> TicketHeader(msg) {
  TicketHeader(title: title, origin_badge: origin_badge, actions: [])
}

pub fn with_header_actions(
  h: TicketHeader(msg),
  actions: List(Element(msg)),
) -> TicketHeader(msg) {
  TicketHeader(..h, actions: actions)
}

pub fn view_header(h: TicketHeader(msg)) -> Element(msg) {
  let cls =
    "shrink-0 flex items-center justify-between gap-2 border-b "
    <> "border-border px-4 py-3 bg-surface"
  ui.div(ui.styled(cls), [], [
    ui.div(ui.styled("flex items-center gap-2 min-w-0"), [], [
      ui.h2(ui.styled("text-sm font-extrabold text-ink"), [], [text(h.title)]),
      h.origin_badge,
    ]),
    ui.div(ui.styled("flex items-center gap-1"), [], h.actions),
  ])
}

/// Estado vazio compacto dedicado ao carrinho.
pub fn empty_ticket(
  icon: Element(msg),
  heading: String,
  hint: String,
) -> Element(msg) {
  let cls =
    "flex flex-col items-center justify-center gap-2 py-8 text-center "
    <> "text-ink-muted"
  ui.div(ui.styled(cls), [], [
    icon,
    ui.span(ui.styled("text-sm font-semibold text-ink"), [], [text(heading)]),
    ui.span(ui.styled("text-xs text-ink-muted"), [], [text(hint)]),
  ])
}

/// Descritor pipeavel de uma linha do carrinho/comanda.
pub opaque type TicketLine(msg) {
  TicketLine(
    name: String,
    unit_price_label: String,
    line_total_label: String,
    qty: Int,
    density: Density,
    on_decrement: msg,
    on_increment: msg,
  )
}

pub fn line(
  name: String,
  unit_price_label: String,
  line_total_label: String,
  qty: Int,
  on_decrement: msg,
  on_increment: msg,
) -> TicketLine(msg) {
  TicketLine(
    name: name,
    unit_price_label: unit_price_label,
    line_total_label: line_total_label,
    qty: qty,
    density: Comfortable,
    on_decrement: on_decrement,
    on_increment: on_increment,
  )
}

pub fn with_line_density(l: TicketLine(msg), d: Density) -> TicketLine(msg) {
  TicketLine(..l, density: d)
}

pub fn view_line(l: TicketLine(msg), labels: PdvLabels) -> Element(msg) {
  let pad = case l.density {
    Comfortable -> "py-2.5"
    Compact -> "py-1.5"
  }
  let stepper =
    control.qty_stepper(l.qty, l.name, l.on_decrement, l.on_increment)
    |> control.with_stepper_labels(labels)
    |> control.with_stepper_density(l.density)
    |> control.view_stepper()
  let tot_cls =
    "w-20 text-right text-sm font-bold text-ink tabular-nums shrink-0"
  ui.div(ui.styled("flex items-center justify-between gap-2 " <> pad), [], [
    ui.div(ui.styled("flex flex-col min-w-0 flex-1"), [], [
      ui.span(ui.styled("text-sm font-semibold text-ink truncate"), [], [
        text(l.name),
      ]),
      ui.span(ui.styled("text-xs text-ink-muted tabular-nums"), [], [
        text(l.unit_price_label <> labels.unit_price_suffix),
      ]),
    ]),
    stepper,
    ui.span(ui.styled(tot_cls), [], [text(l.line_total_label)]),
  ])
}

/// Acordeao controlado de extras do pedido (cliente, observacao, taxas).
pub opaque type ExtrasDisclosure(msg) {
  ExtrasDisclosure(id: String, label: String, open: Bool, on_toggle: msg)
}

pub fn extras(
  id: String,
  label: String,
  open: Bool,
  on_toggle: msg,
) -> ExtrasDisclosure(msg) {
  ExtrasDisclosure(id: id, label: label, open: open, on_toggle: on_toggle)
}

pub fn view_extras(
  e: ExtrasDisclosure(msg),
  body_children: List(Element(msg)),
) -> Element(msg) {
  let chev = case e.open {
    True -> lucide.chevron_up(16)
    False -> lucide.chevron_down(16)
  }
  disclosure.controlled(e.id, e.open)
  |> disclosure.with_theme(fn(_) {
    ui.styled(
      "shrink-0 rounded-card border border-border bg-surface-subtle/50 "
      <> "overflow-hidden",
    )
  })
  |> disclosure.with_trigger_theme(fn(_) {
    ui.styled(
      "flex w-full items-center justify-between px-3 py-2 text-xs "
      <> "font-bold text-ink hover:bg-surface-subtle cursor-pointer",
    )
  })
  |> disclosure.with_panel_theme(fn(_) {
    ui.styled("border-t border-border p-3 flex flex-col gap-2.5")
  })
  |> disclosure.view(
    [],
    [event.on_click(e.on_toggle)],
    [text(e.label), chev],
    body_children,
  )
}

/// Barra inferior fixa mobile (`<lg`) resumindo o carrinho e abrindo o sheet.
pub opaque type MobileDock(msg) {
  MobileDock(
    count_label: String,
    total_label: String,
    cta_label: String,
    on_open: msg,
  )
}

pub fn mobile_dock(
  count_label: String,
  total_label: String,
  cta_label: String,
  on_open: msg,
) -> MobileDock(msg) {
  MobileDock(count_label, total_label, cta_label, on_open)
}

pub fn view_mobile_dock(d: MobileDock(msg)) -> Element(msg) {
  let cta =
    control.button([text(d.cta_label)])
    |> control.variant(theme.VariantPrimary)
    |> control.appearance(theme.AppearanceFilled)
    |> control.size(theme.SizeMd)
    |> control.view_button([event.on_click(d.on_open)])
  let bar_cls =
    "pointer-events-auto flex items-center justify-between gap-3 "
    <> "rounded-card bg-anchor-900 text-anchor-ink px-3.5 py-2.5 "
    <> "shadow-xl border border-anchor-ink/10"
  let outer_cls =
    "lg:hidden fixed inset-x-0 bottom-[60px] z-20 px-3 pb-2 "
    <> "pointer-events-none"
  ui.div(ui.styled(outer_cls), [attr.attribute("data-print", "hide")], [
    ui.div(ui.styled(bar_cls), [], [
      ui.div(ui.styled("flex items-center gap-2 min-w-0"), [], [
        pdv_icons.cart(18),
        ui.div(ui.styled("flex flex-col leading-tight"), [], [
          ui.span(ui.styled("text-[11px] text-anchor-muted"), [], [
            text(d.count_label),
          ]),
          ui.span(ui.styled("text-sm font-black tabular-nums"), [], [
            text(d.total_label),
          ]),
        ]),
      ]),
      cta,
    ]),
  ])
}
