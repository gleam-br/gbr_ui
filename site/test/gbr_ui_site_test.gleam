//// Unit tests for `gbr_ui_site` v1.0 (A11y, semantic HTML5 & SEO JSON-LD).

import gleam/string
import gleeunit
import gleeunit/should
import lustre/element

import gbr/ui/lustre as ui
import gbr/ui/site/cta
import gbr/ui/site/faq
import gbr/ui/site/features
import gbr/ui/site/hero
import gbr/ui/site/layout
import gbr/ui/site/legal
import gbr/ui/site/navigation
import gbr/ui/site/pricing
import gbr/ui/site/proof
import gbr/ui/site/seo
import gbr/ui/site/showcase

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn institutional_page_semantics_and_a11y_test() {
  let nav_html =
    navigation.navbar(
      ui.text("Guarau.TI"),
      [navigation.NavLink("Planos", "#planos", False)],
      [],
    )
    |> element.to_string()
  string.contains(nav_html, "<header") |> should.be_true()
  string.contains(nav_html, "aria-label=\"Navegacao do site\"")
  |> should.be_true()

  let hero_html =
    hero.hero_centered(
      "PDV Local-First",
      "Venda sem ",
      "travar.",
      "Funciona offline.",
      [hero.ActionLink("Comecar", "#planos", True)],
      ["Sem fidelidade"],
      element.none(),
    )
    |> element.to_string()
  string.contains(hero_html, "<h1") |> should.be_true()
  string.contains(hero_html, "gbr-gradient-text") |> should.be_true()

  let faq_html =
    faq.faq_list([faq.FaqItem("Funciona sem internet?", "Sim, 100% offline.")])
    |> element.to_string()
  string.contains(faq_html, "<details") |> should.be_true()
  string.contains(faq_html, "<summary") |> should.be_true()
}

pub fn pricing_showcase_and_seo_test() {
  let toggle_html =
    pricing.billing_toggle(pricing.Annual, "Mensal", "Anual", "-20%", "toggle")
    |> element.to_string()
  string.contains(toggle_html, "role=\"switch\"") |> should.be_true()
  string.contains(toggle_html, "aria-checked=\"true\"") |> should.be_true()

  let show_html =
    showcase.product_showcase("Tour", [
      showcase.ShowcaseTab("pdv", "PDV", True, ui.text("Cockpit"), "pdv"),
    ])
    |> element.to_string()
  string.contains(show_html, "role=\"tablist\"") |> should.be_true()
  string.contains(show_html, "role=\"tabpanel\"") |> should.be_true()

  let ld_html =
    seo.json_ld_software_app(seo.SoftwareOfferMeta(
      name: "Guarau.TI PDV",
      description: "PDV offline",
      category: "BusinessApplication",
      url: "https://guarauti.com.br",
      price_brl: "89.00",
    ))
    |> element.to_string()
  string.contains(ld_html, "application/ld+json") |> should.be_true()
  string.contains(ld_html, "SoftwareApplication") |> should.be_true()
}

pub fn site_sections_smoke_test() {
  let _ =
    layout.page_shell([
      layout.section_band("recursos", layout.SurfaceTone, [
        features.feature_grid([]),
        proof.metric_strip([proof.MetricItem("24h", "Implantacao")]),
        proof.testimonial_grid([
          proof.TestimonialItem("Excelente!", "Joao", "Quiosque"),
        ]),
        cta.cta_banner(
          "Pronto?",
          "Comece hoje.",
          "Assinar",
          "#p",
          element.none(),
        ),
        legal.legal_page("Termos", "2026-12-19", [
          legal.LegalSection("1. Objeto", ["Uso do SaaS."]),
        ]),
      ]),
    ])
  Nil
}
