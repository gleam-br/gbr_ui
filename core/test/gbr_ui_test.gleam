//// Contract & unit tests for `gbr_ui` v2.0 core (theme, app toolkit,
//// headless components).

import gleam/option.{None, Some}
import gleam/string
import gleeunit
import gleeunit/should
import lustre/element

import gbr/ui/app/darkmode
import gbr/ui/app/field
import gbr/ui/app/route
import gbr/ui/app/shell as app_shell
import gbr/ui/lustre
import gbr/ui/lustre/alert
import gbr/ui/lustre/box
import gbr/ui/lustre/button
import gbr/ui/lustre/card
import gbr/ui/lustre/cluster
import gbr/ui/lustre/container
import gbr/ui/lustre/divider
import gbr/ui/lustre/grid
import gbr/ui/lustre/header
import gbr/ui/lustre/indicator
import gbr/ui/lustre/modal
import gbr/ui/lustre/shell
import gbr/ui/lustre/sidebar
import gbr/ui/lustre/stack
import gbr/ui/lustre/svg/lucide
import gbr/ui/lustre/textarea
import gbr/ui/lustre/tooltip
import gbr/ui/theme

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn theme_recipe_and_style_composition_test() {
  let recipe =
    theme.recipe_new()
    |> theme.recipe_base(fn() { ["base"] })
    |> theme.recipe_size(fn(sz) {
      case sz {
        theme.SizeLg -> ["size-lg"]
        _ -> ["size-md"]
      }
    })
    |> theme.recipe_design(fn(v, a, _s) {
      case v, a {
        theme.VariantPrimary, theme.AppearanceFilled -> ["primary-filled"]
        _, _ -> ["fallback"]
      }
    })

  let painted =
    theme.from_recipe(recipe)
    |> theme.with_design(
      theme.VariantPrimary,
      theme.AppearanceFilled,
      theme.StateIdle,
    )
    |> theme.with_size(Some(theme.SizeLg))
    |> theme.append_base(["extra"])
    |> theme.prepend_base(["first"])
    |> theme.paint()

  painted
  |> should.equal(["first", "base", "extra", "size-lg", "primary-filled"])
}

pub fn app_shell_darkmode_overlay_and_notice_test() {
  let sh = app_shell.new()
  app_shell.is_dark(sh) |> should.be_false()

  let #(sh2, enabled) = app_shell.toggle_darkmode(sh)
  enabled |> should.be_true()
  app_shell.is_dark(sh2) |> should.be_true()

  let sh3 =
    sh2
    |> app_shell.set_notice("saved")
    |> app_shell.open_overlay("receipt")
    |> app_shell.toggle_drawer()

  app_shell.notice(sh3) |> should.equal(Some("saved"))
  app_shell.overlay(sh3) |> should.equal(Some("receipt"))
  app_shell.drawer_open(sh3) |> should.be_true()

  let sh4 = sh3 |> app_shell.dismiss_notice() |> app_shell.close_overlay()
  app_shell.notice(sh4) |> should.equal(None)
  app_shell.overlay(sh4) |> should.equal(None)
}

pub fn app_darkmode_roundtrip_test() {
  let sys = darkmode.new()
  darkmode.is_dark(sys, True) |> should.be_true()
  darkmode.is_dark(sys, False) |> should.be_false()

  darkmode.from_string("dark")
  |> darkmode.to_string()
  |> should.equal("dark")
  darkmode.from_string("light")
  |> darkmode.to_string()
  |> should.equal("light")
  darkmode.from_string("unknown")
  |> darkmode.to_string()
  |> should.equal("system")
}

pub fn app_route_path_and_hash_roundtrip_test() {
  route.build_path(["menu1", "menu2", "page"])
  |> should.equal("/menu1/menu2/page")
  route.build_path([]) |> should.equal("/")
  route.path_segments("/pdv/comandas/?a=1")
  |> should.equal(["pdv", "comandas"])
  route.parse_hash("#/pdv/caixa")
  |> should.equal(["pdv", "caixa"])
}

pub fn app_field_validation_and_touched_test() {
  let f0 = field.new(field.positive_int)
  field.touched(f0) |> should.be_false()
  field.visible_error(f0) |> should.equal(None)
  field.value(f0) |> should.equal(Error(field.Empty))

  let f1 = field.input(f0, "0", field.positive_int)
  field.touched(f1) |> should.be_true()
  field.visible_error(f1) |> should.equal(Some(field.OutOfRange))

  let f2 = field.input(f1, "42", field.positive_int)
  field.value(f2) |> should.equal(Ok(42))
  field.visible_error(f2) |> should.equal(None)
}

pub fn headless_components_preserve_user_tokens_and_a11y_test() {
  let card_html =
    card.new()
    |> card.with_recipe(lustre.recipe_class("bg-surface border-border"))
    |> card.view([], [lustre.text("ok")])
    |> element.to_string()

  string.contains(card_html, "bg-surface") |> should.be_true()
  string.contains(card_html, "flex-col") |> should.be_true()

  let btn_html =
    button.normal()
    |> button.with_theme(fn(t) { theme.with_state(t, theme.StateDisabled) })
    |> button.view([], [lustre.text("pay")])
    |> element.to_string()

  string.contains(btn_html, "disabled") |> should.be_true()

  let closed_sidebar_html =
    sidebar.new()
    |> sidebar.with_open(False)
    |> sidebar.view([], [lustre.text("NAV")], [lustre.text("MAIN")])
    |> element.to_string()

  string.contains(closed_sidebar_html, "NAV") |> should.be_false()
  string.contains(closed_sidebar_html, "MAIN") |> should.be_true()

  let _ = box.new() |> box.with_stacking(theme.StackModal) |> box.view([], [])
  let _ = stack.vertical() |> stack.with_gap(theme.SizeSm) |> stack.view([], [])
  let _ =
    cluster.new() |> cluster.with_gap(theme.SizeSm) |> cluster.view([], [])
  let _ = grid.new() |> grid.with_gap(theme.SizeMd) |> grid.view([], [])
  let _ = container.new() |> container.view([], [])
  let _ = shell.new() |> shell.view([], [])
  let _ = alert.new() |> alert.view([], [lustre.text("ok")])
  let _ = header.new() |> header.view([], [])
  let _ = modal.new() |> modal.with_open(True) |> modal.view([], [])
  let _ = divider.new() |> divider.view([])
  let _ = indicator.new() |> indicator.view([])
  let _ = textarea.new("notes") |> textarea.with_rows(4) |> textarea.view([])
  let _ = tooltip.new() |> tooltip.right_bottom() |> tooltip.view([], [])
  let _ = lucide.search(16)
  Nil
}
