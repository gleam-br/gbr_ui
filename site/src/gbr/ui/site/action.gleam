//// GBR: UI Site Action — ADT unificado de acoes e Builder `CtaButton`.

import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute} as attr
import lustre/element.{type Element, text}
import lustre/event

import gbr/ui/headless/button
import gbr/ui/lustre
import gbr/ui/site/recipe
import gbr/ui/theme.{type UIAppearance, type UISize, type UIVariant}

/// Acao institucional unificada: link interno/externo ou mensagem MVU.
pub type SiteAction(msg) {
  LinkAction(label: String, href: String, external: Bool)
  MsgAction(label: String, on_click: msg)
}

/// Configuracao pipeavel de botao CTA sobre `gbr/ui/headless/button`.
pub opaque type CtaButton(msg) {
  CtaButton(
    action: SiteAction(msg),
    variant: UIVariant,
    appearance: UIAppearance,
    size: UISize,
    full_width: Bool,
    leading: Option(Element(msg)),
    trailing: Option(Element(msg)),
  )
}

/// Cria um CTA com padrao `Primary`, `Filled`, `SizeMd`.
pub fn cta(action: SiteAction(msg)) -> CtaButton(msg) {
  CtaButton(
    action: action,
    variant: theme.VariantPrimary,
    appearance: theme.AppearanceFilled,
    size: theme.SizeMd,
    full_width: False,
    leading: None,
    trailing: None,
  )
}

pub fn variant(b: CtaButton(msg), v: UIVariant) -> CtaButton(msg) {
  CtaButton(..b, variant: v)
}

pub fn appearance(b: CtaButton(msg), a: UIAppearance) -> CtaButton(msg) {
  CtaButton(..b, appearance: a)
}

pub fn size(b: CtaButton(msg), s: UISize) -> CtaButton(msg) {
  CtaButton(..b, size: s)
}

pub fn full_width(b: CtaButton(msg), is_full: Bool) -> CtaButton(msg) {
  CtaButton(..b, full_width: is_full)
}

pub fn leading_icon(b: CtaButton(msg), icon: Element(msg)) -> CtaButton(msg) {
  CtaButton(..b, leading: Some(icon))
}

pub fn trailing_icon(b: CtaButton(msg), icon: Element(msg)) -> CtaButton(msg) {
  CtaButton(..b, trailing: Some(icon))
}

/// Renderiza o CTA como `<a>` ou `<button>` preservando acessibilidade.
pub fn view(
  b: CtaButton(msg),
  extra_attrs: List(Attribute(msg)),
) -> Element(msg) {
  let base_theme =
    recipe.cta_button_theme(b.variant, b.appearance, b.size, theme.StateIdle)
  let themed = case b.full_width {
    True -> theme.append_tokens(base_theme, [lustre.Class("w-full")])
    False -> base_theme
  }
  let children = build_children(b.leading, action_label(b.action), b.trailing)
  case b.action {
    LinkAction(_, href, True) ->
      button.link(href, Some("_blank"))
      |> button.with_theme(fn(_) { themed })
      |> button.view(
        [attr.attribute("rel", "noopener noreferrer"), ..extra_attrs],
        children,
      )
    LinkAction(_, href, False) ->
      button.link(href, None)
      |> button.with_theme(fn(_) { themed })
      |> button.view(extra_attrs, children)
    MsgAction(_, on_click) ->
      button.normal()
      |> button.with_theme(fn(_) { themed })
      |> button.view([event.on_click(on_click), ..extra_attrs], children)
  }
}

/// Extrai o rotulo textual de uma `SiteAction`.
pub fn action_label(action: SiteAction(msg)) -> String {
  case action {
    LinkAction(label, _, _) | MsgAction(label, _) -> label
  }
}

fn build_children(
  leading: Option(Element(msg)),
  label: String,
  trailing: Option(Element(msg)),
) -> List(Element(msg)) {
  let with_lead = case leading {
    Some(icon) -> [icon, text(label)]
    None -> [text(label)]
  }
  case trailing {
    Some(icon) -> [element.fragment(with_lead), icon]
    None -> with_lead
  }
}
