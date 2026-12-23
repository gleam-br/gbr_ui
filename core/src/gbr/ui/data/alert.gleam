//// GBR: UI Data Alert — Aviso semantico (`role="status"` ou `role="alert"`).

import gleam/bool

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Severidade ARIA do alerta.
pub type Severity {
  Status
  Alert
}

/// Modelo do alerta headless.
pub opaque type Model {
  Model(open: Bool, severity: Severity, theme: UITheme(UILustre))
}

/// Cria alerta visivel com `role="status"`.
pub fn new() -> Model {
  Model(open: True, severity: Status, theme: theme.new())
}

/// Define visibilidade do alerta.
pub fn with_open(model: Model, open: Bool) -> Model {
  Model(..model, open:)
}

/// Define severidade (`Status` ou `Alert`).
pub fn with_severity(model: Model, severity: Severity) -> Model {
  Model(..model, severity:)
}

/// Transforma o tema do alerta.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

/// Mescla uma receita visual ao alerta.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

/// Renderiza o alerta com papel ARIA adequado.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(open:, severity:, theme:) = model
  use <- bool.guard(!open, element.none())

  let role_name = case severity {
    Status -> "status"
    Alert -> "alert"
  }
  lustre.div(theme, [attribute.attribute("role", role_name), ..attrs], children)
}
