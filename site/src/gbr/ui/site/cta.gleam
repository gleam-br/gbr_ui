//// GBR: UI Site CTA — Banner final, formulario dinamico e botao flutuante.

import gleam/list
import gleam/option.{type Option, None, Some}

import lustre/attribute as attr
import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/headless/button
import gbr/ui/headless/input
import gbr/ui/headless/select
import gbr/ui/headless/textarea
import gbr/ui/lustre as ui
import gbr/ui/site/action.{type SiteAction}
import gbr/ui/site/icons
import gbr/ui/site/recipe
import gbr/ui/theme

/// Configuracao pipeavel do banner final de alta conversao (`anchor-900`).
pub opaque type Banner(msg) {
  Banner(
    eyebrow: Option(String),
    heading: String,
    subtitle: String,
    primary: SiteAction(msg),
    secondary: Option(SiteAction(msg)),
  )
}

pub fn banner(
  heading: String,
  subtitle: String,
  primary: SiteAction(msg),
) -> Banner(msg) {
  Banner(
    eyebrow: None,
    heading: heading,
    subtitle: subtitle,
    primary: primary,
    secondary: None,
  )
}

pub fn with_banner_eyebrow(b: Banner(msg), eyebrow: String) -> Banner(msg) {
  Banner(..b, eyebrow: Some(eyebrow))
}

pub fn with_banner_secondary(
  b: Banner(msg),
  secondary: SiteAction(msg),
) -> Banner(msg) {
  Banner(..b, secondary: Some(secondary))
}

pub fn view_banner(b: Banner(msg)) -> Element(msg) {
  let eyebrow_el = render_banner_eyebrow(b.eyebrow)
  let actions = render_banner_actions(b.primary, b.secondary)
  let wrap = "flex flex-col items-center text-center gap-5 max-w-2xl mx-auto"
  let sub = "text-base sm:text-lg text-anchor-muted text-pretty"
  ui.div(recipe.cta_banner_theme(), [], [
    ui.div(ui.styled(wrap), [], [
      eyebrow_el,
      ui.h2(ui.styled("text-3xl sm:text-4xl font-extrabold text-balance"), [], [
        text(b.heading),
      ]),
      ui.p(ui.styled(sub), [], [text(b.subtitle)]),
      actions,
    ]),
  ])
}

fn render_banner_eyebrow(eyebrow: Option(String)) -> Element(msg) {
  case eyebrow {
    None -> element.none()
    Some(e) ->
      ui.span(
        ui.styled(
          "rounded-full border border-anchor-ink/20 bg-anchor-ink/10 "
          <> "px-3 py-1 text-xs font-semibold text-anchor-ink",
        ),
        [],
        [text(e)],
      )
  }
}

fn render_banner_actions(
  primary: SiteAction(msg),
  secondary: Option(SiteAction(msg)),
) -> Element(msg) {
  let p_el =
    action.cta(primary)
    |> action.variant(theme.VariantPrimary)
    |> action.appearance(theme.AppearanceFilled)
    |> action.size(theme.SizeLg)
    |> action.trailing_icon(icons.arrow_cta(18))
    |> action.view([])
  let s_el = case secondary {
    None -> element.none()
    Some(act) ->
      action.cta(act)
      |> action.variant(theme.VariantDefault)
      |> action.appearance(theme.AppearanceLight)
      |> action.size(theme.SizeLg)
      |> action.view([])
  }
  ui.div(
    ui.styled("flex flex-wrap items-center justify-center gap-3 pt-2"),
    [],
    [p_el, s_el],
  )
}

/// Opcao tipada de campo select.
pub type SelectOpt {
  SelectOpt(value: String, label: String)
}

/// Campo dinamico zero-hardcoded do formulario de captura de lead.
pub type LeadField(msg) {
  LeadText(
    id: String,
    label: String,
    placeholder: String,
    value: String,
    required: Bool,
    error: Option(String),
    on_input: fn(String) -> msg,
  )
  LeadEmail(
    id: String,
    label: String,
    placeholder: String,
    value: String,
    required: Bool,
    error: Option(String),
    on_input: fn(String) -> msg,
  )
  LeadTel(
    id: String,
    label: String,
    placeholder: String,
    value: String,
    required: Bool,
    error: Option(String),
    on_input: fn(String) -> msg,
  )
  LeadSelect(
    id: String,
    label: String,
    options: List(SelectOpt),
    selected: String,
    on_change: fn(String) -> msg,
  )
  LeadTextarea(
    id: String,
    label: String,
    placeholder: String,
    value: String,
    rows: Int,
    on_input: fn(String) -> msg,
  )
}

type ConsentConfig(msg) {
  ConsentConfig(
    id: String,
    checked: Bool,
    label: Element(msg),
    error: Option(String),
    on_toggle: fn(Bool) -> msg,
  )
}

/// Configuracao pipeavel do formulario comercial de captura de lead.
pub opaque type LeadForm(msg) {
  LeadForm(
    badge: Option(String),
    heading: String,
    subtitle: Option(String),
    fields: List(LeadField(msg)),
    consent: Option(ConsentConfig(msg)),
    submit_label: String,
    submitting: Bool,
    on_submit: msg,
    feedback: Element(msg),
  )
}

pub fn lead_form(
  heading: String,
  fields: List(LeadField(msg)),
  submit_label: String,
  on_submit: msg,
) -> LeadForm(msg) {
  LeadForm(
    badge: None,
    heading: heading,
    subtitle: None,
    fields: fields,
    consent: None,
    submit_label: submit_label,
    submitting: False,
    on_submit: on_submit,
    feedback: element.none(),
  )
}

pub fn with_lead_badge(f: LeadForm(msg), badge: String) -> LeadForm(msg) {
  LeadForm(..f, badge: Some(badge))
}

pub fn with_lead_subtitle(f: LeadForm(msg), subtitle: String) -> LeadForm(msg) {
  LeadForm(..f, subtitle: Some(subtitle))
}

pub fn with_lead_consent(
  f: LeadForm(msg),
  id: String,
  checked: Bool,
  label: Element(msg),
  error: Option(String),
  on_toggle: fn(Bool) -> msg,
) -> LeadForm(msg) {
  LeadForm(
    ..f,
    consent: Some(ConsentConfig(id, checked, label, error, on_toggle)),
  )
}

pub fn with_lead_feedback(
  f: LeadForm(msg),
  feedback: Element(msg),
) -> LeadForm(msg) {
  LeadForm(..f, feedback: feedback)
}

pub fn with_lead_submitting(
  f: LeadForm(msg),
  submitting: Bool,
) -> LeadForm(msg) {
  LeadForm(..f, submitting: submitting)
}

pub fn view_lead_form(f: LeadForm(msg)) -> Element(msg) {
  let badge_el = case f.badge {
    None -> element.none()
    Some(b) ->
      ui.div(ui.styled("self-start"), [], [
        ui.span(recipe.badge_theme(theme.VariantPrimary), [], [text(b)]),
      ])
  }
  let sub_el = case f.subtitle {
    None -> element.none()
    Some(s) -> ui.p(ui.styled("text-sm text-ink-muted"), [], [text(s)])
  }
  let consent_el = case f.consent {
    None -> element.none()
    Some(c) -> render_consent(c)
  }
  let fields_el =
    ui.div(
      ui.styled("flex flex-col gap-4"),
      [],
      list.map(f.fields, render_field),
    )
  ui.form(
    recipe.bento_card_theme(False),
    [event.on_submit(fn(_) { f.on_submit })],
    [
      badge_el,
      ui.h3(ui.styled("text-2xl font-extrabold text-ink"), [], [
        text(f.heading),
      ]),
      sub_el,
      fields_el,
      consent_el,
      render_submit_button(f.submit_label, f.submitting),
      f.feedback,
    ],
  )
}

fn render_submit_button(label: String, submitting: Bool) -> Element(msg) {
  let btn_state = case submitting {
    True -> theme.StateDisabled
    False -> theme.StateIdle
  }
  button.submit()
  |> button.with_theme(fn(_) {
    recipe.cta_button_theme(
      theme.VariantPrimary,
      theme.AppearanceFilled,
      theme.SizeLg,
      btn_state,
    )
    |> theme.append_tokens([ui.Class("w-full")])
  })
  |> button.view([], [text(label), icons.arrow_cta(18)])
}

/// Botao flutuante discreto para atendimento e venda direta.
pub fn floating_action(
  act: SiteAction(msg),
  aria_label: String,
  icon: Element(msg),
) -> Element(msg) {
  let wrap_cls = "fixed bottom-5 right-5 z-40"
  ui.div(ui.styled(wrap_cls), [], [
    action.cta(act)
    |> action.variant(theme.VariantPrimary)
    |> action.appearance(theme.AppearanceFilled)
    |> action.size(theme.SizeMd)
    |> action.leading_icon(icon)
    |> action.view([attr.attribute("aria-label", aria_label)]),
  ])
}

fn render_field(field: LeadField(msg)) -> Element(msg) {
  case field {
    LeadText(id, label, ph, val, req, err, on_val) ->
      render_input_field(
        input.text(id),
        id,
        label,
        ph,
        val,
        req,
        err,
        [],
        on_val,
      )
    LeadEmail(id, label, ph, val, req, err, on_val) ->
      render_input_field(
        input.email(id),
        id,
        label,
        ph,
        val,
        req,
        err,
        [attr.autocomplete("email"), attr.attribute("inputmode", "email")],
        on_val,
      )
    LeadTel(id, label, ph, val, req, err, on_val) ->
      render_input_field(
        input.tel(id),
        id,
        label,
        ph,
        val,
        req,
        err,
        [],
        on_val,
      )
    LeadSelect(id, label, opts, selected, on_change) ->
      render_select_field(id, label, opts, selected, on_change)
    LeadTextarea(id, label, ph, val, rows, on_val) ->
      render_textarea_field(id, label, ph, val, rows, on_val)
  }
}

fn render_input_field(
  model: input.Model,
  id: String,
  label: String,
  placeholder: String,
  val: String,
  req: Bool,
  err: Option(String),
  extra_attrs: List(attr.Attribute(msg)),
  on_val: fn(String) -> msg,
) -> Element(msg) {
  let attrs =
    list.append(
      [attr.placeholder(placeholder), event.on_input(on_val)],
      extra_attrs,
    )
  let control =
    model
    |> input.with_value(val)
    |> input.with_required(req)
    |> input.with_invalid(option.is_some(err))
    |> input.with_theme(fn(_) { recipe.input_theme() })
    |> input.view(attrs)
  wrap_field(id, label, err, control)
}

fn render_select_field(
  id: String,
  label: String,
  opts: List(SelectOpt),
  selected: String,
  on_change: fn(String) -> msg,
) -> Element(msg) {
  let items =
    list.map(opts, fn(o) { select.item(o.value, o.label, o.value == selected) })
  let control =
    select.new(id)
    |> select.with_options(items)
    |> select.with_theme(fn(_) { recipe.input_theme() })
    |> select.view([event.on_input(on_change)])
  wrap_field(id, label, None, control)
}

fn render_textarea_field(
  id: String,
  label: String,
  placeholder: String,
  val: String,
  rows: Int,
  on_val: fn(String) -> msg,
) -> Element(msg) {
  let control =
    textarea.new(id)
    |> textarea.with_value(val)
    |> textarea.with_rows(rows)
    |> textarea.with_theme(fn(_) {
      recipe.input_theme()
      |> theme.append_tokens([ui.Class("py-2.5")])
    })
    |> textarea.view([attr.placeholder(placeholder), event.on_input(on_val)])
  wrap_field(id, label, None, control)
}

fn wrap_field(
  id: String,
  label: String,
  err: Option(String),
  control: Element(msg),
) -> Element(msg) {
  let err_el = case err {
    None -> element.none()
    Some(msg_text) ->
      ui.p(
        ui.styled("text-xs font-medium text-danger-ink"),
        [attr.attribute("role", "alert")],
        [text(msg_text)],
      )
  }
  ui.div(ui.styled("flex flex-col gap-1.5"), [], [
    ui.label(ui.styled("text-sm font-semibold text-ink"), [attr.for(id)], [
      text(label),
    ]),
    control,
    err_el,
  ])
}

fn render_consent(c: ConsentConfig(msg)) -> Element(msg) {
  let err_el = case c.error {
    None -> element.none()
    Some(msg_text) ->
      ui.p(
        ui.styled("text-xs font-medium text-danger-ink"),
        [attr.attribute("role", "alert")],
        [text(msg_text)],
      )
  }
  let box =
    input.checkbox(c.id, Some(c.checked))
    |> input.with_invalid(option.is_some(c.error))
    |> input.with_theme(fn(_) {
      ui.styled("mt-1 size-4 shrink-0 rounded border-border accent-brand-600")
    })
    |> input.view([event.on_check(c.on_toggle)])
  ui.div(ui.styled("flex flex-col gap-1.5"), [], [
    ui.label(
      ui.styled(
        "flex items-start gap-2.5 text-xs text-ink-muted leading-relaxed "
        <> "cursor-pointer",
      ),
      [attr.for(c.id)],
      [box, ui.span(theme.new(), [], [c.label])],
    ),
    err_el,
  ])
}
