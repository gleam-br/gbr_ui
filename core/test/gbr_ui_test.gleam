//// Contract & unit tests for `gbr_ui` v2.0 core (theme, app toolkit,
//// Package-by-Feature layout/headless/data/media components).

import gleam/option.{Some}
import gleam/string
import gleeunit
import gleeunit/should
import lustre/element

import gbr/ui/app/darkmode
import gbr/ui/app/field
import gbr/ui/app/route
import gbr/ui/app/shell as app_shell
import gbr/ui/data/alert
import gbr/ui/data/badge
import gbr/ui/data/indicator
import gbr/ui/data/table
import gbr/ui/headless/button
import gbr/ui/headless/dialog
import gbr/ui/headless/disclosure
import gbr/ui/headless/drawer
import gbr/ui/headless/input
import gbr/ui/headless/popover
import gbr/ui/headless/select
import gbr/ui/headless/switch
import gbr/ui/headless/tabs
import gbr/ui/headless/textarea
import gbr/ui/headless/tooltip
import gbr/ui/layout/box
import gbr/ui/layout/card
import gbr/ui/layout/cluster
import gbr/ui/layout/container
import gbr/ui/layout/divider
import gbr/ui/layout/grid
import gbr/ui/layout/header
import gbr/ui/layout/shell
import gbr/ui/layout/sidebar
import gbr/ui/layout/stack
import gbr/ui/lustre
import gbr/ui/media/image
import gbr/ui/media/lucide
import gbr/ui/media/svg
import gbr/ui/media/title
import gbr/ui/media/typo
import gbr/ui/theme
import gbr/ui/theme/layout as theme_layout
import gbr/ui/theme/size as theme_size

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn theme_recipe_merge_and_overrides_precedence_test() {
  let base_recipe =
    theme.recipe_new()
    |> theme.recipe_with_base(["base"])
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

  let ext_recipe =
    theme.recipe_new()
    |> theme.recipe_with_base(["ext-base"])

  let painted =
    theme.from_recipe(base_recipe)
    |> theme.merge_recipe(ext_recipe)
    |> theme.with_design(
      theme.VariantPrimary,
      theme.AppearanceFilled,
      theme.StateIdle,
    )
    |> theme.with_size(Some(theme.SizeLg))
    |> theme.prepend_base(["first"])
    |> theme.append_tokens(["override-last"])
    |> theme.paint()

  painted
  |> should.equal([
    "first",
    "base",
    "ext-base",
    "size-lg",
    "primary-filled",
    "override-last",
  ])
}

pub fn theme_size_and_layout_rotate_fixes_test() {
  theme_size.decrement(theme.SizeMd) |> should.equal(theme.SizeSm)
  theme_size.decrement_count(theme.SizeMd, 1) |> should.equal(theme.SizeSm)
  theme_size.decrement_count(theme.SizeMd, 0) |> should.equal(theme.SizeMd)
  theme_size.decrement_count(theme.SizeMd, -5) |> should.equal(theme.SizeMd)
  theme_size.increment(theme.SizeMd) |> should.equal(theme.SizeLg)
  theme_size.step(theme.SizeSm, 2) |> should.equal(theme.SizeLg)

  theme_layout.rotate(theme.LayoutAbsolute(theme.AxisX(theme.Start)))
  |> should.equal(theme.LayoutAbsolute(theme.AxisX(theme.End)))
  theme_layout.rotate(theme.LayoutAbsolute(theme.AxisY(theme.End)))
  |> should.equal(theme.LayoutAbsolute(theme.AxisY(theme.Start)))
  theme_layout.alignment_rotate(theme.SpaceBetween)
  |> should.equal(theme.SpaceBetween)
  theme_layout.alignment_rotate(theme.Start) |> should.equal(theme.End)
}

pub fn structural_components_preserve_mappers_on_with_recipe_test() {
  let dlg_html =
    dialog.new()
    |> dialog.with_open(True)
    |> dialog.with_recipe(lustre.recipe_class("bg-surface"))
    |> dialog.view([], [lustre.text("ok")])
    |> element.to_string()

  string.contains(dlg_html, "z-30") |> should.be_true()
  string.contains(dlg_html, "bg-surface") |> should.be_true()
  string.contains(dlg_html, "aria-modal=\"true\"") |> should.be_true()

  let hdr_html =
    header.new()
    |> header.with_recipe(lustre.recipe_class("bg-anchor-900"))
    |> header.view([], [lustre.text("nav")])
    |> element.to_string()

  string.contains(hdr_html, "z-0") |> should.be_true()
  string.contains(hdr_html, "sticky") |> should.be_true()

  let tip_lt =
    tooltip.new()
    |> tooltip.left_top()
    |> tooltip.with_recipe(lustre.recipe_class("bg-anchor-900"))
    |> tooltip.view([], [lustre.text("tip")])
    |> element.to_string()

  string.contains(tip_lt, "right-full") |> should.be_true()
  string.contains(tip_lt, "bottom-full") |> should.be_true()
  string.contains(tip_lt, "top-1/2") |> should.be_false()
  string.contains(tip_lt, "role=\"tooltip\"") |> should.be_true()
  string.contains(tip_lt, "z-50") |> should.be_true()
}

pub fn ordered_select_and_table_preserve_insertion_order_test() {
  let sel_html =
    select.new("s1")
    |> select.with_options([
      select.item("z", "Zebra", False),
      select.item("a", "Alfa", True),
      select.item("m", "Meio", False),
    ])
    |> select.view([])
    |> element.to_string()

  assert_before(sel_html, "Zebra", "Alfa")
  assert_before(sel_html, "Alfa", "Meio")

  let tbl_html =
    table.view(
      table.default_themes(),
      [],
      ["Nome"],
      ["Zebra", "Alfa", "Meio"],
      lustre.text,
      fn(_col, row) { lustre.text(row) },
      [],
    )
    |> element.to_string()

  assert_before(tbl_html, "Zebra", "Alfa")
  assert_before(tbl_html, "Alfa", "Meio")
}

pub fn ordered_popover_preserves_insertion_order_test() {
  let pop_html =
    popover.new()
    |> popover.with_open(True)
    |> popover.view_menu(
      [],
      [],
      [
        popover.MenuItem("1", lustre.text("Primeiro")),
        popover.MenuItem("2", lustre.text("Segundo")),
      ],
      theme.new(),
    )
    |> element.to_string()

  assert_before(pop_html, "Primeiro", "Segundo")
  string.contains(pop_html, "role=\"menu\"") |> should.be_true()
}

pub fn headless_a11y_widgets_test() {
  let sw_html =
    switch.new(True)
    |> switch.view([], [lustre.text("Anual")])
    |> element.to_string()
  string.contains(sw_html, "role=\"switch\"") |> should.be_true()
  string.contains(sw_html, "aria-checked=\"true\"") |> should.be_true()

  let disc_html =
    disclosure.controlled("faq1", True)
    |> disclosure.view([], [], [lustre.text("Q")], [lustre.text("A")])
    |> element.to_string()
  string.contains(disc_html, "aria-expanded=\"true\"") |> should.be_true()
  string.contains(disc_html, "role=\"region\"") |> should.be_true()

  let tab_html =
    tabs.view_tablist("Demo", theme.new(), fn(_) { theme.new() }, [
      tabs.TabItem("t1", lustre.text("Tab 1"), True, "t1"),
    ])
    |> element.to_string()
  string.contains(tab_html, "role=\"tablist\"") |> should.be_true()
  string.contains(tab_html, "aria-selected=\"true\"") |> should.be_true()

  let drw_html =
    drawer.new(drawer.Right)
    |> drawer.with_open(True)
    |> drawer.view([], [lustre.text("Menu")])
    |> element.to_string()
  string.contains(drw_html, "aria-modal=\"true\"") |> should.be_true()
}

pub fn app_toolkit_and_smoke_coverage_test() {
  let sh = app_shell.new()
  let #(sh2, dark) = app_shell.toggle_darkmode(sh)
  dark |> should.be_true()
  app_shell.is_dark(sh2) |> should.be_true()
  darkmode.from_string("dark") |> darkmode.to_string() |> should.equal("dark")
  route.build_path(["pdv", "caixa"]) |> should.equal("/pdv/caixa")
  field.email("a@b.com") |> should.equal(Ok("a@b.com"))
  field.email("invalid") |> should.equal(Error(field.InvalidFormat))
  field.min_length(3)("ab") |> should.equal(Error(field.OutOfRange))

  let _ = box.new() |> box.with_stacking(theme.StackModal) |> box.view([], [])
  let _ = card.new() |> card.with_padding(theme.SizeSm) |> card.view([], [])
  let _ = stack.vertical() |> stack.with_gap(theme.SizeSm) |> stack.view([], [])
  let _ =
    cluster.new() |> cluster.with_gap(theme.SizeSm) |> cluster.view([], [])
  let _ = grid.new() |> grid.with_gap(theme.SizeMd) |> grid.view([], [])
  let _ =
    container.new()
    |> container.with_max_width(theme.SizeXl)
    |> container.view([], [])
  let _ = shell.page_flow() |> shell.view([], [])
  let _ = sidebar.new() |> sidebar.with_open(False) |> sidebar.view([], [], [])
  let _ = divider.new() |> divider.view([])
  let _ = button.normal() |> button.view([], [lustre.text("b")])
  let _ = input.text("i") |> input.with_invalid(True) |> input.view([])
  let _ = textarea.new("t") |> textarea.view([])
  let _ = alert.new() |> alert.with_severity(alert.Alert) |> alert.view([], [])
  let _ = badge.new() |> badge.view([], [])
  let _ = indicator.new() |> indicator.view([])
  let _ = image.new("/a.png", "a") |> image.with_lazy(True) |> image.view([])
  let _ = svg.new(16, 16) |> svg.with_rotate(True) |> svg.view([], [])
  let _ = title.new(typo.new(typo.H1)) |> title.view([], [], [])
  let _ = lucide.sparkles(16)
  Nil
}

fn assert_before(haystack: String, first: String, second: String) -> Nil {
  let assert Ok(#(before, after)) = string.split_once(haystack, first)
  string.contains(before, second) |> should.be_false()
  string.contains(after, second) |> should.be_true()
}
