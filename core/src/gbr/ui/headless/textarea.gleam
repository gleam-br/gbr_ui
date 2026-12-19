//// GBR: UI Headless Textarea — Campo `<textarea>` headless.

import gleam/option.{type Option, None}
import gleam/string

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Numero padrao de linhas visiveis.
pub const default_rows = 3

/// Modelo do `<textarea>` headless.
pub opaque type Model {
  Model(id: String, value: Option(String), rows: Int, theme: UITheme(UILustre))
}

/// Cria novo textarea com `id`.
pub fn new(id: String) -> Model {
  Model(id:, value: None, theme: theme.new(), rows: default_rows)
}

/// Define o conteudo textual.
pub fn with_value(model: Model, value: String) -> Model {
  Model(..model, value: string.to_option(value))
}

/// Limpa o conteudo textual.
pub fn without_value(model: Model) -> Model {
  Model(..model, value: None)
}

/// Define o numero de linhas.
pub fn with_rows(model: Model, rows: Int) -> Model {
  Model(..model, rows:)
}

/// Transforma o tema do textarea.
pub fn with_theme(
  model: Model,
  map: fn(UITheme(UILustre)) -> UITheme(UILustre),
) -> Model {
  Model(..model, theme: map(model.theme))
}

/// Mescla uma receita visual ao textarea.
pub fn with_recipe(model: Model, recipe: Recipe(UILustre)) -> Model {
  Model(..model, theme: theme.merge_recipe(model.theme, recipe))
}

/// Renderiza o `<textarea>` com `id` e `rows`.
pub fn view(model: Model, attrs: List(Attribute(msg))) -> Element(msg) {
  let Model(theme:, id:, value:, rows:) = model
  let content = option.unwrap(value, "")
  lustre.textarea(
    theme,
    [attribute.id(id), attribute.rows(rows), ..attrs],
    content,
  )
}
