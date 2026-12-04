//// 🎛️ UI Lustre Button

import gbr/ui/theme
import gleam/option.{type Option}

import lustre/attribute as a
import lustre/element as el

import gbr/ui/lustre

/// Dados do botão.
pub opaque type Model {
  Model(kind: Kind, theme: theme.UITheme(lustre.UILustre))
}

/// Tipo do botão.
pub type Kind {
  Submit
  Normal
  Reset
  Link(href: String, target: Option(String))
}

/// Cria um botão baseado no tipo.
pub fn new(kind) {
  Model(kind:, theme: theme.new())
}

/// Cria um botão do tipo normal 'button'.
pub fn normal() {
  new(Normal)
}

/// Cria um botão do tipo 'submit'.
pub fn submit() {
  new(Submit)
}

/// Cria um botão do tipo 'reset'.
pub fn reset() {
  new(Reset)
}

/// Cria um botão do tipo link `html.a`.
pub fn link(href, target) {
  new(Link(href:, target:))
}

/// Altera o tipo do botão.
pub fn with_type(model, kind) {
  Model(..model, kind:)
}

/// Transforma o tema.
pub fn with_theme(model, transform) {
  Model(..model, theme: model.theme |> transform)
}

/// Visualizar um botão temático.
pub fn view(
  button,
  attributes attributes: List(a.Attribute(msg)),
  elements elements: List(el.Element(msg)),
) -> el.Element(msg) {
  let Model(kind:, theme:) = button
  case kind {
    Link(href:, target:) -> view_link(theme, href, target, attributes, elements)
    _ -> {
      let type_ = kind_to_string(kind)
      let attributes = [a.type_(type_), ..attributes]

      lustre.button(theme, attributes, elements)
    }
  }
}

// --- Internal ----------------------------------------------------------------

fn view_link(theme, href, target, attributes, elements) {
  let attributes = [
    a.href(href),
    a.attribute("role", "link"),
    target
      |> option.map(a.target)
      |> option.unwrap(a.none()),
    ..attributes
  ]

  lustre.a(theme, attributes, elements)
}

fn kind_to_string(button: Kind) -> String {
  case button {
    Submit -> "submit"
    Reset -> "reset"
    _ -> "button"
  }
}
