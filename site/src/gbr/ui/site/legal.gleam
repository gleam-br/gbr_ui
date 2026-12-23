//// GBR: UI Site Legal — Paginas juridicas e aviso ANPD de cookies.

import gleam/list
import gleam/option.{type Option, None, Some}

import lustre/attribute as attr
import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/headless/button
import gbr/ui/layout/container
import gbr/ui/lustre as ui
import gbr/ui/site/action.{type SiteAction}
import gbr/ui/site/i18n.{type SiteLabels}
import gbr/ui/site/recipe
import gbr/ui/theme

/// Secao numerada de documento juridico/comercial.
pub type LegalSection {
  LegalSection(heading: String, paragraphs: List(String))
}

/// Aba de navegacao entre multiplos documentos da central juridica.
pub type LegalDocTab {
  LegalDocTab(label: String, href: String, active: Bool)
}

/// Configuracao pipeavel de pagina juridica (Termos, LGPD, Cookies, DPA, SLA).
pub opaque type LegalPage(msg) {
  LegalPage(
    title: String,
    updated_at: String,
    sections: List(LegalSection),
    labels: SiteLabels,
    notice: Option(String),
    tabs: List(LegalDocTab),
    back: Option(SiteAction(msg)),
  )
}

pub fn legal_page(
  title: String,
  updated_at: String,
  sections: List(LegalSection),
  labels: SiteLabels,
) -> LegalPage(msg) {
  LegalPage(
    title: title,
    updated_at: updated_at,
    sections: sections,
    labels: labels,
    notice: None,
    tabs: [],
    back: None,
  )
}

pub fn with_legal_notice(p: LegalPage(msg), notice: String) -> LegalPage(msg) {
  LegalPage(..p, notice: Some(notice))
}

pub fn with_legal_tabs(
  p: LegalPage(msg),
  tabs: List(LegalDocTab),
) -> LegalPage(msg) {
  LegalPage(..p, tabs: tabs)
}

pub fn with_legal_back(
  p: LegalPage(msg),
  back: SiteAction(msg),
) -> LegalPage(msg) {
  LegalPage(..p, back: Some(back))
}

pub fn view_legal(p: LegalPage(msg)) -> Element(msg) {
  let back_el = case p.back {
    None -> element.none()
    Some(act) ->
      ui.div(ui.styled("self-start"), [], [
        action.cta(act)
        |> action.variant(theme.VariantDefault)
        |> action.appearance(theme.AppearanceOutline)
        |> action.size(theme.SizeSm)
        |> action.view([]),
      ])
  }
  let tabs_el = render_legal_tabs(p.tabs, p.labels.legal_nav_aria)
  let notice_el = case p.notice {
    None -> element.none()
    Some(n) -> ui.aside(recipe.legal_notice_theme(), [], [text(n)])
  }
  let header_el =
    ui.div(ui.styled("flex flex-col gap-2 border-b border-border pb-6"), [], [
      ui.h1(ui.styled("text-3xl sm:text-4xl font-extrabold text-ink"), [], [
        text(p.title),
      ]),
      ui.time(ui.styled("text-xs text-ink-muted"), [], [text(p.updated_at)]),
    ])
  let inner =
    container.new()
    |> container.with_max_width(theme.SizeLg)
    |> container.with_recipe(ui.recipe_class(
      "px-4 sm:px-6 py-12 sm:py-16 flex flex-col gap-8",
    ))
    |> container.view([], [
      back_el,
      tabs_el,
      notice_el,
      header_el,
      ui.div(
        ui.styled("flex flex-col gap-8"),
        [],
        list.map(p.sections, prose_block),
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

/// Aviso transparente e dispensavel de cookies tecnicos e armazenamento local.
pub fn cookie_notice_bar(
  message: String,
  details_label: String,
  details_href: String,
  accept_label: String,
  on_accept: msg,
) -> Element(msg) {
  let row_cls =
    "flex flex-col sm:flex-row items-start sm:items-center "
    <> "justify-between gap-3"
  let msg_cls = "text-xs sm:text-sm text-ink-muted leading-relaxed"
  let actions =
    cookie_actions(details_label, details_href, accept_label, on_accept)
  ui.aside(
    recipe.cookie_bar_theme(),
    [
      attr.attribute("role", "region"),
      attr.attribute("aria-label", details_label),
    ],
    [
      ui.div(ui.styled(row_cls), [], [
        ui.p(ui.styled(msg_cls), [], [text(message)]),
        actions,
      ]),
    ],
  )
}

fn cookie_actions(
  details_label: String,
  details_href: String,
  accept_label: String,
  on_accept: msg,
) -> Element(msg) {
  let accept_btn =
    button.normal()
    |> button.with_theme(fn(_) {
      recipe.cta_button_theme(
        theme.VariantPrimary,
        theme.AppearanceFilled,
        theme.SizeSm,
        theme.StateIdle,
      )
    })
    |> button.view([event.on_click(on_accept)], [text(accept_label)])
  let link_cls =
    "text-xs font-semibold text-brand-ink hover:underline whitespace-nowrap"
  ui.div(ui.styled("flex items-center gap-3 shrink-0"), [], [
    ui.a(ui.styled(link_cls), [attr.href(details_href)], [text(details_label)]),
    accept_btn,
  ])
}

fn render_legal_tabs(
  tabs: List(LegalDocTab),
  aria_label: String,
) -> Element(msg) {
  case tabs {
    [] -> element.none()
    _ ->
      ui.nav(
        ui.styled("flex flex-wrap gap-2"),
        [attr.attribute("aria-label", aria_label)],
        list.map(tabs, fn(t) {
          let cls = case t.active {
            True ->
              "rounded-full px-3.5 py-1.5 text-xs font-semibold bg-brand-600 "
              <> "text-anchor-ink"
            False ->
              "rounded-full px-3.5 py-1.5 text-xs font-semibold bg-surface "
              <> "text-ink-muted border border-border hover:bg-surface-subtle"
          }
          ui.a(ui.styled(cls), [attr.href(t.href)], [text(t.label)])
        }),
      )
  }
}
