//// GBR: UI Media Title — Composicao de titulo e subtitulo (sem builder extra).

import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/media/typo
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo de bloco titulo + subtitulo opcional.
pub opaque type Model {
  Model(
    title: typo.Model,
    subtitle: Option(typo.Model),
    theme: UITheme(UILustre),
  )
}

/// Cria novo bloco com titulo principal.
pub fn new(title: typo.Model) -> Model {
  Model(title:, subtitle: None, theme: theme.new())
}

pub fn with_title(model: Model, title: typo.Model) -> Model {
  Model(..model, title:)
}

pub fn with_subtitle(model: Model, subtitle: typo.Model) -> Model {
  Model(..model, subtitle: Some(subtitle))
}

pub fn without_subtitle(model: Model) -> Model {
  Model(..model, subtitle: None)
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

/// Renderiza titulo e subtitulo diretamente.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  title_children: List(Element(msg)),
  subtitle_children: List(Element(msg)),
) -> Element(msg) {
  let Model(title:, subtitle:, theme:) = model
  let title_el = typo.view(title, [], title_children)
  let sub_el =
    subtitle
    |> option.map(typo.view(_, [], subtitle_children))
    |> option.unwrap(element.none())

  lustre.div(theme, attrs, [title_el, sub_el])
}
