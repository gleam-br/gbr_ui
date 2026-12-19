//// GBR: UI Site Proof — Metricas de impacto, depoimentos e logos.

import gleam/list

import lustre/element.{type Element, text}

import gbr/ui/lustre as ui
import gbr/ui/site/recipe

/// Metrica tabular de credibilidade.
pub type MetricItem {
  MetricItem(value: String, label: String)
}

/// Depoimento semantico (`<blockquote>` + `<cite>`).
pub type TestimonialItem {
  TestimonialItem(quote: String, author: String, role: String)
}

/// Faixa horizontal de metricas de impacto.
pub fn metric_strip(metrics: List(MetricItem)) -> Element(msg) {
  let val_cls = "text-3xl sm:text-4xl font-black text-action-ink tabular-nums"
  ui.dl(
    ui.styled("grid grid-cols-2 md:grid-cols-4 gap-6 text-center"),
    [],
    list.map(metrics, fn(m) {
      ui.div(recipe.bento_card_theme(False), [], [
        ui.dd(ui.styled(val_cls), [], [text(m.value)]),
        ui.dt(ui.styled("text-xs sm:text-sm text-ink-muted font-medium"), [], [
          text(m.label),
        ]),
      ])
    }),
  )
}

/// Grade de depoimentos reais de clientes.
pub fn testimonial_grid(items: List(TestimonialItem)) -> Element(msg) {
  let cite_cls = "not-italic text-sm font-bold text-ink block"
  ui.div(
    ui.styled("grid grid-cols-1 md:grid-cols-3 gap-6"),
    [],
    list.map(items, fn(item) {
      ui.figure(recipe.bento_card_theme(False), [], [
        ui.blockquote(
          ui.styled("text-sm sm:text-base text-ink leading-relaxed"),
          [],
          [text(item.quote)],
        ),
        ui.div(ui.styled("pt-2 border-t border-border mt-auto"), [], [
          ui.cite(ui.styled(cite_cls), [], [text(item.author)]),
          ui.span(ui.styled("text-xs text-ink-muted"), [], [text(item.role)]),
        ]),
      ])
    }),
  )
}

/// Faixa horizontal de logos/parceiros.
pub fn logo_strip(label: String, logos: List(Element(msg))) -> Element(msg) {
  let lbl_cls = "text-xs font-semibold uppercase tracking-widest text-ink-muted"
  ui.div(ui.styled("flex flex-col items-center gap-4 text-center"), [], [
    ui.span(ui.styled(lbl_cls), [], [text(label)]),
    ui.div(
      ui.styled("flex flex-wrap items-center justify-center gap-8 opacity-80"),
      [],
      logos,
    ),
  ])
}
