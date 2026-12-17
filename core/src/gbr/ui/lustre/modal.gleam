//// GBR: UI Modal elemento visual.

import gleam/bool
import gleam/option.{type Option, None, Some}
import lustre/attribute

import lustre/element

import gbr/ui/lustre
import gbr/ui/lustre/token/display
import gbr/ui/theme

pub opaque type Model {
  Model(
    theme: theme.UITheme(lustre.UILustre),
    open: Bool,
    closed_by: Option(ClosedBy),
  )
}

/// Politica de fechamento nativo do dialogo.
pub type ClosedBy {
  ClosedAny
  ClosedRequest
}

pub fn new() {
  let theme =
    theme.new()
    |> theme.with_stacking(theme.StackModal |> Some)
    |> theme.with_stacking_to_tokens(fn(stack) {
      [display.stacking_token(stack)]
    })

  Model(theme:, open: False, closed_by: None)
}

/// Define se o modal esta aberto.
pub fn with_open(model: Model, open: Bool) -> Model {
  Model(..model, open:)
}

/// Alterna o estado aberto/fechado do modal.
pub fn toggle_open(model: Model) -> Model {
  with_open(model, !model.open)
}

/// Define a politica de fechamento do modal.
pub fn with_closed_by(model: Model, closed_by: ClosedBy) -> Model {
  Model(..model, closed_by: Some(closed_by))
}

/// Transforma o tema do elemento `<dialog>`.
pub fn with_theme(model: Model, map) -> Model {
  Model(..model, theme: map(model.theme))
}

pub fn view(model, a, e) {
  let Model(theme:, open:, closed_by:) = model

  use <- bool.guard(!open, element.none())

  let a = [attribute.open(True), closed_by_to_attribute(closed_by), ..a]

  lustre.dialog(theme, a, e)
}

// --- Internal

fn closed_by_to_attribute(
  closed_by: Option(ClosedBy),
) -> attribute.Attribute(message) {
  case closed_by {
    Some(ClosedAny) -> attribute.closedby("any")
    Some(ClosedRequest) -> attribute.closedby("closerequest")
    None -> attribute.closedby("none")
  }
}
