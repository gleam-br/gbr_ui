//// GBR: UI Layout Sidebar — Painel lateral headless com controle `open`.

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo de layout com barra lateral e area principal.
pub opaque type Model {
  Model(
    open: Bool,
    theme: UITheme(UILustre),
    sidebar_theme: UITheme(UILustre),
    content_theme: UITheme(UILustre),
  )
}

/// Cria um layout de sidebar aberta por padrao.
pub fn new() -> Model {
  Model(
    open: True,
    theme: lustre.styled("flex min-h-0 flex-1"),
    sidebar_theme: theme.new(),
    content_theme: lustre.styled("min-w-0 flex-1"),
  )
}

/// Controla se a barra lateral e renderizada.
pub fn with_open(model: Model, open: Bool) -> Model {
  Model(..model, open:)
}

/// Transforma o tema do container externo.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

/// Mescla uma receita no container externo preservando estrutura.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

/// Transforma o tema da barra lateral `<aside>`.
pub fn with_sidebar_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, sidebar_theme: map(model.sidebar_theme))
}

/// Transforma o tema da area de conteudo principal.
pub fn with_content_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, content_theme: map(model.content_theme))
}

/// Renderiza sidebar e conteudo principal.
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
