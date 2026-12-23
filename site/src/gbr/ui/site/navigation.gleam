//// GBR: UI Site Navigation — Barra de rede, navbar, drawer mobile e footer.

import gleam/list
import gleam/option.{type Option, None, Some}

import lustre/attribute as attr
import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/headless/button
import gbr/ui/headless/drawer
import gbr/ui/layout/container
import gbr/ui/lustre as ui
import gbr/ui/site/action.{type SiteAction}
import gbr/ui/site/i18n.{type SiteLabels}
import gbr/ui/site/icons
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
pub fn announcement_bar(
  badge: String,
  label: String,
  links: List(NavLink),
) -> Element(msg) {
  let badge_el = case badge {
    "" -> element.none()
    b ->
      ui.span(
        ui.styled(
          "rounded-full bg-brand-600 px-2 py-0.5 text-[10px] font-bold "
          <> "uppercase tracking-wider text-anchor-ink",
        ),
        [],
        [text(b)],
      )
  }
  let inner =
    container.new()
    |> container.with_max_width(theme.SizeXxl)
    |> container.with_recipe(ui.recipe_class(
      "px-4 sm:px-6 lg:px-8 flex flex-wrap items-center justify-between gap-2",
    ))
    |> container.view([], [
      ui.div(ui.styled("flex items-center gap-2 min-w-0"), [], [
        badge_el,
        ui.span(ui.styled("hidden sm:inline font-mono truncate"), [], [
          text(label),
        ]),
      ]),
      ui.div(
        ui.styled("flex flex-wrap items-center gap-4"),
        [],
        list.map(links, render_tiny_link),
      ),
    ])
  ui.div(recipe.announcement_theme(), [], [inner])
}

/// Configuracao pipeavel do cabecalho sticky responsivo.
pub opaque type Navbar(msg) {
  Navbar(
    brand: Element(msg),
    links: List(NavLink),
    labels: SiteLabels,
    active_href: String,
    cta: Option(SiteAction(msg)),
    theme_toggle: Option(#(Bool, msg)),
    mobile_trigger: Option(msg),
    right_extra: List(Element(msg)),
  )
}

pub fn navbar(
  brand: Element(msg),
  links: List(NavLink),
  labels: SiteLabels,
) -> Navbar(msg) {
  Navbar(
    brand: brand,
    links: links,
    labels: labels,
    active_href: "",
    cta: None,
    theme_toggle: None,
    mobile_trigger: None,
    right_extra: [],
  )
}

pub fn with_active_href(n: Navbar(msg), href: String) -> Navbar(msg) {
  Navbar(..n, active_href: href)
}

pub fn with_nav_cta(n: Navbar(msg), cta: SiteAction(msg)) -> Navbar(msg) {
  Navbar(..n, cta: Some(cta))
}

pub fn with_theme_toggle(
  n: Navbar(msg),
  is_dark: Bool,
  on_toggle: msg,
) -> Navbar(msg) {
  Navbar(..n, theme_toggle: Some(#(is_dark, on_toggle)))
}

pub fn with_mobile_trigger(n: Navbar(msg), on_open: msg) -> Navbar(msg) {
  Navbar(..n, mobile_trigger: Some(on_open))
}

pub fn with_right_extra(
  n: Navbar(msg),
  els: List(Element(msg)),
) -> Navbar(msg) {
  Navbar(..n, right_extra: els)
}

pub fn view_navbar(n: Navbar(msg)) -> Element(msg) {
  let nav_el =
    ui.nav(
      ui.styled("hidden lg:flex items-center gap-6"),
      [attr.attribute("aria-label", n.labels.site_nav_aria)],
      list.map(n.links, fn(link) { render_nav_link(link, n.active_href) }),
    )
  let actions =
    build_right_actions(
      n.right_extra,
      n.theme_toggle,
      n.cta,
      n.mobile_trigger,
      n.labels,
    )
  let inner =
    container.new()
    |> container.with_max_width(theme.SizeXxl)
    |> container.with_recipe(ui.recipe_class(
      "px-4 sm:px-6 lg:px-8 h-16 flex items-center justify-between gap-4",
    ))
    |> container.view([], [n.brand, nav_el, actions])
  ui.header(recipe.navbar_theme(), [], [inner])
}

/// Configuracao pipeavel do drawer de navegacao mobile.
pub opaque type MobileDrawer(msg) {
  MobileDrawer(
    open: Bool,
    links: List(NavLink),
    on_close: msg,
    labels: SiteLabels,
    brand: Option(Element(msg)),
    cta: Option(SiteAction(msg)),
    on_link: Option(fn(NavLink) -> msg),
  )
}

pub fn mobile_drawer(
  open: Bool,
  links: List(NavLink),
  on_close: msg,
  labels: SiteLabels,
) -> MobileDrawer(msg) {
  MobileDrawer(
    open: open,
    links: links,
    on_close: on_close,
    labels: labels,
    brand: None,
    cta: None,
    on_link: None,
  )
}

pub fn with_drawer_brand(
  d: MobileDrawer(msg),
  brand: Element(msg),
) -> MobileDrawer(msg) {
  MobileDrawer(..d, brand: Some(brand))
}

pub fn with_drawer_cta(
  d: MobileDrawer(msg),
  cta: SiteAction(msg),
) -> MobileDrawer(msg) {
  MobileDrawer(..d, cta: Some(cta))
}

pub fn with_drawer_on_link(
  d: MobileDrawer(msg),
  on_link: fn(NavLink) -> msg,
) -> MobileDrawer(msg) {
  MobileDrawer(..d, on_link: Some(on_link))
}

pub fn view_drawer(d: MobileDrawer(msg)) -> Element(msg) {
  let close_btn =
    icon_btn(d.labels.close_menu_aria, d.on_close, icons.close(20))
  let header =
    ui.div(
      ui.styled(
        "flex items-center justify-between gap-3 pb-4 border-b border-border",
      ),
      [],
      [option.unwrap(d.brand, element.none()), close_btn],
    )
  let nav_links =
    ui.nav(
      ui.styled("flex flex-col gap-1 py-2"),
      [attr.attribute("aria-label", d.labels.site_nav_aria)],
      list.map(d.links, fn(link) { render_drawer_link(link, d.on_link) }),
    )
  let cta_el = case d.cta {
    None -> element.none()
    Some(act) ->
      ui.div(ui.styled("pt-4 border-t border-border mt-auto"), [], [
        action.cta(act)
        |> action.full_width(True)
        |> action.view([]),
      ])
  }
  drawer.new(drawer.Right)
  |> drawer.with_open(d.open)
  |> drawer.with_backdrop_theme(fn(_) {
    ui.styled("fixed inset-0 z-50 bg-anchor-950/60 backdrop-blur-xs")
  })
  |> drawer.with_panel_theme(fn(_) {
    ui.styled(
      "max-w-xs w-full bg-surface text-ink border-l border-border p-6 "
      <> "flex flex-col gap-4",
    )
  })
  |> drawer.view([attr.attribute("aria-label", d.labels.mobile_menu_aria)], [
    header,
    nav_links,
    cta_el,
  ])
}

/// Configuracao pipeavel do rodape institucional multi-colunas.
pub opaque type Footer(msg) {
  Footer(
    brand: Element(msg),
    description: String,
    copyright: String,
    address: Option(String),
    columns: List(FooterColumn),
    bottom_links: List(NavLink),
  )
}

pub fn footer(
  brand: Element(msg),
  description: String,
  copyright: String,
) -> Footer(msg) {
  Footer(
    brand: brand,
    description: description,
    copyright: copyright,
    address: None,
    columns: [],
    bottom_links: [],
  )
}

pub fn with_footer_address(f: Footer(msg), address: String) -> Footer(msg) {
  Footer(..f, address: Some(address))
}

pub fn with_footer_columns(
  f: Footer(msg),
  columns: List(FooterColumn),
) -> Footer(msg) {
  Footer(..f, columns: columns)
}

pub fn with_footer_bottom_links(
  f: Footer(msg),
  links: List(NavLink),
) -> Footer(msg) {
  Footer(..f, bottom_links: links)
}

pub fn view_footer(f: Footer(msg)) -> Element(msg) {
  let addr_el = case f.address {
    None -> element.none()
    Some(a) ->
      ui.address(ui.styled("not-italic text-xs text-ink-muted"), [], [text(a)])
  }
  let brand_col =
    ui.div(ui.styled("flex flex-col gap-3 max-w-sm"), [], [
      f.brand,
      ui.p(ui.styled("text-sm text-ink-muted leading-relaxed"), [], [
        text(f.description),
      ]),
      addr_el,
    ])
  let cols_el =
    ui.div(
      ui.styled("grid grid-cols-2 sm:grid-cols-3 gap-8"),
      [],
      list.map(f.columns, render_footer_col),
    )
  let bottom_row = render_footer_bottom_row(f.copyright, f.bottom_links)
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
      bottom_row,
    ])
  ui.footer(recipe.footer_theme(), [], [inner])
}

fn render_footer_bottom_row(
  copyright: String,
  links: List(NavLink),
) -> Element(msg) {
  ui.div(
    ui.styled(
      "border-t border-border pt-6 flex flex-col sm:flex-row "
      <> "items-start sm:items-center justify-between gap-3 "
      <> "text-xs text-ink-muted",
    ),
    [],
    [
      ui.span(theme.new(), [], [text(copyright)]),
      ui.div(
        ui.styled("flex flex-wrap items-center gap-4"),
        [],
        list.map(links, render_footer_bottom_link),
      ),
    ],
  )
}

fn build_right_actions(
  extra: List(Element(msg)),
  toggle: Option(#(Bool, msg)),
  cta: Option(SiteAction(msg)),
  mobile_trigger: Option(msg),
  labels: SiteLabels,
) -> Element(msg) {
  let toggle_el = case toggle {
    None -> element.none()
    Some(#(is_dark, on_toggle)) -> {
      let #(lbl, ic) = case is_dark {
        True -> #(labels.theme_light_aria, icons.sun(18))
        False -> #(labels.theme_dark_aria, icons.moon(18))
      }
      icon_btn(lbl, on_toggle, ic)
    }
  }
  let cta_el = case cta {
    None -> element.none()
    Some(act) ->
      ui.div(ui.styled("hidden sm:inline-flex"), [], [
        action.cta(act)
        |> action.size(theme.SizeSm)
        |> action.view([]),
      ])
  }
  let menu_el = case mobile_trigger {
    None -> element.none()
    Some(on_open) ->
      ui.div(ui.styled("lg:hidden"), [], [
        icon_btn(labels.open_menu_aria, on_open, icons.menu(20)),
      ])
  }
  ui.div(ui.styled("flex items-center gap-2"), [], [
    element.fragment(extra),
    toggle_el,
    cta_el,
    menu_el,
  ])
}

fn icon_btn(aria: String, on_click: msg, icon: Element(msg)) -> Element(msg) {
  button.normal()
  |> button.with_theme(fn(_) {
    ui.styled(
      "inline-flex size-10 items-center justify-center rounded-btn border "
      <> "border-border bg-surface text-ink hover:bg-surface-subtle "
      <> "transition-colors cursor-pointer",
    )
  })
  |> button.view(
    [attr.attribute("aria-label", aria), event.on_click(on_click)],
    [
      icon,
    ],
  )
}

fn render_tiny_link(link: NavLink) -> Element(msg) {
  ui.a(
    ui.styled("hover:text-anchor-ink transition-colors"),
    [attr.href(link.href), ..external_attrs(link.external)],
    [text(link.label)],
  )
}

fn render_nav_link(link: NavLink, active_href: String) -> Element(msg) {
  let cls = case active_href != "" && link.href == active_href {
    True -> "text-sm font-semibold text-brand-ink transition-colors"
    False ->
      "text-sm font-medium text-ink-muted hover:text-ink transition-colors"
  }
  let attrs = [attr.href(link.href), ..external_attrs(link.external)]
  ui.a(ui.styled(cls), attrs, [text(link.label)])
}

fn render_drawer_link(
  link: NavLink,
  on_link: Option(fn(NavLink) -> msg),
) -> Element(msg) {
  let click_attr = case on_link {
    Some(to_msg) -> [event.on_click(to_msg(link))]
    None -> []
  }
  ui.a(
    ui.styled(
      "rounded-btn px-3 py-2.5 text-base font-semibold text-ink "
      <> "hover:bg-surface-subtle hover:text-brand-ink transition-colors",
    ),
    [
      attr.href(link.href),
      ..list.append(external_attrs(link.external), click_attr)
    ],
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
        ui.li(theme.new(), [], [render_nav_link(link, "")])
      }),
    ),
  ])
}

fn render_footer_bottom_link(link: NavLink) -> Element(msg) {
  ui.a(
    ui.styled("hover:text-ink transition-colors"),
    [attr.href(link.href), ..external_attrs(link.external)],
    [text(link.label)],
  )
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
