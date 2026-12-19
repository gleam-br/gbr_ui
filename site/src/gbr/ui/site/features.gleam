//// GBR: UI Site Features — Grade de recursos, Bento Grid e timeline.

import gleam/int
import gleam/list

import lustre/element.{type Element, text}

import gbr/ui/lustre as ui
import gbr/ui/site/recipe
import gbr/ui/theme

/// Item de recurso padrao.
pub type FeatureItem(msg) {
  FeatureItem(icon: Element(msg), title: String, description: String)
}

/// Item de Bento Grid com destaque e `wide` opcional.
pub type BentoItem(msg) {
  BentoItem(
    icon: Element(msg),
    title: String,
    description: String,
    highlighted: Bool,
    wide: Bool,
  )
}

/// Etapa numerada de implantacao/onboarding.
pub type StepItem {
  StepItem(number: Int, title: String, description: String)
}

/// Cabecalho editorial centralizado de secao.
pub fn section_intro(
  eyebrow: String,
  heading: String,
  subtitle: String,
) -> Element(msg) {
  let wrap_cls =
    "flex flex-col items-center text-center gap-3 max-w-2xl mx-auto mb-12"
  ui.div(ui.styled(wrap_cls), [], [
    ui.span(recipe.badge_theme(theme.VariantSecondary), [], [text(eyebrow)]),
    ui.h2(
      ui.styled(
        "text-3xl sm:text-4xl font-extrabold tracking-tight text-ink "
        <> "text-balance",
      ),
      [],
      [text(heading)],
    ),
    ui.p(ui.styled("text-base sm:text-lg text-ink-muted text-pretty"), [], [
      text(subtitle),
    ]),
  ])
}

/// Grade simetrica 3 colunas de diferenciais.
pub fn feature_grid(items: List(FeatureItem(msg))) -> Element(msg) {
  ui.div(
    ui.styled("grid grid-cols-1 md:grid-cols-3 gap-6"),
    [],
    list.map(items, fn(item) {
      ui.article(recipe.bento_card_theme(False), [], [
        ui.div(
          ui.styled(
            "flex size-11 items-center justify-center rounded-btn "
            <> "bg-brand-50 text-brand-ink border border-brand-200",
          ),
          [],
          [item.icon],
        ),
        ui.h3(ui.styled("text-lg font-bold text-ink"), [], [text(item.title)]),
        ui.p(ui.styled("text-sm text-ink-muted leading-relaxed"), [], [
          text(item.description),
        ]),
      ])
    }),
  )
}

/// Bento Grid assimetrico de recursos.
pub fn bento_grid(items: List(BentoItem(msg))) -> Element(msg) {
  ui.div(
    ui.styled("grid grid-cols-1 md:grid-cols-3 gap-5"),
    [],
    list.map(items, fn(item) {
      let base = recipe.bento_card_theme(item.highlighted)
      let themed = case item.wide {
        True -> theme.append_tokens(base, [ui.Class("md:col-span-2")])
        False -> base
      }
      ui.article(themed, [], [
        ui.div(
          ui.styled(
            "flex size-10 items-center justify-center rounded-btn "
            <> "bg-action-50 text-action-ink border border-action-200",
          ),
          [],
          [item.icon],
        ),
        ui.h3(ui.styled("text-lg font-bold text-ink"), [], [text(item.title)]),
        ui.p(ui.styled("text-sm text-ink-muted leading-relaxed"), [], [
          text(item.description),
        ]),
      ])
    }),
  )
}

/// Timeline horizontal de etapas de implantacao (ex.: "No ar em 24h").
pub fn step_timeline(steps: List(StepItem)) -> Element(msg) {
  ui.ol(
    ui.styled("grid grid-cols-1 md:grid-cols-3 gap-6"),
    [],
    list.map(steps, fn(step) {
      ui.li(recipe.bento_card_theme(False), [], [
        ui.span(
          ui.styled(
            "inline-flex size-9 items-center justify-center rounded-full "
            <> "bg-action-700 text-anchor-ink text-sm font-black tabular-nums",
          ),
          [],
          [text(int.to_string(step.number))],
        ),
        ui.h3(ui.styled("text-lg font-bold text-ink"), [], [text(step.title)]),
        ui.p(ui.styled("text-sm text-ink-muted leading-relaxed"), [], [
          text(step.description),
        ]),
      ])
    }),
  )
}
