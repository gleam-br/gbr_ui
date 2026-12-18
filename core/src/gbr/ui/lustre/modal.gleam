//// GBR: UI Modal elemento visual headless (`<dialog>`).

import gleam/bool
import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/lustre/token/display
import gbr/ui/theme.{type Recipe, type UITheme}

pub opaque type Model {
  Model(theme: UITheme(UILustre), open: Bool, closed_by: Option(ClosedBy))
}

/// Politica de fechamento nativo do dialogo.
pub type ClosedBy {
  ClosedAny
  ClosedRequest
}

pub fn new() -> Model {
  let base_theme =
    theme.new()
    |> theme.with_stacking(Some(theme.StackModal))
    |> theme.with_stacking_to_tokens(fn(stack) {
      [display.stacking_token(stack)]
    })

  Model(theme: base_theme, open: False, closed_by: None)
}

pub fn with_open(model: Model, open: Bool) -> Model {
  Model(..model, open:)
}

pub fn toggle_open(model: Model) -> Model {
  with_open(model, !model.open)
}

pub fn with_closed_by(model: Model, closed_by: ClosedBy) -> Model {
  Model(..model, closed_by: Some(closed_by))
}

pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.with_recipe(model.theme, recipe))
}

pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(theme:, open:, closed_by:) = model

  use <- bool.guard(!open, element.none())

  let all_attrs = [
    attribute.open(True),
    attribute.attribute("aria-modal", "true"),
    closed_by_to_attribute(closed_by),
    ..attrs
  ]

  lustre.dialog(theme, all_attrs, children)
}

// --- Internal ---------------------------------------------------------------

fn closed_by_to_attribute(closed_by: Option(ClosedBy)) -> Attribute(msg) {
  case closed_by {
    Some(ClosedAny) -> attribute.closedby("any")
    Some(ClosedRequest) -> attribute.closedby("closerequest")
    None -> attribute.closedby("none")
  }
}
