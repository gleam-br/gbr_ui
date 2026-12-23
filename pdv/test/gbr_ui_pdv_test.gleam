//// Unit tests for `gbr_ui_pdv` v2.0 Builder API, i18n and POS UX.

import gleam/option.{Some}
import gleam/string
import gleeunit
import gleeunit/should
import lustre/element

import gbr/ui/headless/drawer
import gbr/ui/lustre as ui
import gbr/ui/pdv/cashier
import gbr/ui/pdv/catalog
import gbr/ui/pdv/checkout
import gbr/ui/pdv/control
import gbr/ui/pdv/density
import gbr/ui/pdv/feedback
import gbr/ui/pdv/i18n
import gbr/ui/pdv/icons
import gbr/ui/pdv/navigation
import gbr/ui/pdv/orders
import gbr/ui/pdv/receipt
import gbr/ui/pdv/shell
import gbr/ui/pdv/status
import gbr/ui/pdv/ticket
import gbr/ui/theme

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn pdv_controls_and_kbd_render_accessible_markup_test() {
  let btn_html =
    control.button([ui.text("Cobrar")])
    |> control.variant(theme.VariantPrimary)
    |> control.appearance(theme.AppearanceFilled)
    |> control.size(theme.SizeLg)
    |> control.disabled(True)
    |> control.shortcut("F2")
    |> control.view_button([])
    |> element.to_string()

  string.contains(btn_html, "disabled") |> should.be_true()
  string.contains(btn_html, "bg-action-700") |> should.be_true()
  string.contains(btn_html, "<kbd") |> should.be_true()
  string.contains(btn_html, "aria-hidden=\"true\"") |> should.be_true()
  string.contains(btn_html, "aria-keyshortcuts=\"F2\"") |> should.be_true()
  string.contains(btn_html, "F2") |> should.be_true()

  let field_html =
    control.text_field("f1", "Valor", "", fn(s) { s })
    |> control.with_placeholder("0,00")
    |> control.with_error(Some("Obrigatorio"))
    |> control.view_field()
    |> element.to_string()

  string.contains(field_html, "aria-invalid=\"true\"") |> should.be_true()
  string.contains(field_html, "Obrigatorio") |> should.be_true()

  let dot_html =
    feedback.status_dot(status.Healthy, False) |> element.to_string()
  string.contains(dot_html, "bg-status-ok") |> should.be_true()
}

pub fn pdv_search_shows_kbd_when_empty_and_clear_when_filled_test() {
  let labels = i18n.pt_br()
  let empty_html =
    control.search_field("q1", "", fn(s) { s })
    |> control.with_search_shortcut("/")
    |> control.with_clear_label(labels.clear_search_aria)
    |> control.view_search()
    |> element.to_string()
  string.contains(empty_html, "<kbd") |> should.be_true()
  string.contains(empty_html, "/") |> should.be_true()

  let filled_html =
    control.search_field("q1", "coco", fn(s) { s })
    |> control.with_search_placeholder("Buscar...")
    |> control.with_search_shortcut("/")
    |> control.with_clear_label(labels.clear_search_aria)
    |> control.view_search()
    |> element.to_string()
  string.contains(filled_html, "Limpar busca") |> should.be_true()
  string.contains(filled_html, "pr-12") |> should.be_true()
}

pub fn pdv_catalog_stock_status_and_density_test() {
  let labels = i18n.pt_br()
  let out_html =
    catalog.card("sku-1", "Agua de Coco", "R$ 10,00", "add")
    |> catalog.with_stock(catalog.StockOut("Esgotado"))
    |> catalog.with_qty(1, "rem")
    |> catalog.view_card(labels)
    |> element.to_string()
  string.contains(out_html, "disabled") |> should.be_true()
  string.contains(out_html, "opacity-60") |> should.be_true()
  string.contains(out_html, "Esgotado") |> should.be_true()

  let low_card =
    catalog.card("sku-2", "Suco", "R$ 8,00", "add")
    |> catalog.with_stock(catalog.StockLow("2 rest."))
    |> catalog.with_qty(2, "rem")
  let grid_html =
    catalog.product_grid([low_card], density.Compact, labels)
    |> element.to_string()
  string.contains(grid_html, "xl:grid-cols-5") |> should.be_true()
  string.contains(grid_html, "2 rest.") |> should.be_true()
  string.contains(grid_html, "2x") |> should.be_true()
}

pub fn pdv_shell_and_navigation_compose_cleanly_test() {
  let labels = i18n.pt_br()
  let tabs = [
    navigation.NavItem("PDV", True, 0, icons.pos(18), "pos"),
    navigation.NavItem("Comandas", False, 3, icons.orders(18), "orders"),
  ]
  let cockpit =
    shell.split_cockpit(ui.text("Cat"), ui.text("Tkt"))
    |> shell.view_cockpit()
  let shell_html =
    shell.app_shell(
      navigation.header_bar(ui.text("Brand"), tabs, ui.text("Right"), labels),
      cockpit,
      navigation.bottom_nav(tabs, labels),
    )
    |> shell.view_shell()
    |> element.to_string()
  string.contains(shell_html, "bg-anchor-900") |> should.be_true()
  string.contains(shell_html, "aria-current=\"page\"") |> should.be_true()
  string.contains(shell_html, labels.main_nav_aria) |> should.be_true()

  let seg =
    navigation.segment_tab("Estoque", True, "stock")
    |> navigation.with_tab_count(4, theme.VariantWarning)
    |> navigation.with_tab_icon(icons.pos(14))
  let sw_html =
    navigation.section_switcher("Secoes", [seg]) |> element.to_string()
  string.contains(sw_html, "aria-selected=\"true\"") |> should.be_true()
  string.contains(sw_html, "4") |> should.be_true()
}

pub fn pdv_secondary_builders_smoke_test() {
  let labels = i18n.pt_br()
  let ex_html =
    ticket.extras("ex", "Extras", True, "tog")
    |> ticket.view_extras([ui.text("Obs")])
    |> element.to_string()
  string.contains(ex_html, "Extras") |> should.be_true()

  let tab =
    checkout.payment_tab("PIX", True, "pix")
    |> checkout.with_tab_shortcut("1")
  let pay_html = checkout.payment_selector([tab]) |> element.to_string()
  string.contains(pay_html, "<kbd") |> should.be_true()

  let _ =
    orders.card("Mesa 1", "Mesa", "R$ 20,00")
    |> orders.with_order_meta("2 itens")
    |> orders.view_card()
  let _ =
    cashier.shift_hero("Gaveta", "R$ 100,00")
    |> cashier.with_hero_subtitle("Turno")
    |> cashier.view_shift_hero()
  let _ =
    cashier.sale_card("V-01", "R$ 20,00")
    |> cashier.with_sale_voided(True)
    |> cashier.view_sale_card(labels)
  let r_html =
    receipt.dialog(True, "Loja", [receipt.ReceiptLine("1x Coco", "R$ 10,00")])
    |> receipt.with_badge("Offline")
    |> receipt.with_subtitle("Sub")
    |> receipt.with_meta("Meta")
    |> receipt.view()
    |> element.to_string()
  string.contains(r_html, "data-print=\"receipt\"") |> should.be_true()
  let _ =
    shell.drawer(drawer.Right, True, [ui.text("Sheet")]) |> shell.view_drawer()
  let _ =
    feedback.kpi("Total", "R$ 10,00")
    |> feedback.with_kpi_accent(theme.VariantSuccess)
    |> feedback.view_kpi()
}
