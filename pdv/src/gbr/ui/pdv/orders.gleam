//// GBR: UI PDV Orders — Grade e card pipeavel de comanda/mesa em aberto.

import lustre/attribute as attr
import lustre/element.{type Element, text}

import gbr/ui/lustre as ui
import gbr/ui/pdv/feedback
import gbr/ui/theme

/// Grade responsiva de comandas/mesas abertas.
pub fn order_grid(cards: List(Element(msg))) -> Element(msg) {
  let cls = "grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3"
  ui.div(ui.styled(cls), [], cards)
}

/// Card pipeavel de comanda/mesa com status badge, metadados, total e acoes.
pub opaque type OrderCard(msg) {
  OrderCard(
    title: String,
    kind_label: String,
    meta: String,
    total_label: String,
    actions: List(Element(msg)),
  )
}

pub fn card(
  title: String,
  kind_label: String,
  total_label: String,
) -> OrderCard(msg) {
  OrderCard(
    title: title,
    kind_label: kind_label,
    meta: "",
    total_label: total_label,
    actions: [],
  )
}

pub fn with_order_meta(c: OrderCard(msg), meta: String) -> OrderCard(msg) {
  OrderCard(..c, meta: meta)
}

pub fn with_order_actions(
  c: OrderCard(msg),
  actions: List(Element(msg)),
) -> OrderCard(msg) {
  OrderCard(..c, actions: actions)
}

pub fn view_card(c: OrderCard(msg)) -> Element(msg) {
  let foot_cls =
    "flex flex-wrap items-center justify-between gap-2 pt-2 border-t "
    <> "border-border"
  let badge_el =
    feedback.badge(theme.VariantSecondary, theme.AppearanceLight, c.kind_label)
  feedback.card([attr.class("flex flex-col gap-3")], [
    ui.div(ui.styled("flex items-start justify-between gap-2"), [], [
      ui.div(ui.styled("flex flex-col gap-0.5 min-w-0"), [], [
        ui.span(ui.styled("text-sm font-bold text-ink truncate"), [], [
          text(c.title),
        ]),
        ui.span(ui.styled("text-xs text-ink-muted"), [], [text(c.meta)]),
      ]),
      badge_el,
    ]),
    ui.div(ui.styled(foot_cls), [], [
      ui.span(
        ui.styled("text-base font-extrabold text-action-ink tabular-nums"),
        [],
        [text(c.total_label)],
      ),
      ui.div(ui.styled("flex items-center gap-1.5"), [], c.actions),
    ]),
  ])
}
