//// GBR: UI PDV Feedback — Superficies, badges, alertas, KPIs e vazio.

import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute} as attr
import lustre/element.{type Element, text}

import gbr/ui/data/alert
import gbr/ui/data/badge as core_badge
import gbr/ui/data/indicator as core_indicator
import gbr/ui/layout/box
import gbr/ui/lustre as ui
import gbr/ui/media/typo
import gbr/ui/pdv/recipe
import gbr/ui/pdv/status.{type StatusTone}
import gbr/ui/theme.{type UIAppearance, type UIVariant}

/// Cartao de superficie padrao (borda sutil + padding).
pub fn card(
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  ui.section(recipe.surface_theme(False, True), attrs, children)
}

/// Cartao sem padding interno (ideal para tabelas e listas).
pub fn surface_flush(
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  ui.section(recipe.surface_theme(False, False), attrs, children)
}

/// Etiqueta semantica (`badge`) tabular.
pub fn badge(
  variant: UIVariant,
  appearance: UIAppearance,
  label: String,
) -> Element(msg) {
  core_badge.new()
  |> core_badge.with_theme(fn(_) { recipe.badge_theme(variant, appearance) })
  |> core_badge.view([], [text(label)])
}

/// Ponto indicador de status operacional sobre `--gbr-status-*`.
pub fn status_dot(tone: StatusTone, pulse: Bool) -> Element(msg) {
  core_indicator.new()
  |> core_indicator.with_theme(fn(_) { recipe.status_dot_theme(tone, pulse) })
  |> core_indicator.view([])
}

/// Banner operacional conciso usando `gbr/ui/data/alert`.
pub fn alert_banner(
  variant: UIVariant,
  heading_text: String,
  actions: List(Element(msg)),
) -> Element(msg) {
  alert.new()
  |> alert.with_theme(fn(_) { recipe.banner_theme(variant) })
  |> alert.view([], [
    typo.new(typo.Strong(theme.SizeSm))
      |> typo.with_recipe(ui.recipe_class("font-semibold leading-snug"))
      |> typo.view_text(heading_text, []),
    ui.div(ui.styled("flex flex-wrap items-center gap-2"), [], actions),
  ])
}

/// Cabecalho de secao pipeavel com subtitulo e slot direito opcionais.
pub opaque type SectionHeading(msg) {
  SectionHeading(title: String, subtitle: Option(String), right: Element(msg))
}

pub fn heading(title: String) -> SectionHeading(msg) {
  SectionHeading(title: title, subtitle: None, right: element.none())
}

pub fn with_heading_subtitle(
  h: SectionHeading(msg),
  sub: String,
) -> SectionHeading(msg) {
  SectionHeading(..h, subtitle: Some(sub))
}

pub fn with_heading_right(
  h: SectionHeading(msg),
  right: Element(msg),
) -> SectionHeading(msg) {
  SectionHeading(..h, right: right)
}

pub fn view_heading(h: SectionHeading(msg)) -> Element(msg) {
  let sub_el = case h.subtitle {
    None -> element.none()
    Some(sub) ->
      typo.new(typo.Small)
      |> typo.with_recipe(ui.recipe_class("text-xs text-ink-muted block"))
      |> typo.view_text(sub, [])
  }
  ui.div(ui.styled("flex items-start justify-between gap-3"), [], [
    box.new()
      |> box.view([attr.class("min-w-0 flex-1")], [
        typo.new(typo.H2)
          |> typo.with_recipe(ui.recipe_class(
            "text-base font-bold text-ink tracking-tight",
          ))
          |> typo.view_text(h.title, []),
        sub_el,
      ]),
    ui.div(ui.styled("shrink-0"), [], [h.right]),
  ])
}

/// Cartao KPI pipeavel com alinhamento tabular.
pub opaque type KpiTile {
  KpiTile(label: String, val: String, sub: Option(String), accent: UIVariant)
}

pub fn kpi(label: String, val: String) -> KpiTile {
  KpiTile(label: label, val: val, sub: None, accent: theme.VariantDefault)
}

pub fn with_kpi_subtitle(k: KpiTile, sub: String) -> KpiTile {
  KpiTile(..k, sub: Some(sub))
}

pub fn with_kpi_accent(k: KpiTile, accent: UIVariant) -> KpiTile {
  KpiTile(..k, accent: accent)
}

pub fn view_kpi(k: KpiTile) -> Element(msg) {
  let val_cls = case k.accent {
    theme.VariantPrimary | theme.VariantSuccess ->
      "text-xl sm:text-2xl font-extrabold text-action-ink tabular-nums"
    theme.VariantSecondary ->
      "text-xl sm:text-2xl font-extrabold text-brand-ink tabular-nums"
    theme.VariantWarning ->
      "text-xl sm:text-2xl font-extrabold text-warn-ink tabular-nums"
    theme.VariantError ->
      "text-xl sm:text-2xl font-extrabold text-danger-ink tabular-nums"
    _ -> "text-xl sm:text-2xl font-extrabold text-ink tabular-nums"
  }
  let sub_el = case k.sub {
    None -> element.none()
    Some(s) -> ui.span(ui.styled("text-xs text-ink-muted"), [], [text(s)])
  }
  card([attr.class("flex flex-col gap-1")], [
    ui.span(
      ui.styled("text-xs font-semibold uppercase tracking-wide text-ink-muted"),
      [],
      [text(k.label)],
    ),
    ui.span(ui.styled(val_cls), [], [text(k.val)]),
    sub_el,
  ])
}

/// Cartao de estado vazio pipeavel.
pub opaque type EmptyState(msg) {
  EmptyState(
    icon: Element(msg),
    title: String,
    body: String,
    actions: List(Element(msg)),
  )
}

pub fn empty(
  icon: Element(msg),
  title: String,
  body: String,
) -> EmptyState(msg) {
  EmptyState(icon: icon, title: title, body: body, actions: [])
}

pub fn with_empty_actions(
  e: EmptyState(msg),
  actions: List(Element(msg)),
) -> EmptyState(msg) {
  EmptyState(..e, actions: actions)
}

pub fn view_empty(e: EmptyState(msg)) -> Element(msg) {
  let cls = "flex flex-col items-center justify-center gap-3 py-8 text-center"
  card([attr.class(cls)], [
    ui.div(
      ui.styled(
        "flex size-12 items-center justify-center rounded-2xl "
        <> "bg-surface-subtle text-brand-600",
      ),
      [],
      [e.icon],
    ),
    ui.h3(ui.styled("text-base font-bold text-ink"), [], [text(e.title)]),
    ui.p(ui.styled("max-w-md text-sm text-ink-muted"), [], [text(e.body)]),
    ui.div(
      ui.styled("flex flex-wrap items-center justify-center gap-2 pt-1"),
      [],
      e.actions,
    ),
  ])
}
