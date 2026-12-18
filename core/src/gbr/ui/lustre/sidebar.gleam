//// GBR: UI Sidebar elemento visual headless com controle `open`.

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

pub opaque type Model {
  Model(
    open: Bool,
    theme: UITheme(UILustre),
    sidebar_theme: UITheme(UILustre),
    content_theme: UITheme(UILustre),
  )
}

pub fn new() -> Model {
  Model(
    open: True,
    theme: lustre.styled("flex min-h-0 flex-1"),
    sidebar_theme: theme.new(),
    content_theme: lustre.styled("min-w-0 flex-1"),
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
  Model(..model, theme: theme.with_recipe(model.theme, recipe))
}

pub fn with_sidebar_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, sidebar_theme: map(model.sidebar_theme))
}

pub fn with_content_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, content_theme: map(model.content_theme))
}

pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  sidebar_children: List(Element(msg)),
  content_children: List(Element(msg)),
) -> Element(msg) {
  let Model(open:, theme:, sidebar_theme:, content_theme:) = model
  let aside_el = case open {
    True -> lustre.aside(sidebar_theme, [], sidebar_children)
    False -> element.none()
  }
  let main_el = lustre.article(content_theme, [], content_children)
  lustre.div(theme, attrs, [aside_el, main_el])
}
