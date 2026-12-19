//// GBR: UI Site Navigation — Barra de rede, navbar, drawer mobile e footer.

import gleam/list

import lustre/attribute as attr
import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/headless/drawer
import gbr/ui/layout/container
import gbr/ui/lustre as ui
import gbr/ui/site/recipe
import gbr/ui/theme

/// Link de navegacao institucional.
pub type NavLink {
  NavLink(label: String, href: String, external: Bool)
}

/// Coluna de links no rodape.
pub type FooterColumn {
  FooterColumn(title: String, links: List(NavLink))
}

/// Barra superior fina de rede/holding ou campanha.
pub fn announcement_bar(label: String, links: List(NavLink)) -> Element(msg) {
  let inner =
    container.new()
    |> container.with_max_width(theme.SizeXxl)
    |> container.with_recipe(ui.recipe_class(
      "px-4 sm:px-6 lg:px-8 flex flex-wrap items-center justify-between gap-2",
    ))
    |> container.view([], [
      ui.span(ui.styled("hidden sm:inline font-mono"), [], [text(label)]),
      ui.div(
        ui.styled("flex flex-wrap items-center gap-4"),
        [],
        list.map(links, render_tiny_link),
      ),
    ])

  ui.div(recipe.announcement_theme(), [], [inner])
}

/// Cabecalho sticky responsivo com marca, links desktop e acoes a direita.
pub fn navbar(
  brand: Element(msg),
  links: List(NavLink),
  right_actions: List(Element(msg)),
) -> Element(msg) {
  let nav_el =
    ui.nav(
      ui.styled("hidden md:flex items-center gap-6"),
      [attr.attribute("aria-label", "Navegacao do site")],
      list.map(links, render_nav_link),
    )
  let inner =
    container.new()
    |> container.with_max_width(theme.SizeXxl)
    |> container.with_recipe(ui.recipe_class(
      "px-4 sm:px-6 lg:px-8 h-16 flex items-center justify-between gap-4",
    ))
    |> container.view([], [
      brand,
      nav_el,
      ui.div(ui.styled("flex items-center gap-2"), [], right_actions),
    ])

  ui.header(recipe.navbar_theme(), [], [inner])
}

/// Menu mobile acessivel sobre `gbr/ui/headless/drawer`.
pub fn mobile_nav_drawer(
  open: Bool,
  links: List(NavLink),
  close_el: Element(msg),
  on_link_click: fn(NavLink) -> msg,
) -> Element(msg) {
  drawer.new(drawer.Right)
  |> drawer.with_open(open)
  |> drawer.with_backdrop_theme(fn(_) {
    ui.styled("fixed inset-0 z-50 bg-anchor-950/60 backdrop-blur-xs")
  })
  |> drawer.with_panel_theme(fn(_) {
    ui.styled("max-w-xs bg-surface text-ink border-l border-border p-6 gap-4")
  })
  |> drawer.view([attr.attribute("aria-label", "Menu mobile")], [
    ui.div(ui.styled("flex justify-end"), [], [close_el]),
    ui.nav(
      ui.styled("flex flex-col gap-3"),
      [],
      list.map(links, fn(link) {
        ui.a(
          ui.styled("text-base font-semibold text-ink hover:text-brand-600"),
          [attr.href(link.href), event.on_click(on_link_click(link))],
          [text(link.label)],
        )
      }),
    ),
  ])
}

/// Rodape institucional multi-colunas com `<address>` semantico.
pub fn footer(
  brand: Element(msg),
  description: String,
  columns: List(FooterColumn),
  legal_address: String,
  copyright: String,
) -> Element(msg) {
  let brand_col =
    ui.div(ui.styled("flex flex-col gap-3 max-w-sm"), [], [
      brand,
      ui.p(ui.styled("text-sm text-ink-muted leading-relaxed"), [], [
        text(description),
      ]),
      ui.address(ui.styled("not-italic text-xs text-ink-muted"), [], [
        text(legal_address),
      ]),
    ])
  let cols_el =
    ui.div(
      ui.styled("grid grid-cols-2 sm:grid-cols-3 gap-8"),
      [],
      list.map(columns, render_footer_col),
    )
  let inner =
    container.new()
    |> container.with_max_width(theme.SizeXxl)
    |> container.with_recipe(ui.recipe_class("px-4 sm:px-6 lg:px-8 py-12"))
    |> container.view([], [
      ui.div(
        ui.styled("flex flex-col lg:flex-row justify-between gap-10 pb-8"),
        [],
        [brand_col, cols_el],
      ),
      ui.div(
        ui.styled("border-t border-border pt-6 text-xs text-ink-muted"),
        [],
        [text(copyright)],
      ),
    ])

  ui.footer(recipe.footer_theme(), [], [inner])
}

fn render_tiny_link(link: NavLink) -> Element(msg) {
  let target_attrs = external_attrs(link.external)
  ui.a(
    ui.styled("hover:text-anchor-ink transition-colors"),
    [attr.href(link.href), ..target_attrs],
    [text(link.label)],
  )
}

fn render_nav_link(link: NavLink) -> Element(msg) {
  let target_attrs = external_attrs(link.external)
  ui.a(
    ui.styled(
      "text-sm font-medium text-ink-muted hover:text-ink "
      <> "transition-colors",
    ),
    [attr.href(link.href), ..target_attrs],
    [text(link.label)],
  )
}

fn render_footer_col(col: FooterColumn) -> Element(msg) {
  let title_cls = "text-xs font-bold uppercase tracking-wider text-ink"
  ui.div(ui.styled("flex flex-col gap-3"), [], [
    ui.h3(ui.styled(title_cls), [], [text(col.title)]),
    ui.ul(
      ui.styled("flex flex-col gap-2"),
      [],
      list.map(col.links, fn(link) {
        ui.li(theme.new(), [], [render_nav_link(link)])
      }),
    ),
  ])
}

fn external_attrs(external: Bool) -> List(attr.Attribute(msg)) {
  case external {
    True -> [
      attr.target("_blank"),
      attr.attribute("rel", "noopener noreferrer"),
    ]
    False -> []
  }
}
