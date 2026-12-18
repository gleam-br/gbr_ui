//// GBR: UI PDV Templates — Layouts adaptativos completos para PDV PWA.

import lustre/attribute as attr
import lustre/element.{type Element}

import gbr/ui/lustre as ui
import gbr/ui/lustre/shell as core_shell
import gbr/ui/pdv/recipe

/// Shell adaptativo completo do aplicativo PDV (`h-dvh`, header, banners,
/// conteudo principal, bottom nav mobile e overlays).
pub fn app_shell(
  header: Element(msg),
  banners: List(Element(msg)),
  main_content: Element(msg),
  bottom_nav: Element(msg),
  overlays: List(Element(msg)),
) -> Element(msg) {
  let banner_cls =
    "shrink-0 flex flex-col gap-1.5 px-3 sm:px-4 empty:hidden pt-2"
  let banner_rail =
    ui.div(
      ui.styled(banner_cls),
      [attr.attribute("data-print", "hide")],
      banners,
    )
  let main_el =
    ui.main(
      ui.styled("flex-1 min-h-0 flex flex-col overflow-hidden"),
      [attr.attribute("role", "main"), attr.attribute("data-print", "hide")],
      [main_content],
    )

  core_shell.new()
  |> core_shell.with_theme(fn(_) { recipe.app_shell_theme() })
  |> core_shell.view([], [header, banner_rail, main_el, bottom_nav, ..overlays])
}

/// Split Cockpit adaptativo do PDV (62/38 em `lg+`, catalogo + dock + sheet
/// em `<lg`).
pub fn split_cockpit(
  catalog_zone: Element(msg),
  ticket_zone: Element(msg),
  mobile_dock: Element(msg),
) -> Element(msg) {
  ui.div(recipe.cockpit_grid_theme(), [], [
    catalog_zone,
    ticket_zone,
    mobile_dock,
  ])
}
