//// i18n Contract Test (ADR-0016):
//// Garante que `gbr_ui_pdv` v2.0 nao vaza strings hardcoded em portugues
//// quando renderizado com `i18n.en_us()`.

import gleam/list
import gleam/string
import gleeunit/should
import lustre/element

import gbr/ui/lustre as ui
import gbr/ui/pdv/cashier
import gbr/ui/pdv/catalog
import gbr/ui/pdv/control
import gbr/ui/pdv/i18n
import gbr/ui/pdv/icons
import gbr/ui/pdv/navigation
import gbr/ui/pdv/ticket

const forbidden_pt_fragments = [
  "Navegacao", "Abas", "Limpar busca", "Diminuir", "Aumentar", "Estornada",
  "Concluida", " un<", " un\"",
]

pub fn nav_and_controls_respect_en_us_labels_test() {
  let en = i18n.en_us()
  let tabs = [navigation.NavItem("POS", True, 0, icons.pos(16), "pos")]
  let nav_html =
    navigation.header_bar(ui.text("B"), tabs, ui.text("R"), en)
    |> element.to_string()
  let bnav_html = navigation.bottom_nav(tabs, en) |> element.to_string()
  let search_html =
    control.search_field("s", "tea", fn(v) { v })
    |> control.with_clear_label(en.clear_search_aria)
    |> control.view_search()
    |> element.to_string()
  let step_html =
    control.qty_stepper(2, "Tea", "dec", "inc")
    |> control.with_stepper_labels(en)
    |> control.view_stepper()
    |> element.to_string()
  let combined = string.join([nav_html, bnav_html, search_html, step_html], " ")
  assert_no_pt_leaks(combined)
  string.contains(combined, "Main navigation") |> should.be_true()
  string.contains(combined, "Clear search") |> should.be_true()
  string.contains(combined, "Decrease Tea") |> should.be_true()
}

pub fn domain_cards_respect_en_us_labels_test() {
  let en = i18n.en_us()
  let card_html =
    catalog.card("t1", "Tea", "$5.00", "add")
    |> catalog.with_qty(1, "rem")
    |> catalog.view_card(en)
    |> element.to_string()
  let line_html =
    ticket.line("Tea", "$5.00", "$10.00", 2, "dec", "inc")
    |> ticket.view_line(en)
    |> element.to_string()
  let ok_sale =
    cashier.sale_card("S1", "$10.00")
    |> cashier.view_sale_card(en)
    |> element.to_string()
  let void_sale =
    cashier.sale_card("S2", "$10.00")
    |> cashier.with_sale_voided(True)
    |> cashier.view_sale_card(en)
    |> element.to_string()
  let combined = string.join([card_html, line_html, ok_sale, void_sale], " ")
  assert_no_pt_leaks(combined)
  string.contains(combined, "Voided") |> should.be_true()
  string.contains(combined, "Completed") |> should.be_true()
  string.contains(combined, " ea") |> should.be_true()
}

fn assert_no_pt_leaks(html: String) -> Nil {
  list.each(forbidden_pt_fragments, fn(bad) {
    string.contains(html, bad) |> should.be_false()
  })
}
