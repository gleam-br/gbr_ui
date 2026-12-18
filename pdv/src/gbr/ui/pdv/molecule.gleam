//// GBR: UI PDV Molecules — Composicoes moleculares white-label para PDV.

import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute} as attr
import lustre/element.{type Element, text}

import gbr/ui/lustre as ui
import gbr/ui/lustre/alert
import gbr/ui/lustre/box
import gbr/ui/lustre/typo
import gbr/ui/pdv/recipe
import gbr/ui/theme.{type UIVariant}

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

/// Banner operacional conciso usando `gbr/ui/lustre/alert` v2.0.
pub fn alert_banner(
  variant: UIVariant,
  heading: String,
  actions: List(Element(msg)),
) -> Element(msg) {
  alert.new()
  |> alert.with_theme(fn(_) { recipe.banner_theme(variant) })
  |> alert.view([], [
    typo.new(typo.Strong(theme.SizeSm))
      |> typo.with_recipe(ui.recipe_class("font-semibold leading-snug"))
      |> typo.view_text(heading, []),
    ui.div(ui.styled("flex flex-wrap items-center gap-2"), [], actions),
  ])
}

/// Cabecalho de secao com titulo, subtitulo opcional e slot direito.
pub fn section_heading(
  heading: String,
  subtitle: Option(String),
  right: Element(msg),
) -> Element(msg) {
  let sub_el = case subtitle {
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
          |> typo.view_text(heading, []),
        sub_el,
      ]),
    ui.div(ui.styled("shrink-0"), [], [right]),
  ])
}

/// Cartao KPI com alinhamento tabular e subtitulo opcional.
pub fn kpi_tile(
  label: String,
  val: String,
  sub: Option(String),
  accent: UIVariant,
) -> Element(msg) {
  let val_cls = case accent {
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
  let sub_el = case sub {
    None -> element.none()
    Some(s) -> ui.span(ui.styled("text-xs text-ink-muted"), [], [text(s)])
  }
  card([attr.class("flex flex-col gap-1")], [
    ui.span(
      ui.styled("text-xs font-semibold uppercase tracking-wide text-ink-muted"),
      [],
      [text(label)],
    ),
    ui.span(ui.styled(val_cls), [], [text(val)]),
    sub_el,
  ])
}

/// Cartao de estado vazio acolhedor com icone, mensagem e acoes.
pub fn empty_card(
  icon_el: Element(msg),
  heading: String,
  body: String,
  actions: List(Element(msg)),
) -> Element(msg) {
  card(
    [
      attr.class(
        "flex flex-col items-center justify-center gap-3 py-8 text-center",
      ),
    ],
    [
      ui.div(
        ui.styled(
          "flex size-12 items-center justify-center rounded-2xl "
          <> "bg-surface-subtle text-brand-600",
        ),
        [],
        [icon_el],
      ),
      ui.h3(ui.styled("text-base font-bold text-ink"), [], [text(heading)]),
      ui.p(ui.styled("max-w-md text-sm text-ink-muted"), [], [text(body)]),
      ui.div(
        ui.styled("flex flex-wrap items-center justify-center gap-2 pt-1"),
        [],
        actions,
      ),
    ],
  )
}
