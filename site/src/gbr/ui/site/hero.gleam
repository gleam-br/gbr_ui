//// GBR: UI Site Hero — Blocos principais de proposta de valor e conversao.

import gleam/list
import gleam/option.{type Option, None, Some}

import lustre/element.{type Element, text}

import gbr/ui/layout/container
import gbr/ui/lustre as ui
import gbr/ui/site/action.{type SiteAction}
import gbr/ui/site/icons
import gbr/ui/site/recipe
import gbr/ui/theme

/// Layout do Hero institucional.
pub type HeroLayout {
  CenteredLayout
  SplitLayout(preview: Element(Never))
}

/// Configuracao pipeavel do bloco Hero.
pub opaque type Hero(msg) {
  Hero(
    eyebrow: Option(String),
    heading_prefix: String,
    heading_highlight: String,
    subtitle: String,
    primary_action: Option(SiteAction(msg)),
    secondary_action: Option(SiteAction(msg)),
    trust_items: List(String),
    visual: Element(msg),
    is_split: Bool,
    ambient_mesh: Bool,
  )
}

/// Placeholder opaco usado internamente pelo construtor tipado.
pub type Never

/// Cria um Hero centralizado de alta conversao.
pub fn centered(
  heading_prefix: String,
  heading_highlight: String,
  subtitle: String,
) -> Hero(msg) {
  Hero(
    eyebrow: None,
    heading_prefix: heading_prefix,
    heading_highlight: heading_highlight,
    subtitle: subtitle,
    primary_action: None,
    secondary_action: None,
    trust_items: [],
    visual: element.none(),
    is_split: False,
    ambient_mesh: True,
  )
}

/// Cria um Hero em 2 colunas (copy a esquerda, preview interativo a direita).
pub fn split(
  heading_prefix: String,
  heading_highlight: String,
  subtitle: String,
  preview_slot: Element(msg),
) -> Hero(msg) {
  Hero(
    eyebrow: None,
    heading_prefix: heading_prefix,
    heading_highlight: heading_highlight,
    subtitle: subtitle,
    primary_action: None,
    secondary_action: None,
    trust_items: [],
    visual: preview_slot,
    is_split: True,
    ambient_mesh: True,
  )
}

pub fn with_eyebrow(h: Hero(msg), eyebrow: String) -> Hero(msg) {
  Hero(..h, eyebrow: Some(eyebrow))
}

pub fn with_actions(
  h: Hero(msg),
  primary: SiteAction(msg),
  secondary: Option(SiteAction(msg)),
) -> Hero(msg) {
  Hero(..h, primary_action: Some(primary), secondary_action: secondary)
}

pub fn with_trust_items(h: Hero(msg), items: List(String)) -> Hero(msg) {
  Hero(..h, trust_items: items)
}

pub fn with_visual(h: Hero(msg), visual: Element(msg)) -> Hero(msg) {
  Hero(..h, visual: visual)
}

pub fn with_ambient_mesh(h: Hero(msg), enabled: Bool) -> Hero(msg) {
  Hero(..h, ambient_mesh: enabled)
}

/// Renderiza o Hero configurado (`centered` ou `split`).
pub fn view_hero(h: Hero(msg)) -> Element(msg) {
  let mesh_cls = case h.ambient_mesh {
    True -> " gbr-site-mesh"
    False -> ""
  }
  let inner = case h.is_split {
    True -> render_split(h)
    False -> render_centered(h)
  }
  ui.section(
    ui.styled("relative w-full bg-canvas text-ink overflow-hidden" <> mesh_cls),
    [],
    [inner],
  )
}

/// Micro-garantias abaixo dos CTAs (ex.: "Sem fidelidade • Offline-First").
pub fn trust_strip(items: List(String)) -> Element(msg) {
  case items {
    [] -> element.none()
    _ ->
      ui.ul(
        ui.styled(
          "flex flex-wrap items-center gap-x-5 gap-y-2 "
          <> "text-xs sm:text-sm text-ink-muted pt-1",
        ),
        [],
        list.map(items, fn(item) {
          ui.li(ui.styled("inline-flex items-center gap-1.5"), [], [
            ui.span(ui.styled("text-action-ink"), [], [
              icons.check_included(15),
            ]),
            text(item),
          ])
        }),
      )
  }
}

fn render_centered(h: Hero(msg)) -> Element(msg) {
  let actions_el = render_actions(h.primary_action, h.secondary_action, True)
  let eyebrow_el = render_eyebrow(h.eyebrow)
  let trust_el =
    ui.div(ui.styled("flex justify-center"), [], [trust_strip(h.trust_items)])
  container.new()
  |> container.with_max_width(theme.SizeXl)
  |> container.with_recipe(ui.recipe_class(
    "px-4 sm:px-6 lg:px-8 pt-14 pb-18 sm:pt-24 sm:pb-24 text-center "
    <> "flex flex-col items-center gap-6",
  ))
  |> container.view([], [
    eyebrow_el,
    render_heading(h.heading_prefix, h.heading_highlight, True),
    ui.p(
      ui.styled(
        "text-base sm:text-xl text-ink-muted text-pretty leading-relaxed "
        <> "max-w-2xl",
      ),
      [],
      [text(h.subtitle)],
    ),
    actions_el,
    trust_el,
    h.visual,
  ])
}

fn render_split(h: Hero(msg)) -> Element(msg) {
  let copy =
    ui.div(ui.styled("flex flex-col items-start gap-5"), [], [
      render_eyebrow(h.eyebrow),
      render_heading(h.heading_prefix, h.heading_highlight, False),
      ui.p(
        ui.styled(
          "text-base sm:text-lg text-ink-muted leading-relaxed text-pretty "
          <> "max-w-xl",
        ),
        [],
        [text(h.subtitle)],
      ),
      render_actions(h.primary_action, h.secondary_action, False),
      trust_strip(h.trust_items),
    ])
  container.new()
  |> container.with_max_width(theme.SizeXxl)
  |> container.with_recipe(ui.recipe_class(
    "px-4 sm:px-6 lg:px-8 py-12 sm:py-20 grid grid-cols-1 lg:grid-cols-12 "
    <> "gap-10 lg:gap-12 items-center",
  ))
  |> container.view([], [
    ui.div(ui.styled("lg:col-span-6"), [], [copy]),
    ui.div(ui.styled("lg:col-span-6 w-full"), [], [h.visual]),
  ])
}

fn render_eyebrow(eyebrow: Option(String)) -> Element(msg) {
  case eyebrow {
    None -> element.none()
    Some(lbl) ->
      ui.span(recipe.badge_theme(theme.VariantSecondary), [], [text(lbl)])
  }
}

fn render_heading(
  prefix: String,
  highlight: String,
  is_centered: Bool,
) -> Element(msg) {
  let size_cls = case is_centered {
    True -> "text-4xl sm:text-6xl"
    False -> "text-4xl sm:text-5xl xl:text-[3.4rem]"
  }
  ui.h1(
    ui.styled(
      size_cls
      <> " font-extrabold tracking-tight text-ink text-balance leading-[1.08]",
    ),
    [],
    [
      text(prefix),
      ui.span(ui.styled("gbr-gradient-text"), [], [text(highlight)]),
    ],
  )
}

fn render_actions(
  primary: Option(SiteAction(msg)),
  secondary: Option(SiteAction(msg)),
  is_centered: Bool,
) -> Element(msg) {
  let justify = case is_centered {
    True -> "justify-center"
    False -> "justify-start"
  }
  let p_el = case primary {
    None -> element.none()
    Some(act) ->
      action.cta(act)
      |> action.variant(theme.VariantPrimary)
      |> action.appearance(theme.AppearanceFilled)
      |> action.size(theme.SizeLg)
      |> action.trailing_icon(icons.arrow_cta(18))
      |> action.view([])
  }
  let s_el = case secondary {
    None -> element.none()
    Some(act) ->
      action.cta(act)
      |> action.variant(theme.VariantDefault)
      |> action.appearance(theme.AppearanceOutline)
      |> action.size(theme.SizeLg)
      |> action.view([])
  }
  ui.div(ui.styled("flex flex-wrap items-center gap-3 pt-1 " <> justify), [], [
    p_el,
    s_el,
  ])
}
