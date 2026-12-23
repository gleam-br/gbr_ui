//// GBR: UI Layout Shell — Container de app (`h-dvh`) ou pagina (`min-h-dvh`).

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Estrategia de altura/scroll do shell raiz.
pub type Mode {
  FullViewport
  PageFlow
}

/// Modelo de shell raiz headless.
pub opaque type Model {
  Model(mode: Mode, theme: UITheme(UILustre))
}

/// Cria shell de tela cheia (`h-dvh overflow-hidden`) para apps tipo PDV.
pub fn new() -> Model {
  full_viewport()
}

/// Cria shell de tela cheia (`h-dvh overflow-hidden`).
pub fn full_viewport() -> Model {
  Model(mode: FullViewport, theme: theme.new())
}

/// Cria shell de fluxo vertical (`min-h-dvh`) para sites e landing pages.
pub fn page_flow() -> Model {
  Model(mode: PageFlow, theme: theme.new())
}

/// Transforma o tema do shell de forma composicional.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

/// Mescla uma receita reutilizavel preservando estrutura do shell.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

/// Renderiza o shell como `<div>` raiz.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  let Model(mode:, theme:) = model
  let base_cls = case mode {
    FullViewport -> "flex flex-col h-dvh w-full overflow-hidden"
    PageFlow -> "flex flex-col min-h-dvh w-full"
  }

  theme
  |> theme.prepend_base([lustre.Class(base_cls)])
  |> lustre.div(attrs, children)
}
