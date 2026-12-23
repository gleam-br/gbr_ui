//// GBR: UI Headless Dialog — Dialogo modal semantico (`<dialog>`).

import gleam/bool
import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/lustre/token/display
import gbr/ui/theme.{type Recipe, type UITheme}

/// Politica de fechamento nativo do dialogo.
pub type ClosedBy {
  ClosedAny
  ClosedRequest
}

/// Modelo do dialogo modal headless.
pub opaque type Model {
  Model(
    theme: UITheme(UILustre),
    open: Bool,
    closed_by: Option(ClosedBy),
    labelled_by: Option(String),
  )
}

/// Cria novo dialogo modal preservando stacking `StackModal`.
pub fn new() -> Model {
  let structural =
    theme.recipe_new()
    |> theme.recipe_stacking(fn(stack) { [display.stacking_token(stack)] })

  let base_theme =
    theme.from_recipe(structural)
    |> theme.with_stacking(Some(theme.StackModal))

  Model(theme: base_theme, open: False, closed_by: None, labelled_by: None)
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

pub fn with_labelled_by(model: Model, id: String) -> Model {
  Model(..model, labelled_by: Some(id))
}

pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

/// Mescla uma receita visual preservando `StackModal` e stacking estrutural.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

/// Renderiza o `<dialog>` quando `open` for `True`.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(theme:, open:, closed_by:, labelled_by:) = model

  use <- bool.guard(!open, element.none())

  let label_attr =
    labelled_by
    |> option.map(attribute.attribute("aria-labelledby", _))
    |> option.unwrap(attribute.none())

  let all_attrs = [
    attribute.open(True),
    attribute.attribute("aria-modal", "true"),
    label_attr,
    closed_by_to_attribute(closed_by),
    ..attrs
  ]

  lustre.dialog(theme, all_attrs, children)
}

fn closed_by_to_attribute(closed_by: Option(ClosedBy)) -> Attribute(msg) {
  case closed_by {
    Some(ClosedAny) -> attribute.closedby("any")
    Some(ClosedRequest) -> attribute.closedby("closerequest")
    None -> attribute.closedby("none")
  }
}
