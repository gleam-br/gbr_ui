//// GBR: UI Headless Switch — Toggle acessivel (`role="switch"`).

import lustre/attribute.{type Attribute} as a
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo do toggle switch headless.
pub opaque type Model {
  Model(
    checked: Bool,
    disabled: Bool,
    theme: UITheme(UILustre),
    thumb_theme: UITheme(UILustre),
  )
}

/// Cria novo switch controlado por `checked`.
pub fn new(checked: Bool) -> Model {
  Model(checked:, disabled: False, theme: theme.new(), thumb_theme: theme.new())
}

/// Define estado desabilitado do switch.
pub fn with_disabled(model: Model, disabled: Bool) -> Model {
  Model(..model, disabled:)
}

/// Transforma o tema da trilha do switch.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

/// Mescla uma receita na trilha do switch.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

/// Transforma o tema do indicador interno (thumb).
pub fn with_thumb_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, thumb_theme: map(model.thumb_theme))
}

/// Renderiza `<button role="switch" aria-checked="...">` com thumb opcional.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  label_children: List(Element(msg)),
) -> Element(msg) {
  let Model(checked:, disabled:, theme:, thumb_theme:) = model
  let aria_checked = case checked {
    True -> "true"
    False -> "false"
  }
  let base_attrs = [
    a.type_("button"),
    a.attribute("role", "switch"),
    a.attribute("aria-checked", aria_checked),
    a.disabled(disabled),
    ..attrs
  ]
  let thumb = lustre.span(thumb_theme, [a.attribute("aria-hidden", "true")], [])

  lustre.button(theme, base_attrs, [thumb, ..label_children])
}
