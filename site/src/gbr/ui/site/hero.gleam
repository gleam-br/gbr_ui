//// GBR: UI Site Hero — Blocos principais de proposta de valor e conversao.

import gleam/list
import gleam/option

import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/headless/button
import gbr/ui/layout/container
import gbr/ui/lustre as ui
import gbr/ui/site/icons
import gbr/ui/site/recipe
import gbr/ui/theme

/// Acao CTA do hero (link ou gatilho de mensagem).
pub type HeroAction(msg) {
  ActionLink(label: String, href: String, primary: Bool)
  ActionMsg(label: String, on_click: msg, primary: Bool)
}

/// Hero centralizado de alta conversao.
pub fn hero_centered(
  eyebrow: String,
  heading_prefix: String,
  heading_highlight: String,
  subtitle: String,
  actions: List(HeroAction(msg)),
  trust_items: List(String),
  visual_slot: Element(msg),
) -> Element(msg) {
  let heading = render_centered_heading(heading_prefix, heading_highlight)
  let inner =
    container.new()
    |> container.with_max_width(theme.SizeXl)
    |> container.with_recipe(ui.recipe_class(
      "px-4 sm:px-6 lg:px-8 pt-16 pb-20 sm:pt-24 sm:pb-28 text-center "
      <> "flex flex-col items-center gap-6",
    ))
    |> container.view([], [
      ui.span(recipe.badge_theme(theme.VariantSecondary), [], [text(eyebrow)]),
      heading,
      ui.p(
        ui.styled(
          "text-base sm:text-xl text-ink-muted text-pretty leading-relaxed "
          <> "max-w-2xl",
        ),
        [],
        [text(subtitle)],
      ),
      ui.div(
        ui.styled("flex flex-wrap items-center justify-center gap-3 pt-2"),
        [],
        list.map(actions, render_action),
      ),
      trust_strip(trust_items),
      visual_slot,
    ])
  let section_cls = "w-full bg-canvas text-ink overflow-hidden"
  ui.section(ui.styled(section_cls), [], [inner])
}

/// Hero em 2 colunas (copy + acoes a esquerda, preview interativo a direita).
pub fn hero_split(
  eyebrow: String,
  heading: String,
  subtitle: String,
  actions: List(HeroAction(msg)),
  trust_items: List(String),
  preview_slot: Element(msg),
) -> Element(msg) {
  let copy =
    ui.div(ui.styled("flex flex-col items-start gap-5"), [], [
      ui.span(recipe.badge_theme(theme.VariantSecondary), [], [text(eyebrow)]),
      ui.h1(
        ui.styled(
          "text-4xl sm:text-5xl font-extrabold tracking-tight text-ink "
          <> "text-balance leading-tight",
        ),
        [],
        [text(heading)],
      ),
      ui.p(
        ui.styled("text-base sm:text-lg text-ink-muted leading-relaxed"),
        [],
        [text(subtitle)],
      ),
      ui.div(
        ui.styled("flex flex-wrap items-center gap-3 pt-1"),
        [],
        list.map(actions, render_action),
      ),
      trust_strip(trust_items),
    ])

  let inner =
    container.new()
    |> container.with_max_width(theme.SizeXxl)
    |> container.with_recipe(ui.recipe_class(
      "px-4 sm:px-6 lg:px-8 py-14 sm:py-24 grid grid-cols-1 lg:grid-cols-2 "
      <> "gap-12 items-center",
    ))
    |> container.view([], [copy, preview_slot])

  ui.section(ui.styled("w-full bg-canvas text-ink"), [], [inner])
}

/// Micro-garantias abaixo dos CTAs (ex.: "Sem fidelidade • Offline-First").
pub fn trust_strip(items: List(String)) -> Element(msg) {
  case items {
    [] -> element.none()
    _ ->
      ui.ul(
        ui.styled(
          "flex flex-wrap items-center justify-center gap-x-5 gap-y-2 "
          <> "text-xs sm:text-sm text-ink-muted pt-1",
        ),
        [],
        list.map(items, fn(item) {
          ui.li(ui.styled("inline-flex items-center gap-1.5"), [], [
            icons.check_included(15),
            text(item),
          ])
        }),
      )
  }
}

fn render_centered_heading(prefix: String, highlight: String) -> Element(msg) {
  let cls =
    "text-4xl sm:text-5xl lg:text-6xl font-extrabold tracking-tight "
    <> "text-ink text-balance leading-tight max-w-4xl"
  ui.h1(ui.styled(cls), [], [
    text(prefix),
    ui.span(ui.styled("gbr-gradient-text"), [], [text(highlight)]),
  ])
}

fn render_action(action: HeroAction(msg)) -> Element(msg) {
  let #(variant, appearance) = case action.primary {
    True -> #(theme.VariantPrimary, theme.AppearanceFilled)
    False -> #(theme.VariantDefault, theme.AppearanceOutline)
  }
  let btn_theme =
    recipe.cta_button_theme(variant, appearance, theme.SizeLg, theme.StateIdle)
  case action {
    ActionLink(label:, href:, ..) ->
      button.link(href, option.None)
      |> button.with_theme(fn(_) { btn_theme })
      |> button.view([], [text(label)])
    ActionMsg(label:, on_click:, ..) ->
      button.normal()
      |> button.with_theme(fn(_) { btn_theme })
      |> button.view([event.on_click(on_click)], [text(label)])
  }
}
