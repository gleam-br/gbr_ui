//// GBR: UI Site Legal — Paginas de Termos de Uso, Privacidade (LGPD) e SLA.

import gleam/list

import lustre/element.{type Element, text}

import gbr/ui/layout/container
import gbr/ui/lustre as ui
import gbr/ui/theme

/// Secao numerada de documento juridico/comercial.
pub type LegalSection {
  LegalSection(heading: String, paragraphs: List(String))
}

/// Pagina institucional limpa para Termos, LGPD ou SLA.
pub fn legal_page(
  title: String,
  updated_at: String,
  sections: List(LegalSection),
) -> Element(msg) {
  let inner =
    container.new()
    |> container.with_max_width(theme.SizeLg)
    |> container.with_recipe(ui.recipe_class(
      "px-4 sm:px-6 py-14 sm:py-20 flex flex-col gap-8",
    ))
    |> container.view([], [
      ui.div(ui.styled("flex flex-col gap-2 border-b border-border pb-6"), [], [
        ui.h1(ui.styled("text-3xl sm:text-4xl font-extrabold text-ink"), [], [
          text(title),
        ]),
        ui.time(ui.styled("text-xs text-ink-muted"), [], [text(updated_at)]),
      ]),
      ui.div(
        ui.styled("flex flex-col gap-8"),
        [],
        list.map(sections, prose_block),
      ),
    ])

  ui.article(ui.styled("w-full bg-canvas text-ink"), [], [inner])
}

/// Bloco tipografico legivel para leitura longa.
pub fn prose_block(section: LegalSection) -> Element(msg) {
  ui.section(ui.styled("flex flex-col gap-3"), [], [
    ui.h2(ui.styled("text-xl font-bold text-ink"), [], [text(section.heading)]),
    ui.div(
      ui.styled("flex flex-col gap-2.5 text-sm sm:text-base text-ink-muted"),
      [],
      list.map(section.paragraphs, fn(para) {
        ui.p(ui.styled("leading-relaxed text-pretty"), [], [text(para)])
      }),
    ),
  ])
}
