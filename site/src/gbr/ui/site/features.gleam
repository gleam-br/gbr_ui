//// GBR: UI Site Features — Intro, Bento Grid, contraste e timeline.

import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}

import lustre/element.{type Element, text}

import gbr/ui/lustre as ui
import gbr/ui/site/icons
import gbr/ui/site/recipe
import gbr/ui/theme

/// Configuracao pipeavel do cabecalho editorial de secao.
pub opaque type SectionIntro {
  SectionIntro(
    eyebrow: Option(String),
    heading: String,
    subtitle: Option(String),
    align_start: Bool,
  )
}

pub fn section_intro(heading: String) -> SectionIntro {
  SectionIntro(eyebrow: None, heading:, subtitle: None, align_start: False)
}

pub fn with_intro_eyebrow(i: SectionIntro, eyebrow: String) -> SectionIntro {
  SectionIntro(..i, eyebrow: Some(eyebrow))
}

pub fn with_intro_subtitle(i: SectionIntro, subtitle: String) -> SectionIntro {
  SectionIntro(..i, subtitle: Some(subtitle))
}

pub fn with_intro_align_start(i: SectionIntro, start: Bool) -> SectionIntro {
  SectionIntro(..i, align_start: start)
}

pub fn view_intro(i: SectionIntro) -> Element(msg) {
  let align_cls = case i.align_start {
    True -> "items-start text-left max-w-2xl mb-10"
    False -> "items-center text-center max-w-2xl mx-auto mb-12"
  }
  let eyebrow_el = case i.eyebrow {
    None -> element.none()
    Some(e) ->
      ui.span(recipe.badge_theme(theme.VariantSecondary), [], [text(e)])
  }
  let sub_el = case i.subtitle {
    None -> element.none()
    Some(s) ->
      ui.p(ui.styled("text-base sm:text-lg text-ink-muted text-pretty"), [], [
        text(s),
      ])
  }
  ui.div(ui.styled("flex flex-col gap-3 " <> align_cls), [], [
    eyebrow_el,
    ui.h2(
      ui.styled(
        "text-3xl sm:text-4xl font-extrabold tracking-tight text-ink "
        <> "text-balance",
      ),
      [],
      [text(i.heading)],
    ),
    sub_el,
  ])
}

/// Item de recurso padrao.
pub type FeatureItem(msg) {
  FeatureItem(icon: Element(msg), title: String, description: String)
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

/// Item pipeavel de Bento Grid com tag, destaque, `wide` e footer opcionais.
pub opaque type BentoItem(msg) {
  BentoItem(
    icon: Element(msg),
    title: String,
    description: String,
    tag: Option(String),
    highlighted: Bool,
    wide: Bool,
    footer: Option(Element(msg)),
  )
}

pub fn bento_item(
  icon: Element(msg),
  title: String,
  description: String,
) -> BentoItem(msg) {
  BentoItem(
    icon: icon,
    title: title,
    description: description,
    tag: None,
    highlighted: False,
    wide: False,
    footer: None,
  )
}

pub fn with_bento_tag(b: BentoItem(msg), tag: String) -> BentoItem(msg) {
  BentoItem(..b, tag: Some(tag))
}

pub fn with_bento_highlighted(b: BentoItem(msg), hi: Bool) -> BentoItem(msg) {
  BentoItem(..b, highlighted: hi)
}

pub fn with_bento_wide(b: BentoItem(msg), wide: Bool) -> BentoItem(msg) {
  BentoItem(..b, wide: wide)
}

pub fn with_bento_footer(
  b: BentoItem(msg),
  footer: Element(msg),
) -> BentoItem(msg) {
  BentoItem(..b, footer: Some(footer))
}

/// Bento Grid assimetrico de recursos.
pub fn bento_grid(items: List(BentoItem(msg))) -> Element(msg) {
  ui.div(
    ui.styled("grid grid-cols-1 md:grid-cols-3 gap-5"),
    [],
    list.map(items, render_bento_item),
  )
}

/// Coluna do comparativo Antes vs. Depois (`contrast_grid`).
pub type ContrastColumn {
  ContrastColumn(
    badge: String,
    title: String,
    subtitle: String,
    items: List(String),
  )
}

/// Comparativo lado a lado (problema legado vs. solucao proposta).
pub fn contrast_grid(
  before: ContrastColumn,
  after: ContrastColumn,
) -> Element(msg) {
  ui.div(ui.styled("grid grid-cols-1 lg:grid-cols-2 gap-6 items-stretch"), [], [
    render_contrast_column(before, False),
    render_contrast_column(after, True),
  ])
}

/// Etapa numerada de implantacao/onboarding.
pub type StepItem {
  StepItem(number: Int, badge: String, title: String, description: String)
}

/// Timeline horizontal de etapas de implantacao.
pub fn step_timeline(steps: List(StepItem)) -> Element(msg) {
  ui.ol(
    ui.styled("grid grid-cols-1 md:grid-cols-3 gap-6"),
    [],
    list.map(steps, render_step_item),
  )
}

fn render_bento_item(item: BentoItem(msg)) -> Element(msg) {
  let base = recipe.bento_card_theme(item.highlighted)
  let themed = case item.wide {
    True -> theme.append_tokens(base, [ui.Class("md:col-span-2")])
    False -> base
  }
  let tag_el = case item.tag {
    None -> element.none()
    Some(t) -> ui.span(recipe.badge_theme(theme.VariantDefault), [], [text(t)])
  }
  let top_row =
    ui.div(ui.styled("flex items-center justify-between gap-3"), [], [
      ui.div(
        ui.styled(
          "flex size-10 items-center justify-center rounded-btn "
          <> "bg-action-50 text-action-ink border border-action-200",
        ),
        [],
        [item.icon],
      ),
      tag_el,
    ])
  let foot_el = case item.footer {
    None -> element.none()
    Some(f) -> ui.div(ui.styled("pt-2 mt-auto"), [], [f])
  }
  ui.article(themed, [], [
    top_row,
    ui.h3(ui.styled("text-lg font-bold text-ink"), [], [text(item.title)]),
    ui.p(ui.styled("text-sm text-ink-muted leading-relaxed"), [], [
      text(item.description),
    ]),
    foot_el,
  ])
}

fn render_contrast_column(col: ContrastColumn, positive: Bool) -> Element(msg) {
  let #(badge_var, icon_cls, icon_el) = case positive {
    True -> #(
      theme.VariantPrimary,
      "text-action-ink shrink-0 mt-0.5",
      icons.check_included(18),
    )
    False -> #(
      theme.VariantError,
      "text-danger-ink shrink-0 mt-0.5",
      icons.alert(18),
    )
  }
  let rows =
    ui.ul(
      ui.styled("flex flex-col gap-3 pt-1"),
      [],
      list.map(col.items, fn(item) {
        ui.li(ui.styled("flex items-start gap-2.5 text-sm text-ink"), [], [
          ui.span(ui.styled(icon_cls), [], [icon_el]),
          ui.span(ui.styled("leading-relaxed"), [], [text(item)]),
        ])
      }),
    )
  ui.article(recipe.contrast_card_theme(positive), [], [
    ui.div(ui.styled("self-start"), [], [
      ui.span(recipe.badge_theme(badge_var), [], [text(col.badge)]),
    ]),
    ui.h3(ui.styled("text-2xl font-extrabold text-ink"), [], [text(col.title)]),
    ui.p(ui.styled("text-sm text-ink-muted leading-relaxed"), [], [
      text(col.subtitle),
    ]),
    rows,
  ])
}

fn render_step_item(step: StepItem) -> Element(msg) {
  let badge_el = case step.badge {
    "" -> element.none()
    b -> ui.span(recipe.badge_theme(theme.VariantPrimary), [], [text(b)])
  }
  ui.li(recipe.bento_card_theme(False), [], [
    ui.div(ui.styled("flex items-center justify-between gap-2"), [], [
      ui.span(
        ui.styled(
          "inline-flex size-9 items-center justify-center rounded-full "
          <> "bg-action-700 text-anchor-ink text-sm font-black tabular-nums",
        ),
        [],
        [text(int.to_string(step.number))],
      ),
      badge_el,
    ]),
    ui.h3(ui.styled("text-lg font-bold text-ink"), [], [text(step.title)]),
    ui.p(ui.styled("text-sm text-ink-muted leading-relaxed"), [], [
      text(step.description),
    ]),
  ])
}
