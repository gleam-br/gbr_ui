//// GBR: UI PDV Receipt — Comprovante termico 58mm/80mm (Builder API).

import gleam/list

import lustre/attribute as attr
import lustre/element.{type Element, text}

import gbr/ui/lustre as ui
import gbr/ui/pdv/control
import gbr/ui/pdv/feedback
import gbr/ui/pdv/shell
import gbr/ui/theme

/// Linha de item impresso no comprovante.
pub type ReceiptLine {
  ReceiptLine(qty_and_name: String, total_label: String)
}

/// Dialogo modal pipeavel preparado para `@media print` 58mm/80mm.
pub opaque type ReceiptDialog(msg) {
  ReceiptDialog(
    open: Bool,
    badge_text: String,
    store_title: String,
    subtitle: String,
    meta: String,
    lines: List(ReceiptLine),
    totals_el: Element(msg),
    extra_el: Element(msg),
    actions_el: Element(msg),
  )
}

pub fn dialog(
  open: Bool,
  store_title: String,
  lines: List(ReceiptLine),
) -> ReceiptDialog(msg) {
  ReceiptDialog(
    open: open,
    badge_text: "",
    store_title: store_title,
    subtitle: "",
    meta: "",
    lines: lines,
    totals_el: element.none(),
    extra_el: element.none(),
    actions_el: element.none(),
  )
}

pub fn with_badge(
  d: ReceiptDialog(msg),
  badge_text: String,
) -> ReceiptDialog(msg) {
  ReceiptDialog(..d, badge_text: badge_text)
}

pub fn with_subtitle(
  d: ReceiptDialog(msg),
  subtitle: String,
) -> ReceiptDialog(msg) {
  ReceiptDialog(..d, subtitle: subtitle)
}

pub fn with_meta(d: ReceiptDialog(msg), meta: String) -> ReceiptDialog(msg) {
  ReceiptDialog(..d, meta: meta)
}

pub fn with_totals(
  d: ReceiptDialog(msg),
  totals_el: Element(msg),
) -> ReceiptDialog(msg) {
  ReceiptDialog(..d, totals_el: totals_el)
}

pub fn with_extra(
  d: ReceiptDialog(msg),
  extra_el: Element(msg),
) -> ReceiptDialog(msg) {
  ReceiptDialog(..d, extra_el: extra_el)
}

pub fn with_actions(
  d: ReceiptDialog(msg),
  actions_el: Element(msg),
) -> ReceiptDialog(msg) {
  ReceiptDialog(..d, actions_el: actions_el)
}

pub fn view(d: ReceiptDialog(msg)) -> Element(msg) {
  let line_els =
    list.map(d.lines, fn(l) {
      ui.div(ui.styled("flex items-center justify-between gap-2"), [], [
        ui.span(ui.styled("text-ink"), [], [text(l.qty_and_name)]),
        ui.span(ui.styled("font-semibold tabular-nums"), [], [
          text(l.total_label),
        ]),
      ])
    })
  let lines_box =
    ui.div(ui.styled("flex flex-col gap-1.5 text-sm"), [], line_els)
  shell.dialog(d.open, [
    render_header(d),
    control.hr(),
    lines_box,
    control.hr(),
    d.totals_el,
    d.extra_el,
    d.actions_el,
  ])
  |> shell.with_dialog_card_attrs([attr.attribute("data-print", "receipt")])
  |> shell.view_dialog()
}

fn render_header(d: ReceiptDialog(msg)) -> Element(msg) {
  let badge_el = case d.badge_text == "" {
    True -> element.none()
    False -> {
      let hide = [attr.attribute("data-print", "hide")]
      ui.div(ui.styled("mx-auto mb-1"), hide, [
        feedback.badge(
          theme.VariantSuccess,
          theme.AppearanceLight,
          d.badge_text,
        ),
      ])
    }
  }
  ui.div(ui.styled("flex flex-col gap-1 text-center"), [], [
    badge_el,
    ui.h2(ui.styled("text-base font-extrabold text-ink"), [], [
      text(d.store_title),
    ]),
    ui.span(ui.styled("text-xs text-ink-muted"), [], [text(d.subtitle)]),
    ui.span(ui.styled("text-xs text-ink-muted"), [], [text(d.meta)]),
  ])
}
