//// Unit tests for `gbr_ui_site` v2.0 (Builder API, A11y & SEO JSON-LD).

import gleam/option.{None, Some}
import gleam/string
import gleeunit
import gleeunit/should
import lustre/element

import gbr/ui/lustre as ui
import gbr/ui/site/action
import gbr/ui/site/cta
import gbr/ui/site/faq
import gbr/ui/site/features
import gbr/ui/site/hero
import gbr/ui/site/i18n
import gbr/ui/site/layout
import gbr/ui/site/legal
import gbr/ui/site/navigation
import gbr/ui/site/pricing
import gbr/ui/site/proof
import gbr/ui/site/recipe
import gbr/ui/site/seo
import gbr/ui/site/showcase

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn institutional_page_semantics_and_a11y_test() {
  let labels = i18n.pt_br()
  let nav_html =
    navigation.navbar(
      ui.text("Guarau.TI"),
      [navigation.NavLink("Planos", "#planos", False)],
      labels,
    )
    |> navigation.with_theme_toggle(False, "toggle")
    |> navigation.view_navbar()
    |> element.to_string()
  string.contains(nav_html, "<header") |> should.be_true()
  string.contains(nav_html, labels.site_nav_aria) |> should.be_true()

  let hero_html =
    hero.split("Venda sem ", "travar.", "Funciona offline.", ui.text("Preview"))
    |> hero.with_eyebrow("PDV Local-First")
    |> hero.with_actions(action.LinkAction("Comecar", "#planos", False), None)
    |> hero.with_trust_items(["Sem fidelidade"])
    |> hero.view_hero()
    |> element.to_string()
  string.contains(hero_html, "<h1") |> should.be_true()
  string.contains(hero_html, "gbr-gradient-text") |> should.be_true()
  string.contains(hero_html, "gbr-site-mesh") |> should.be_true()

  let faq_html =
    faq.faq_list(
      [faq.FaqItem("Funciona sem internet?", "Sim, 100% offline.")],
      labels,
    )
    |> element.to_string()
  string.contains(faq_html, "<details") |> should.be_true()
  string.contains(faq_html, "<summary") |> should.be_true()
}

pub fn pricing_toggle_and_table_test() {
  let labels = i18n.pt_br()
  let toggle_html =
    pricing.billing_toggle(pricing.Annual, "Mensal", "Anual", "-18%", "toggle")
    |> element.to_string()
  string.contains(toggle_html, "role=\"switch\"") |> should.be_true()
  string.contains(toggle_html, "aria-checked=\"true\"") |> should.be_true()

  let table_html =
    pricing.comparison_table(labels, ["Essencial", "Pro"], [
      pricing.ComparisonRow("Pix Offline", [
        pricing.CellIncluded,
        pricing.CellIncluded,
      ]),
      pricing.ComparisonRow("NFC-e", [
        pricing.CellExcluded,
        pricing.CellText("Opcional"),
      ]),
    ])
    |> element.to_string()
  string.contains(table_html, "Opcional") |> should.be_true()
  string.contains(table_html, labels.included_sr) |> should.be_true()
}

pub fn showcase_and_contrast_test() {
  let frame =
    showcase.device_frame(ui.text("Cockpit"))
    |> showcase.with_url_bar("app.guarauti.com.br")
    |> showcase.view_frame()
  let show_html =
    showcase.product_showcase("Tour", [
      showcase.tab("pdv", "PDV", True, "pdv", frame),
    ])
    |> element.to_string()
  string.contains(show_html, "role=\"tablist\"") |> should.be_true()
  string.contains(show_html, "role=\"tabpanel\"") |> should.be_true()
  string.contains(show_html, "app.guarauti.com.br") |> should.be_true()

  let contrast_html =
    features.contrast_grid(
      features.ContrastColumn("Antes", "Caiu a rede", "Fila parada", ["Erro"]),
      features.ContrastColumn("Depois", "Offline real", "Zero fila", [
        "SQLite",
      ]),
    )
    |> element.to_string()
  string.contains(contrast_html, "Caiu a rede") |> should.be_true()
  string.contains(contrast_html, "Offline real") |> should.be_true()
}

pub fn seo_escaping_and_schemas_test() {
  seo.escape_json("a \"b\"\nc\\d")
  |> should.equal("a \\\"b\\\"\\nc\\\\d")

  let ld_app =
    seo.json_ld_software_app(seo.SoftwareOfferMeta(
      name: "Guarau.TI \"PDV\"",
      description: "PDV offline",
      category: "BusinessApplication",
      operating_system: "Web, PWA",
      url: "https://guarauti.com.br",
      price: "89.00",
      currency: "BRL",
    ))
    |> element.to_string()
  string.contains(ld_app, "SoftwareApplication") |> should.be_true()
  string.contains(ld_app, "\\\"PDV\\\"") |> should.be_true()

  let ld_org =
    seo.json_ld_organization(seo.OrganizationMeta(
      name: "guarau.ti",
      url: "https://guarauti.com.br",
      logo_url: "https://guarauti.com.br/logotipo.png",
      description: "Sistemas locais",
      email: "contato@guarauti.com.br",
      telephone: "+55-11-93033-6597",
      locality: "Peruibe, SP",
    ))
    |> element.to_string()
  string.contains(ld_org, "Organization") |> should.be_true()

  let ld_faq =
    seo.json_ld_faq_page([faq.FaqItem("Offline?", "Sim.")])
    |> element.to_string()
  string.contains(ld_faq, "FAQPage") |> should.be_true()
}

pub fn shell_lead_and_legal_smoke_test() {
  let labels = i18n.pt_br()
  let form =
    cta.lead_form(
      "Solicitar",
      [
        cta.LeadText(
          "biz",
          "Empresa",
          "Nome",
          "",
          True,
          Some("Obrigatorio"),
          fn(v) { v },
        ),
      ],
      "Enviar",
      "submit",
    )
    |> cta.with_lead_consent("ok", False, ui.text("Aceito"), None, fn(_) {
      "toggle"
    })
    |> cta.view_lead_form()
  let page_html =
    layout.page_shell([
      layout.section("s")
      |> layout.with_tone(recipe.SurfaceTone)
      |> layout.with_grid_bg(True)
      |> layout.view_section([
        proof.metric_strip([proof.MetricItem("0ms", "Offline", "OPFS")]),
        form,
        legal.cookie_notice_bar("Aviso", "Politica", "#/cookies", "Ok", "ack"),
      ]),
    ])
    |> layout.with_skip_link(labels.skip_to_content)
    |> layout.view_shell()
    |> element.to_string()
  string.contains(page_html, "skip") |> should.be_false()
  string.contains(page_html, labels.skip_to_content) |> should.be_true()
  string.contains(page_html, "Obrigatorio") |> should.be_true()
  string.contains(page_html, "role=\"region\"") |> should.be_true()
}

pub fn lead_email_and_submitting_test() {
  let html =
    cta.lead_form(
      "Lista de Espera",
      [
        cta.LeadEmail(
          "wl-email",
          "E-mail",
          "voce@comercio.com.br",
          "",
          True,
          None,
          fn(v) { v },
        ),
      ],
      "Entrar",
      "submit",
    )
    |> cta.with_lead_submitting(True)
    |> cta.view_lead_form()
    |> element.to_string()
  string.contains(html, "type=\"email\"") |> should.be_true()
  string.contains(html, "autocomplete=\"email\"") |> should.be_true()
  string.contains(html, "inputmode=\"email\"") |> should.be_true()
  string.contains(html, "disabled") |> should.be_true()
}

pub fn optional_seo_fields_test() {
  let app_ld =
    seo.json_ld_software_app(seo.SoftwareOfferMeta(
      name: "PDV",
      description: "Offline",
      category: "BusinessApplication",
      operating_system: "Web",
      url: "https://guarauti.com.br",
      price: "",
      currency: "BRL",
    ))
    |> element.to_string()
  string.contains(app_ld, "\"offers\"") |> should.be_false()

  let org_ld =
    seo.json_ld_organization(seo.OrganizationMeta(
      name: "guarau.ti",
      url: "https://guarauti.com.br",
      logo_url: "https://guarauti.com.br/logotipo.png",
      description: "Local",
      email: "contato@guarauti.com.br",
      telephone: "",
      locality: "Peruibe, SP",
    ))
    |> element.to_string()
  string.contains(org_ld, "\"telephone\"") |> should.be_false()
}
