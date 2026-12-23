//// GBR: UI Site Layout — Shell vertical e bandas editoriais centralizadas.

import gleam/option.{type Option, None, Some}

import lustre/attribute as attr
import lustre/element.{type Element, text}

import gbr/ui/layout/container
import gbr/ui/layout/shell
import gbr/ui/lustre as ui
import gbr/ui/site/recipe.{type SectionTone, CanvasTone}
import gbr/ui/theme.{type UISize}

/// Ritmo vertical padronizado para bandas de secao.
pub type SectionSpacing {
  CompactBand
  StandardBand
  HeroBand
}

/// Configuracao pipeavel do shell raiz institucional (`min-h-dvh`).
pub opaque type PageShell(msg) {
  PageShell(
    skip_label: Option(String),
    top_bar: Element(msg),
    header: Element(msg),
    main_children: List(Element(msg)),
    footer: Element(msg),
    floating: List(Element(msg)),
  )
}

/// Cria o shell raiz institucional com landmarks semanticos HTML5.
pub fn page_shell(main_children: List(Element(msg))) -> PageShell(msg) {
  PageShell(
    skip_label: None,
    top_bar: element.none(),
    header: element.none(),
    main_children: main_children,
    footer: element.none(),
    floating: [],
  )
}

pub fn with_skip_link(s: PageShell(msg), label: String) -> PageShell(msg) {
  PageShell(..s, skip_label: Some(label))
}

pub fn with_top_bar(s: PageShell(msg), el: Element(msg)) -> PageShell(msg) {
  PageShell(..s, top_bar: el)
}

pub fn with_header(s: PageShell(msg), el: Element(msg)) -> PageShell(msg) {
  PageShell(..s, header: el)
}

pub fn with_footer(s: PageShell(msg), el: Element(msg)) -> PageShell(msg) {
  PageShell(..s, footer: el)
}

pub fn with_floating(
  s: PageShell(msg),
  els: List(Element(msg)),
) -> PageShell(msg) {
  PageShell(..s, floating: els)
}

/// Renderiza o shell institucional completo com `skip-link` e `<main>`.
pub fn view_shell(s: PageShell(msg)) -> Element(msg) {
  let skip_el = case s.skip_label {
    None -> element.none()
    Some(lbl) ->
      ui.a(
        ui.styled(
          "sr-only focus:not-sr-only focus:fixed focus:top-3 focus:left-3 "
          <> "focus:z-50 focus:rounded-btn focus:bg-anchor-900 "
          <> "focus:px-4 focus:py-2 focus:text-sm focus:font-semibold "
          <> "focus:text-anchor-ink focus:shadow-lg",
        ),
        [attr.href("#main-content")],
        [text(lbl)],
      )
  }
  let main_el =
    ui.main(
      ui.styled("flex-1 w-full focus:outline-none"),
      [attr.id("main-content"), attr.attribute("tabindex", "-1")],
      s.main_children,
    )
  shell.page_flow()
  |> shell.with_recipe(ui.recipe_class(
    "bg-canvas text-ink antialiased selection:bg-brand-500 "
    <> "selection:text-anchor-ink",
  ))
  |> shell.view([], [
    skip_el,
    s.top_bar,
    s.header,
    main_el,
    s.footer,
    element.fragment(s.floating),
  ])
}

/// Configuracao pipeavel de banda horizontal com ancora `id`.
pub opaque type Section {
  Section(
    id: String,
    tone: SectionTone,
    spacing: SectionSpacing,
    max_width: UISize,
    grid_bg: Bool,
  )
}

/// Cria uma banda de secao padrao (`CanvasTone`, `StandardBand`, `SizeXxl`).
pub fn section(id: String) -> Section {
  Section(
    id: id,
    tone: CanvasTone,
    spacing: StandardBand,
    max_width: theme.SizeXxl,
    grid_bg: False,
  )
}

pub fn with_tone(s: Section, tone: SectionTone) -> Section {
  Section(..s, tone: tone)
}

pub fn with_spacing(s: Section, spacing: SectionSpacing) -> Section {
  Section(..s, spacing: spacing)
}

pub fn with_max_width(s: Section, max_width: UISize) -> Section {
  Section(..s, max_width: max_width)
}

pub fn with_grid_bg(s: Section, enabled: Bool) -> Section {
  Section(..s, grid_bg: enabled)
}

/// Renderiza a banda de secao com container centralizado e fundo semantico.
pub fn view_section(s: Section, children: List(Element(msg))) -> Element(msg) {
  let id_attr = case s.id {
    "" -> attr.none()
    v -> attr.id(v)
  }
  let pad_cls = case s.spacing {
    CompactBand -> "px-4 sm:px-6 lg:px-8 py-10 sm:py-14"
    StandardBand -> "px-4 sm:px-6 lg:px-8 py-16 sm:py-24"
    HeroBand -> "px-4 sm:px-6 lg:px-8 pt-12 pb-16 sm:pt-20 sm:pb-24"
  }
  let inner =
    container.new()
    |> container.with_max_width(s.max_width)
    |> container.with_recipe(ui.recipe_class(pad_cls))
    |> container.view([], children)
  let base_theme = recipe.surface_band_theme(s.tone)
  let themed = case s.grid_bg {
    True -> theme.append_tokens(base_theme, [ui.Class("gbr-site-grid")])
    False -> base_theme
  }
  ui.section(themed, [id_attr], [inner])
}

/// Layout em 2 colunas responsivas dentro de uma secao.
pub fn split_band(left: Element(msg), right: Element(msg)) -> Element(msg) {
  ui.div(
    ui.styled("grid grid-cols-1 lg:grid-cols-2 gap-10 lg:gap-16 items-center"),
    [],
    [left, right],
  )
}
