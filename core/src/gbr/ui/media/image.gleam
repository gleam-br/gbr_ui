//// GBR: UI Media Image — Imagem acessivel com suporte a lazy loading.

import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute} as a
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo de imagem headless.
pub opaque type Model {
  Model(
    src: String,
    alt: String,
    height: Option(Int),
    width: Option(Int),
    lazy: Bool,
    theme: UITheme(UILustre),
  )
}

/// Cria nova imagem com `src` e `alt` obrigatorios.
pub fn new(src: String, alt: String) -> Model {
  Model(src:, alt:, height: None, width: None, lazy: False, theme: theme.new())
}

pub fn with_src(model: Model, src: String) -> Model {
  Model(..model, src:)
}

pub fn with_alt(model: Model, alt: String) -> Model {
  Model(..model, alt:)
}

pub fn with_height(model: Model, height: Int) -> Model {
  Model(..model, height: Some(height))
}

pub fn with_width(model: Model, width: Int) -> Model {
  Model(..model, width: Some(width))
}

/// Ativa `loading="lazy"` e `decoding="async"`.
pub fn with_lazy(model: Model, lazy: Bool) -> Model {
  Model(..model, lazy:)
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

/// Renderiza `<img>` com dimensoes e estrategia de carregamento.
pub fn view(model: Model, attrs: List(Attribute(msg))) -> Element(msg) {
  let Model(src:, alt:, height:, width:, lazy:, theme:) = model
  let height_attr = height |> option.map(a.height) |> option.unwrap(a.none())
  let width_attr = width |> option.map(a.width) |> option.unwrap(a.none())
  let loading_attr = case lazy {
    True -> a.attribute("loading", "lazy")
    False -> a.none()
  }
  let decoding_attr = case lazy {
    True -> a.attribute("decoding", "async")
    False -> a.none()
  }

  lustre.img(theme, [
    a.src(src),
    a.alt(alt),
    height_attr,
    width_attr,
    loading_attr,
    decoding_attr,
    ..attrs
  ])
}
