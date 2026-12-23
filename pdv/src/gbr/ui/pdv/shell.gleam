//// GBR: UI PDV Shell — Layouts pipeaveis de app, cockpit, boot e modais.

import lustre/attribute.{type Attribute} as attr
import lustre/element.{type Element}

import gbr/ui/headless/dialog as core_dialog
import gbr/ui/headless/drawer as core_drawer
import gbr/ui/layout/shell as core_shell
import gbr/ui/lustre as ui
import gbr/ui/media/lucide
import gbr/ui/pdv/feedback
import gbr/ui/pdv/recipe

/// Configuracao pipeavel do shell adaptativo completo (`h-dvh`).
pub opaque type AppShell(msg) {
  AppShell(
    header: Element(msg),
    banners: List(Element(msg)),
    main_content: Element(msg),
    bottom_nav: Element(msg),
    overlays: List(Element(msg)),
  )
}

pub fn app_shell(
  header: Element(msg),
  main_content: Element(msg),
  bottom_nav: Element(msg),
) -> AppShell(msg) {
  AppShell(header, [], main_content, bottom_nav, [])
}

pub fn with_banners(
  s: AppShell(msg),
  banners: List(Element(msg)),
) -> AppShell(msg) {
  AppShell(..s, banners: banners)
}

pub fn with_overlays(
  s: AppShell(msg),
  overlays: List(Element(msg)),
) -> AppShell(msg) {
  AppShell(..s, overlays: overlays)
}

pub fn view_shell(s: AppShell(msg)) -> Element(msg) {
  let banner_cls =
    "shrink-0 flex flex-col gap-1.5 px-3 sm:px-4 empty:hidden pt-2"
  let banner_rail =
    ui.div(
      ui.styled(banner_cls),
      [attr.attribute("data-print", "hide")],
      s.banners,
    )
  let main_el =
    ui.main(
      ui.styled("flex-1 min-h-0 flex flex-col overflow-hidden"),
      [attr.attribute("role", "main"), attr.attribute("data-print", "hide")],
      [s.main_content],
    )
  core_shell.full_viewport()
  |> core_shell.with_recipe(ui.recipe_class("bg-canvas text-ink"))
  |> core_shell.view([], [
    s.header,
    banner_rail,
    main_el,
    s.bottom_nav,
    ..s.overlays
  ])
}

/// Configuracao pipeavel do Split Cockpit (62/38 em `lg+`, dock em `<lg`).
pub opaque type SplitCockpit(msg) {
  SplitCockpit(
    catalog_zone: Element(msg),
    ticket_zone: Element(msg),
    mobile_dock: Element(msg),
  )
}

pub fn split_cockpit(
  catalog_zone: Element(msg),
  ticket_zone: Element(msg),
) -> SplitCockpit(msg) {
  SplitCockpit(catalog_zone, ticket_zone, element.none())
}

pub fn with_mobile_dock(
  c: SplitCockpit(msg),
  dock: Element(msg),
) -> SplitCockpit(msg) {
  SplitCockpit(..c, mobile_dock: dock)
}

pub fn view_cockpit(c: SplitCockpit(msg)) -> Element(msg) {
  ui.div(recipe.cockpit_grid_theme(), [], [
    c.catalog_zone,
    c.ticket_zone,
    c.mobile_dock,
  ])
}

/// Configuracao pipeavel de dialogo modal white-label sobre `<dialog>`.
pub opaque type DialogConfig(msg) {
  DialogConfig(
    open: Bool,
    attrs: List(Attribute(msg)),
    card_attrs: List(Attribute(msg)),
    children: List(Element(msg)),
  )
}

pub fn dialog(open: Bool, children: List(Element(msg))) -> DialogConfig(msg) {
  DialogConfig(open: open, attrs: [], card_attrs: [], children: children)
}

pub fn with_dialog_attrs(
  d: DialogConfig(msg),
  attrs: List(Attribute(msg)),
) -> DialogConfig(msg) {
  DialogConfig(..d, attrs: attrs)
}

pub fn with_dialog_card_attrs(
  d: DialogConfig(msg),
  card_attrs: List(Attribute(msg)),
) -> DialogConfig(msg) {
  DialogConfig(..d, card_attrs: card_attrs)
}

pub fn view_dialog(d: DialogConfig(msg)) -> Element(msg) {
  core_dialog.new()
  |> core_dialog.with_open(d.open)
  |> core_dialog.with_theme(fn(_) { recipe.modal_theme() })
  |> core_dialog.view(d.attrs, [
    ui.div(recipe.receipt_card_theme(), d.card_attrs, d.children),
  ])
}

/// Configuracao pipeavel de gaveta lateral/inferior sobre `headless/drawer`.
pub opaque type DrawerConfig(msg) {
  DrawerConfig(
    side: core_drawer.Side,
    open: Bool,
    panel_attrs: List(Attribute(msg)),
    children: List(Element(msg)),
  )
}

pub fn drawer(
  side: core_drawer.Side,
  open: Bool,
  children: List(Element(msg)),
) -> DrawerConfig(msg) {
  DrawerConfig(side: side, open: open, panel_attrs: [], children: children)
}

pub fn with_drawer_attrs(
  d: DrawerConfig(msg),
  attrs: List(Attribute(msg)),
) -> DrawerConfig(msg) {
  DrawerConfig(..d, panel_attrs: attrs)
}

pub fn view_drawer(d: DrawerConfig(msg)) -> Element(msg) {
  core_drawer.new(d.side)
  |> core_drawer.with_open(d.open)
  |> core_drawer.with_backdrop_theme(fn(_) { recipe.drawer_backdrop_theme() })
  |> core_drawer.with_panel_theme(fn(_) { recipe.drawer_panel_theme() })
  |> core_drawer.view(d.panel_attrs, d.children)
}

/// Configuracao pipeavel da tela de inicializacao.
pub opaque type BootScreen(msg) {
  BootScreen(
    logo_el: Element(msg),
    heading: String,
    subtitle: String,
    steps: List(#(String, Bool)),
  )
}

pub fn boot_screen(
  logo_el: Element(msg),
  heading: String,
  subtitle: String,
) -> BootScreen(msg) {
  BootScreen(logo_el, heading, subtitle, [])
}

pub fn with_boot_steps(
  b: BootScreen(msg),
  steps: List(#(String, Bool)),
) -> BootScreen(msg) {
  BootScreen(..b, steps: steps)
}

pub fn view_boot(b: BootScreen(msg)) -> Element(msg) {
  ui.div(
    ui.styled(
      "flex flex-1 flex-col items-center justify-center gap-5 p-6 text-center",
    ),
    [],
    [
      ui.div(
        ui.styled(
          "flex size-16 items-center justify-center rounded-2xl bg-surface "
          <> "p-2.5 shadow-md border border-border",
        ),
        [],
        [b.logo_el],
      ),
      ui.div(ui.styled("flex flex-col gap-1"), [], [
        ui.h2(ui.styled("text-lg font-bold text-ink"), [], [
          ui.text(b.heading),
        ]),
        ui.p(ui.styled("text-sm text-ink-muted"), [], [ui.text(b.subtitle)]),
      ]),
      ui.div(
        ui.styled("grid grid-cols-2 gap-2 w-full max-w-sm"),
        [],
        render_boot_steps(b.steps),
      ),
    ],
  )
}

/// Configuracao pipeavel da tela de falha fatal de inicializacao.
pub opaque type HaltedScreen(msg) {
  HaltedScreen(heading: String, detail: String, actions: List(Element(msg)))
}

pub fn halted_screen(heading: String, detail: String) -> HaltedScreen(msg) {
  HaltedScreen(heading: heading, detail: detail, actions: [])
}

pub fn with_halted_actions(
  h: HaltedScreen(msg),
  actions: List(Element(msg)),
) -> HaltedScreen(msg) {
  HaltedScreen(..h, actions: actions)
}

pub fn view_halted(h: HaltedScreen(msg)) -> Element(msg) {
  let empty_card =
    feedback.empty(lucide.alert(26), h.heading, h.detail)
    |> feedback.with_empty_actions(h.actions)
    |> feedback.view_empty()
  ui.div(
    ui.styled(
      "flex flex-1 items-center justify-center p-6 mx-auto max-w-lg w-full",
    ),
    [],
    [empty_card],
  )
}

fn render_boot_steps(steps: List(#(String, Bool))) -> List(Element(msg)) {
  case steps {
    [] -> []
    [first, ..rest] -> [render_boot_step(first), ..render_boot_steps(rest)]
  }
}

fn render_boot_step(step: #(String, Bool)) -> Element(msg) {
  let #(label, done) = step
  let box_cls = case done {
    True -> "border-action-200 bg-action-50 text-action-ink"
    False -> "border-border bg-surface text-ink-muted"
  }
  let icon_el = case done {
    True -> lucide.check(14)
    False -> lucide.clock(14)
  }
  ui.div(
    ui.styled(
      "flex items-center gap-2 rounded-btn border px-3 py-2 text-xs "
      <> "font-semibold "
      <> box_cls,
    ),
    [],
    [icon_el, ui.text(label)],
  )
}
