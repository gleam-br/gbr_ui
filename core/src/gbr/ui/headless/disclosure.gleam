//// GBR: UI Headless Disclosure — Acordeao nativo `<details>` ou controlado.

import lustre/attribute.{type Attribute} as a
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modo de operacao do disclosure.
pub type Mode {
  Native
  Controlled(id: String)
}

/// Modelo do disclosure headless.
pub opaque type Model {
  Model(
    mode: Mode,
    open: Bool,
    theme: UITheme(UILustre),
    trigger_theme: UITheme(UILustre),
    panel_theme: UITheme(UILustre),
  )
}

/// Cria disclosure nativo `<details>/<summary>` (ideal para FAQ e SEO).
pub fn native(open: Bool) -> Model {
  Model(
    mode: Native,
    open:,
    theme: theme.new(),
    trigger_theme: theme.new(),
    panel_theme: theme.new(),
  )
}

/// Cria disclosure controlado via estado TEA (`aria-expanded`/`aria-controls`).
pub fn controlled(id: String, open: Bool) -> Model {
  Model(
    mode: Controlled(id:),
    open:,
    theme: theme.new(),
    trigger_theme: theme.new(),
    panel_theme: theme.new(),
  )
}

pub fn with_open(model: Model, open: Bool) -> Model {
  Model(..model, open:)
}

pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

pub fn with_trigger_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, trigger_theme: map(model.trigger_theme))
}

pub fn with_panel_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, panel_theme: map(model.panel_theme))
}

/// Renderiza o disclosure conforme o modo selecionado.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  trigger_attrs: List(Attribute(msg)),
  trigger_children: List(Element(msg)),
  panel_children: List(Element(msg)),
) -> Element(msg) {
  case model.mode {
    Native ->
      view_native(model, attrs, trigger_attrs, trigger_children, panel_children)
    Controlled(id:) ->
      view_controlled(
        model,
        id,
        attrs,
        trigger_attrs,
        trigger_children,
        panel_children,
      )
  }
}

fn view_native(
  model: Model,
  attrs: List(Attribute(msg)),
  trigger_attrs: List(Attribute(msg)),
  trigger_children: List(Element(msg)),
  panel_children: List(Element(msg)),
) -> Element(msg) {
  let open_attr = case model.open {
    True -> a.open(True)
    False -> a.none()
  }
  lustre.details(model.theme, [open_attr, ..attrs], [
    lustre.summary(model.trigger_theme, trigger_attrs, trigger_children),
    lustre.div(model.panel_theme, [], panel_children),
  ])
}

fn view_controlled(
  model: Model,
  id: String,
  attrs: List(Attribute(msg)),
  trigger_attrs: List(Attribute(msg)),
  trigger_children: List(Element(msg)),
  panel_children: List(Element(msg)),
) -> Element(msg) {
  let panel_id = id <> "-panel"
  let expanded = case model.open {
    True -> "true"
    False -> "false"
  }
  let trigger =
    lustre.button(
      model.trigger_theme,
      [
        a.type_("button"),
        a.id(id),
        a.attribute("aria-expanded", expanded),
        a.attribute("aria-controls", panel_id),
        ..trigger_attrs
      ],
      trigger_children,
    )
  let panel = case model.open {
    False -> element.none()
    True ->
      lustre.div(
        model.panel_theme,
        [
          a.id(panel_id),
          a.attribute("role", "region"),
          a.attribute("aria-labelledby", id),
        ],
        panel_children,
      )
  }
  lustre.div(model.theme, attrs, [trigger, panel])
}
