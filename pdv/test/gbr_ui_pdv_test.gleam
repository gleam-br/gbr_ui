//// Unit tests for `gbr_ui_pdv` atoms, molecules, organisms and templates.

import gleam/option.{None, Some}
import gleam/string
import gleeunit
import gleeunit/should
import lustre/element

import gbr/ui/lustre as ui
import gbr/ui/pdv/atom
import gbr/ui/pdv/icons
import gbr/ui/pdv/molecule
import gbr/ui/pdv/organism
import gbr/ui/pdv/status
import gbr/ui/pdv/template
import gbr/ui/theme

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn pdv_atoms_render_accessible_markup_test() {
  let btn_html =
    atom.btn(
      theme.VariantPrimary,
      theme.AppearanceFilled,
      theme.SizeLg,
      True,
      [],
      [ui.text("Cobrar")],
    )
    |> element.to_string()

  string.contains(btn_html, "disabled") |> should.be_true()
  string.contains(btn_html, "bg-action-700") |> should.be_true()

  let field_html =
    atom.text_field("f1", "Valor", "", "0,00", Some("Obrigatorio"), fn(s) { s })
    |> element.to_string()

  string.contains(field_html, "aria-invalid=\"true\"") |> should.be_true()
  string.contains(field_html, "Obrigatorio") |> should.be_true()

  let dot_html = atom.status_dot(status.Healthy, False) |> element.to_string()
  string.contains(dot_html, "bg-status-ok") |> should.be_true()
}

pub fn pdv_molecules_organisms_and_templates_compose_cleanly_test() {
  let banner =
    molecule.alert_banner(theme.VariantWarning, "Atencao", [])
    |> element.to_string()
  string.contains(banner, "role=\"status\"") |> should.be_true()
  string.contains(banner, "bg-warn-50") |> should.be_true()

  let kpi =
    molecule.kpi_tile("Faturamento", "R$ 100,00", None, theme.VariantSuccess)
    |> element.to_string()
  string.contains(kpi, "text-action-ink") |> should.be_true()

  let tabs = [
    organism.NavItem("PDV", True, 0, icons.pos(18), "pos"),
    organism.NavItem("Comandas", False, 3, icons.orders(18), "orders"),
  ]
  let shell_html =
    template.app_shell(
      organism.header_bar(ui.text("Brand"), tabs, ui.text("Right")),
      [],
      template.split_cockpit(ui.text("Cat"), ui.text("Tkt"), element.none()),
      organism.bottom_nav(tabs),
      [],
    )
    |> element.to_string()

  string.contains(shell_html, "bg-anchor-900") |> should.be_true()
  string.contains(shell_html, "bg-canvas") |> should.be_true()
  string.contains(shell_html, "aria-current=\"page\"") |> should.be_true()
}
