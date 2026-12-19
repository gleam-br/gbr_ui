//// GBR: UI Site FAQ — Perguntas frequentes sobre `<details>` nativo (SEO).

import gleam/list

import lustre/attribute as attr
import lustre/element.{type Element, text}

import gbr/ui/headless/disclosure
import gbr/ui/lustre as ui
import gbr/ui/media/lucide
import gbr/ui/site/features
import gbr/ui/site/i18n.{type SiteLabels}

/// Item de pergunta e resposta.
pub type FaqItem {
  FaqItem(question: String, answer: String)
}

/// Secao completa de FAQ com titulo e acordeoes indexaveis.
pub fn faq_section(
  eyebrow: String,
  heading: String,
  subtitle: String,
  items: List(FaqItem),
  labels: SiteLabels,
) -> Element(msg) {
  let intro =
    features.section_intro(heading)
    |> features.with_intro_eyebrow(eyebrow)
    |> features.with_intro_subtitle(subtitle)
    |> features.view_intro()
  ui.div(ui.styled("max-w-3xl mx-auto w-full"), [], [
    intro,
    faq_list(items, labels),
  ])
}

/// Lista de acordeoes nativos `<details>/<summary>`.
pub fn faq_list(items: List(FaqItem), labels: SiteLabels) -> Element(msg) {
  ui.div(
    ui.styled("flex flex-col gap-3"),
    [attr.attribute("aria-label", labels.faq_list_aria)],
    list.map(items, render_item),
  )
}

fn render_item(item: FaqItem) -> Element(msg) {
  disclosure.native(False)
  |> disclosure.with_theme(fn(_) {
    ui.styled(
      "group rounded-card border border-border bg-surface overflow-hidden",
    )
  })
  |> disclosure.with_trigger_theme(fn(_) {
    ui.styled(
      "flex w-full items-center justify-between gap-4 px-5 py-4 text-left "
      <> "text-sm sm:text-base font-bold text-ink cursor-pointer list-none "
      <> "hover:bg-surface-subtle transition-colors",
    )
  })
  |> disclosure.with_panel_theme(fn(_) {
    ui.styled("px-5 pb-4 text-sm text-ink-muted leading-relaxed")
  })
  |> disclosure.view(
    [],
    [],
    [
      text(item.question),
      ui.span(ui.styled("shrink-0 text-ink-muted"), [], [
        lucide.chevron_down(18),
      ]),
    ],
    [text(item.answer)],
  )
}
