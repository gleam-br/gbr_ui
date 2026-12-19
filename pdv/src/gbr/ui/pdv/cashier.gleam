//// GBR: UI PDV Cashier — Hero de gaveta, PIN guard e card de venda (Builder).

import lustre/attribute as attr
import lustre/element.{type Element, text}

import gbr/ui/lustre as ui
import gbr/ui/media/lucide
import gbr/ui/pdv/feedback
import gbr/ui/pdv/i18n.{type PdvLabels}
import gbr/ui/theme

/// Hero pipeavel destacando o saldo esperado na gaveta de dinheiro.
pub opaque type ShiftHero(msg) {
  ShiftHero(
    heading: String,
    balance_label: String,
    subtitle: String,
    controls: List(Element(msg)),
  )
}

pub fn shift_hero(heading: String, balance_label: String) -> ShiftHero(msg) {
  ShiftHero(
    heading: heading,
    balance_label: balance_label,
    subtitle: "",
    controls: [],
  )
}

pub fn with_hero_subtitle(h: ShiftHero(msg), sub: String) -> ShiftHero(msg) {
  ShiftHero(..h, subtitle: sub)
}

pub fn with_hero_controls(
  h: ShiftHero(msg),
  controls: List(Element(msg)),
) -> ShiftHero(msg) {
  ShiftHero(..h, controls: controls)
}

pub fn view_shift_hero(h: ShiftHero(msg)) -> Element(msg) {
  let heading_cls =
    "text-xs font-semibold uppercase tracking-wide text-ink-muted"
  let bal_cls = "text-2xl sm:text-3xl font-black text-action-ink tabular-nums"
  feedback.card([attr.class("flex flex-col gap-4")], [
    ui.div(ui.styled("flex flex-wrap items-center justify-between gap-2"), [], [
      ui.div(ui.styled("flex flex-col gap-1"), [], [
        ui.span(ui.styled(heading_cls), [], [text(h.heading)]),
        ui.span(ui.styled(bal_cls), [], [text(h.balance_label)]),
      ]),
      ui.span(ui.styled("text-xs text-ink-muted"), [], [text(h.subtitle)]),
    ]),
    ui.div(ui.styled("flex flex-col gap-2.5"), [], h.controls),
  ])
}

/// Aviso de protecao por PIN gerencial para operacoes sensiveis.
pub fn pin_guard_banner(message: String) -> Element(msg) {
  ui.div(
    ui.styled(
      "flex items-center gap-2 rounded-btn border border-warn-200 bg-warn-50 "
      <> "px-3 py-2 text-xs font-semibold text-warn-ink",
    ),
    [],
    [lucide.lock(14), text(message)],
  )
}

/// Card pipeavel resumido de uma venda no historico do turno.
pub opaque type SaleCard(msg) {
  SaleCard(
    sale_id: String,
    meta: String,
    total_label: String,
    voided: Bool,
    actions: List(Element(msg)),
  )
}

pub fn sale_card(sale_id: String, total_label: String) -> SaleCard(msg) {
  SaleCard(
    sale_id: sale_id,
    meta: "",
    total_label: total_label,
    voided: False,
    actions: [],
  )
}

pub fn with_sale_meta(c: SaleCard(msg), meta: String) -> SaleCard(msg) {
  SaleCard(..c, meta: meta)
}

pub fn with_sale_voided(c: SaleCard(msg), voided: Bool) -> SaleCard(msg) {
  SaleCard(..c, voided: voided)
}

pub fn with_sale_actions(
  c: SaleCard(msg),
  actions: List(Element(msg)),
) -> SaleCard(msg) {
  SaleCard(..c, actions: actions)
}

pub fn view_sale_card(c: SaleCard(msg), labels: PdvLabels) -> Element(msg) {
  let badge_el = case c.voided {
    True ->
      feedback.badge(
        theme.VariantError,
        theme.AppearanceLight,
        labels.sale_voided,
      )
    False ->
      feedback.badge(
        theme.VariantSuccess,
        theme.AppearanceLight,
        labels.sale_completed,
      )
  }
  feedback.card([attr.class("flex flex-col gap-2")], [
    ui.div(ui.styled("flex items-start justify-between gap-2"), [], [
      ui.div(ui.styled("flex flex-col gap-0.5 min-w-0"), [], [
        ui.span(ui.styled("text-sm font-bold text-ink truncate"), [], [
          text(c.sale_id),
        ]),
        ui.span(ui.styled("text-xs text-ink-muted"), [], [text(c.meta)]),
      ]),
      badge_el,
    ]),
    ui.div(ui.styled("flex items-center justify-between gap-2 pt-1"), [], [
      ui.span(ui.styled("text-sm font-extrabold text-ink tabular-nums"), [], [
        text(c.total_label),
      ]),
      ui.div(ui.styled("flex items-center gap-1.5"), [], c.actions),
    ]),
  ])
}
