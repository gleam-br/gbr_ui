//// GBR: UI Lustre Image

import gbr/ui/theme
import gleam/option.{type Option, None, Some}
import lustre/attribute as a

import gbr/ui/lustre

/// Dados de controle da imagem
pub opaque type Model {
  Model(
    src: String,
    alt: String,
    height: Option(Int),
    width: Option(Int),
    theme: theme.UITheme(lustre.UILustre),
  )
}

/// Cria nova imagem contendo os atributos obrigatórios.
pub fn new(src, alt) {
  Model(src:, alt:, height: None, width: None, theme: theme.new())
}

/// Altera o caminho do path da imagem.
pub fn with_src(image, src) {
  Model(..image, src:)
}

/// Altera o texto alternativo da imagem, para a11y.
pub fn with_alt(image, alt) {
  Model(..image, alt:)
}

/// Altera o tamanho original da altura da imagem.
pub fn with_height(image, height) {
  Model(..image, height: Some(height))
}

/// Altera o tamanho original da largura da imagem.
pub fn with_width(image, width) {
  Model(..image, width: Some(width))
}

/// Transforma o tema.
pub fn with_theme(model, transform) {
  Model(..model, theme: model.theme |> transform)
}

/// Visualiza a imagem com o tema passado.
pub fn view(image, attributes) {
  let Model(src:, alt:, height:, width:, theme:) = image

  let height =
    height
    |> option.map(a.height)
    |> option.unwrap(a.none())
  let width =
    width
    |> option.map(a.width)
    |> option.unwrap(a.none())

  let attributes = [a.src(src), a.alt(alt), height, width, ..attributes]

  lustre.img(theme, attributes)
}
