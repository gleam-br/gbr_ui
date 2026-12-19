//// i18n Contract Test (ADR-0017):
//// Garante que `gbr_ui_site` v2.0 nao vaza strings hardcoded em portugues
//// quando renderizado com `i18n.en_us()`.

import gleam/list
import gleam/option.{None}
import gleam/string
import gleeunit/should
import lustre/element

import gbr/ui/lustre as ui
import gbr/ui/site/cta
import gbr/ui/site/faq
import gbr/ui/site/i18n
import gbr/ui/site/layout
import gbr/ui/site/legal
import gbr/ui/site/navigation
import gbr/ui/site/pricing

const forbidden_nav = [
  "Navegacao", "Menu mobile", "Pular para", "Documentos legais",
]

const forbidden_body = [
  "Recurso", "Nome do seu", "WhatsApp", "Incluido", "Nao incluido",
  "Perguntas frequentes",
]

pub fn nav_and_shell_respect_en_us_labels_test() {
  let en = i18n.en_us()
  let link = navigation.NavLink("Pricing", "#pricing", False)
  let nav_html =
    navigation.navbar(ui.text("Brand"), [link], en)
    |> navigation.with_theme_toggle(False, "theme")
    |> navigation.with_mobile_trigger("open")
    |> navigation.view_navbar()
    |> element.to_string()
  let drawer_html =
    navigation.mobile_drawer(True, [link], "close", en)
    |> navigation.view_drawer()
    |> element.to_string()
  let shell_html =
    layout.page_shell([])
    |> layout.with_skip_link(en.skip_to_content)
    |> layout.view_shell()
    |> element.to_string()
  let combined = string.join([nav_html, drawer_html, shell_html], " ")
  assert_no_pt_leaks(combined)
  string.contains(combined, "Primary site navigation") |> should.be_true()
  string.contains(combined, "Mobile menu") |> should.be_true()
  string.contains(combined, "Skip to main content") |> should.be_true()
}

pub fn content_modules_respect_en_us_labels_test() {
  let en = i18n.en_us()
  let table_html =
    pricing.comparison_table(en, ["Starter", "Pro"], [
      pricing.ComparisonRow("Offline", [
        pricing.CellIncluded,
        pricing.CellExcluded,
      ]),
    ])
    |> element.to_string()
  let faq_html =
    faq.faq_list([faq.FaqItem("Offline?", "Yes.")], en)
    |> element.to_string()
  let form_html =
    cta.lead_form(
      "Talk to us",
      [cta.LeadText("name", "Company", "Acme", "", True, None, fn(v) { v })],
      "Send",
      "go",
    )
    |> cta.view_lead_form()
    |> element.to_string()
  let legal_html =
    legal.legal_page("Terms", "2026-12-19", [], en)
    |> legal.with_legal_tabs([legal.LegalDocTab("Privacy", "#/privacy", False)])
    |> legal.view_legal()
    |> element.to_string()
  let combined = string.join([table_html, faq_html, form_html, legal_html], " ")
  assert_no_pt_leaks(combined)
  string.contains(combined, "Feature") |> should.be_true()
  string.contains(combined, "Legal documents") |> should.be_true()
}

fn assert_no_pt_leaks(html: String) -> Nil {
  list.append(forbidden_nav, forbidden_body)
  |> list.each(fn(bad) { string.contains(html, bad) |> should.be_false() })
}
