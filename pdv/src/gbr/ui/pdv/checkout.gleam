//// GBR: UI PDV Checkout — Pagamento, troco, resumo e dock de finalizacao.

import gleam/list
import gleam/option.{type Option, None, Some}

import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/lustre as ui
import gbr/ui/pdv/control
import gbr/ui/theme

/// Aba pipeavel de meio de pagamento com atalho `<kbd>` opcional.
pub opaque type PaymentTab(msg) {
  PaymentTab(
    label: String,
    active: Bool,
    shortcut: Option(String),
    on_select: msg,
  )
}

pub fn payment_tab(
  label: String,
  active: Bool,
  on_select: msg,
) -> PaymentTab(msg) {
  PaymentTab(label: label, active: active, shortcut: None, on_select: on_select)
}

pub fn with_tab_shortcut(t: PaymentTab(msg), key: String) -> PaymentTab(msg) {
  PaymentTab(..t, shortcut: Some(key))
}

/// Linha de resumo financeiro (subtotal, desconto, taxa, total).
pub type SummaryRow {
  SummaryRow(label: String, value: String, emphasized: Bool)
}

/// Seletor responsivo em grade de meios de pagamento.
pub fn payment_selector(tabs: List(PaymentTab(msg))) -> Element(msg) {
  let items = list.map(tabs, render_payment_tab)
  ui.div(ui.styled("grid grid-cols-2 sm:grid-cols-5 gap-1"), [], items)
}

fn render_payment_tab(tab: PaymentTab(msg)) -> Element(msg) {
  let content = case tab.shortcut {
    None -> [text(tab.label)]
    Some(key) -> [text(tab.label), control.kbd(key)]
  }
  control.chip(tab.active, content)
  |> control.chip_variant(theme.VariantPrimary)
  |> control.view_chip([event.on_click(tab.on_select)])
}

/// Destaque de troco a devolver ou alerta de valor insuficiente.
pub fn change_readout(
  label: String,
  amount_or_err: Result(String, String),
) -> Element(msg) {
  case amount_or_err {
    Ok(chg) ->
      ui.div(
        ui.styled(
          "flex items-center justify-between gap-2 rounded-btn bg-action-50 "
          <> "border border-action-200 px-3 py-1.5 text-xs font-bold "
          <> "text-action-ink tabular-nums",
        ),
        [],
        [
          ui.span(theme.new(), [], [text(label)]),
          ui.span(theme.new(), [], [text(chg)]),
        ],
      )
    Error(err) ->
      ui.span(ui.styled("text-xs font-semibold text-danger-ink"), [], [
        text(err),
      ])
  }
}

/// Bloco de resumo financeiro tabular (subtotal, descontos, total).
pub fn pricing_summary(rows: List(SummaryRow)) -> Element(msg) {
  let items =
    list.map(rows, fn(row) {
      let cls = case row.emphasized {
        True ->
          "flex items-baseline justify-between gap-2 text-base font-black "
          <> "text-ink tabular-nums pt-1"
        False ->
          "flex items-center justify-between gap-2 text-xs text-ink-muted "
          <> "tabular-nums"
      }
      ui.div(ui.styled(cls), [], [
        ui.span(theme.new(), [], [text(row.label)]),
        ui.span(theme.new(), [], [text(row.value)]),
      ])
    })
  ui.div(
    ui.styled("flex flex-col gap-1 pt-2 border-t border-border"),
    [],
    items,
  )
}

/// Rodape ancorado do checkout com resumo, validacao e CTAs.
pub opaque type CheckoutDock(msg) {
  CheckoutDock(
    summary_el: Element(msg),
    validation_el: Element(msg),
    secondary_action: Option(Element(msg)),
    primary_action: Element(msg),
  )
}

pub fn dock(
  summary_el: Element(msg),
  primary_action: Element(msg),
) -> CheckoutDock(msg) {
  CheckoutDock(summary_el, element.none(), None, primary_action)
}

pub fn with_validation_hint(
  d: CheckoutDock(msg),
  el: Element(msg),
) -> CheckoutDock(msg) {
  CheckoutDock(..d, validation_el: el)
}

pub fn with_secondary_action(
  d: CheckoutDock(msg),
  el: Element(msg),
) -> CheckoutDock(msg) {
  CheckoutDock(..d, secondary_action: Some(el))
}

pub fn view_dock(d: CheckoutDock(msg)) -> Element(msg) {
  let actions_el = case d.secondary_action {
    None -> d.primary_action
    Some(sec) ->
      ui.div(ui.styled("grid grid-cols-[auto_1fr] gap-2"), [], [
        sec,
        d.primary_action,
      ])
  }
  let cls =
    "shrink-0 border-t border-border bg-surface px-4 py-3 flex "
    <> "flex-col gap-2.5 shadow-lg "
    <> "pb-[max(0.75rem,env(safe-area-inset-bottom))]"
  ui.div(ui.styled(cls), [], [d.summary_el, d.validation_el, actions_el])
}
