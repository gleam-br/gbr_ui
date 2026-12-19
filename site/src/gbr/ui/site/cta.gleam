//// GBR: UI Site CTA — Banner final, captura de lead e botao flutuante.

import gleam/option

import lustre/attribute as attr
import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/headless/button
import gbr/ui/headless/input
import gbr/ui/lustre as ui
import gbr/ui/site/icons
import gbr/ui/site/recipe
import gbr/ui/theme

/// Banner final de alta conversao em superficie `anchor-900`.
pub fn cta_banner(
  heading: String,
  subtitle: String,
  primary_label: String,
  primary_href: String,
  secondary_el: Element(msg),
) -> Element(msg) {
  let primary_cta =
    button.link(primary_href, option.None)
    |> button.with_theme(fn(_) {
      recipe.cta_button_theme(
        theme.VariantPrimary,
        theme.AppearanceFilled,
        theme.SizeLg,
        theme.StateIdle,
      )
    })
    |> button.view([], [text(primary_label), icons.arrow_cta(18)])

  let inner_cls =
    "flex flex-col items-center text-center gap-5 max-w-2xl mx-auto"
  let sub_cls = "text-base sm:text-lg text-anchor-muted text-pretty"
  ui.div(recipe.cta_banner_theme(), [], [
    ui.div(ui.styled(inner_cls), [], [
      ui.h2(ui.styled("text-3xl sm:text-4xl font-extrabold text-balance"), [], [
        text(heading),
      ]),
      ui.p(ui.styled(sub_cls), [], [text(subtitle)]),
      ui.div(
        ui.styled("flex flex-wrap items-center justify-center gap-3 pt-2"),
        [],
        [primary_cta, secondary_el],
      ),
    ]),
  ])
}

/// Formulario enxuto de captura de lead comercial para venda direta.
pub fn lead_capture_card(
  heading: String,
  name_val: String,
  contact_val: String,
  submit_label: String,
  on_name: fn(String) -> msg,
  on_contact: fn(String) -> msg,
  on_submit: msg,
) -> Element(msg) {
  let name_input =
    lead_input("lead-name", "Nome do seu comercio", name_val, on_name)
  let contact_input =
    lead_input("lead-contact", "WhatsApp ou e-mail", contact_val, on_contact)
  let submit_btn =
    button.submit()
    |> button.with_theme(fn(_) {
      recipe.cta_button_theme(
        theme.VariantPrimary,
        theme.AppearanceFilled,
        theme.SizeLg,
        theme.StateIdle,
      )
      |> theme.append_tokens([ui.Class("w-full")])
    })
    |> button.view([], [text(submit_label)])

  ui.form(
    recipe.bento_card_theme(False),
    [event.on_submit(fn(_) { on_submit })],
    [
      ui.h3(ui.styled("text-xl font-bold text-ink"), [], [text(heading)]),
      name_input,
      contact_input,
      submit_btn,
    ],
  )
}

/// Botao flutuante discreto para atendimento e venda direta.
pub fn floating_sales_button(
  href: String,
  aria_label: String,
  label: String,
) -> Element(msg) {
  button.link(href, option.Some("_blank"))
  |> button.with_theme(fn(_) {
    recipe.cta_button_theme(
      theme.VariantPrimary,
      theme.AppearanceFilled,
      theme.SizeMd,
      theme.StateIdle,
    )
    |> theme.append_tokens([
      ui.Class("fixed bottom-5 right-5 z-40 rounded-full shadow-lg"),
    ])
  })
  |> button.view(
    [
      attr.attribute("aria-label", aria_label),
      attr.attribute("rel", "noopener noreferrer"),
    ],
    [icons.direct_chat(18), text(label)],
  )
}

fn lead_input(
  id: String,
  placeholder: String,
  val: String,
  on_val: fn(String) -> msg,
) -> Element(msg) {
  input.text(id)
  |> input.with_value(val)
  |> input.with_required(True)
  |> input.with_theme(fn(_) { recipe.input_theme() })
  |> input.view([
    attr.placeholder(placeholder),
    attr.attribute("aria-label", placeholder),
    event.on_input(on_val),
  ])
}
