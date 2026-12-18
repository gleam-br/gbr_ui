//// ✍ GBR: UI Lustre Typography

import gleam/option.{type Option, None, Some}

import lustre/attribute as a
import lustre/element as el
import lustre/element/html as h

import gbr/ui/lustre
import gbr/ui/theme

/// UI typograph: tipo para escrevermos na tela.
pub opaque type Model {
  Model(
    kind: Kind,
    wrap: Option(Wrap),
    overflow: Option(Overflow),
    theme: theme.UITheme(lustre.UILustre),
  )
}

/// Como quebra a linha.
pub opaque type Wrap {
  Wrap
  Balance
  Pretty
}

/// Como se comporta quando a palavra é maior que a linha.
pub opaque type Overflow {
  Overflow
  Ellipsis
  Clip
}

/// Typography type (kind).
/// - H1..H6: São os cabeçalhos e níveis.
/// - Pre: São textos usados para representar códigos, etc.
/// - Span: São textos comuns.
/// - Label: São textos utilizados c/ os inputs.
/// - Paragraph: São os textos em formato de parágrafo.
pub type Kind {
  H1
  H2
  H3
  H4
  H5
  H6
  Small
  Strong(size: theme.UISize)
  Pre(size: theme.UISize)
  Span(size: theme.UISize)
  Label(size: theme.UISize)
  Legend(size: theme.UISize)
  Paragraph(size: theme.UISize)
}

/// Criar uma nova tipografia.
pub fn new(kind: Kind) {
  let size = kind |> kind_to_size |> Some
  let theme = theme.new() |> theme.with_size(size)

  let model = Model(kind:, theme:, wrap: None, overflow: None)

  case kind {
    Paragraph(_) -> with_pretty(model)
    H1 | H2 | H3 | H4 | H5 | H6 -> with_balance(model)
    _ -> model
  }
}

pub fn with_wrap(model) {
  Model(..model, wrap: Some(Wrap))
}

/// Wrap balance
pub fn with_balance(model) {
  Model(..model, wrap: Some(Balance))
}

/// Wrap pretty
pub fn with_pretty(model) {
  Model(..model, wrap: Some(Pretty))
}

pub fn with_overflow(model) {
  Model(..model, overflow: Some(Overflow))
}

/// Overflow ellipsis
pub fn with_ellipsis(model) {
  Model(..model, overflow: Some(Ellipsis))
}

/// Overflow clip
pub fn with_clip(model) {
  Model(..model, overflow: Some(Clip))
}

pub fn without_wrap(model) {
  Model(..model, wrap: None)
}

pub fn without_overflow(model) {
  Model(..model, overflow: None)
}

/// Transforma o tema.
pub fn with_theme(model, map) {
  Model(..model, theme: map(model.theme))
}

/// Aplica uma receita reutilizavel preservando o `Style`.
pub fn with_recipe(
  model: Model,
  recipe: theme.Recipe(lustre.UILustre),
) -> Model {
  Model(..model, theme: theme.with_recipe(model.theme, recipe))
}

// --- Api

/// View contendo um elemento de texto somente.
pub fn view_text(model, text, a) {
  view(model, a, [lustre.text(text)])
}

/// View elemento tipográfico.
/// - typo: O tipo de tipografia, o que vamos escrever na tela.
/// - attributes: Mais atributos para a tipografia, incluídos ao final.
/// - elements: Elementos para a tipografia, incluídos ao final.
pub fn view(model: Model, attributes attributes, elements elements) {
  let Model(kind:, wrap:, overflow:, theme:) = model
  let resolved_theme =
    theme
    |> theme.append_base([wrap_to_token(wrap), overflow_to_token(overflow)])

  case kind {
    H1 -> lustre.to_lustre(resolved_theme, attributes, elements, h.h1)
    H2 -> lustre.to_lustre(resolved_theme, attributes, elements, h.h2)
    H3 -> lustre.to_lustre(resolved_theme, attributes, elements, h.h3)
    H4 -> lustre.to_lustre(resolved_theme, attributes, elements, h.h4)
    H5 -> lustre.to_lustre(resolved_theme, attributes, elements, h.h5)
    H6 -> lustre.to_lustre(resolved_theme, attributes, elements, h.h6)
    Small -> lustre.to_lustre(resolved_theme, attributes, elements, h.small)
    Strong(_) ->
      lustre.to_lustre(resolved_theme, attributes, elements, h.strong)
    Pre(_) -> lustre.to_lustre(resolved_theme, attributes, elements, h.pre)
    Span(_) -> lustre.to_lustre(resolved_theme, attributes, elements, h.span)
    Label(_) -> lustre.to_lustre(resolved_theme, attributes, elements, h.label)
    Legend(_) ->
      lustre.to_lustre(resolved_theme, attributes, elements, h.legend)
    Paragraph(_) -> lustre.to_lustre(resolved_theme, attributes, elements, h.p)
  }
}

// -- Header

/// Header 1
pub fn h1(with attributes: List(a.Attribute(msg)), elements elements) {
  new(H1) |> view(attributes, elements)
}

/// Header 2
pub fn h2(
  attributes attributes: List(a.Attribute(msg)),
  elements elements,
) -> el.Element(msg) {
  new(H2) |> view(attributes, elements)
}

/// Header 3
pub fn h3(attributes attributes: List(a.Attribute(msg)), with elements) {
  new(H3) |> view(attributes, elements)
}

/// Header 4
pub fn h4(
  attributes attributes: List(a.Attribute(msg)),
  elements elements,
) -> el.Element(msg) {
  new(H4) |> view(attributes, elements)
}

/// Header 5
pub fn h5(
  attributes attributes: List(a.Attribute(msg)),
  elements elements,
) -> el.Element(msg) {
  new(H5) |> view(attributes, elements)
}

/// Header 6
pub fn h6(
  attributes attributes: List(a.Attribute(msg)),
  elements elements,
) -> el.Element(msg) {
  new(H6) |> view(attributes, elements)
}

// -- Span

/// Span
pub fn span(
  size size,
  attributes attributes: List(a.Attribute(msg)),
  elements elements,
) {
  new(Span(size)) |> view(attributes, elements)
}

// -- Pre

/// Pre
pub fn pre(
  size size,
  attributes attributes: List(a.Attribute(msg)),
  elements elements,
) -> el.Element(msg) {
  new(Pre(size)) |> view(attributes, elements)
}

// -- Paragrafo

/// Paragraph
pub fn p(
  size,
  attributes attributes: List(a.Attribute(msg)),
  elements elements,
) -> el.Element(msg) {
  new(Paragraph(size)) |> view(attributes, elements)
}

// -- Label

/// Label
pub fn label(
  size,
  attributes attributes: List(a.Attribute(msg)),
  elements elements,
) -> el.Element(msg) {
  new(Label(size)) |> view(attributes, elements)
}

// -- HELPERS

/// Recupera um cabeçalho pelo tamanho passado como argumento.
/// - size: Tamanho desejado do cabeçalho de retorno.
pub fn header_from_size(size: theme.UISize) {
  case size {
    theme.SizeXxl -> H1
    theme.SizeXl -> H2
    theme.SizeLg -> H3
    theme.SizeMd -> H4
    theme.SizeSm -> H5
    theme.SizeXs | _ -> H6
  }
}

/// Retorna se a tipografia é de um tipo de cabeçalho.
/// - typo: Dados da tipografia.
pub fn is_header(model) {
  let Model(kind:, ..) = model
  kind_is_header(kind)
}

/// Retorna o tamnaho a partir da tipografia, se existir.
pub fn to_size(model: Model) -> theme.UISize {
  let Model(kind:, ..) = model
  kind_to_size(kind)
}

// --- Internal ---------------------------------------------------------------

/// Retorna o tamnaho a partir da tipografia, se existir.
fn kind_to_size(kind: Kind) -> theme.UISize {
  case kind {
    H1 -> theme.SizeXxl
    H2 -> theme.SizeXl
    H3 -> theme.SizeLg
    H4 -> theme.SizeMd
    H5 -> theme.SizeSm
    H6 -> theme.SizeXs
    Small -> theme.SizeSm
    Strong(size:)
    | Pre(size:)
    | Label(size:)
    | Legend(size:)
    | Span(size:)
    | Paragraph(size:) -> size
  }
}

fn kind_is_header(typo) {
  case typo {
    H1 | H2 | H3 | H4 | H5 | H6 -> True
    Small
    | Strong(_)
    | Legend(_)
    | Pre(_)
    | Span(_)
    | Label(_)
    | Paragraph(_) -> False
  }
}

fn wrap_to_token(wrap: Option(Wrap)) -> lustre.UILustre {
  case wrap {
    Some(Wrap) -> lustre.Class("text-wrap")
    Some(Balance) -> lustre.Class("text-balance")
    Some(Pretty) -> lustre.Class("text-pretty")
    None -> lustre.Empty
  }
}

fn overflow_to_token(overflow: Option(Overflow)) -> lustre.UILustre {
  case overflow {
    Some(Overflow) -> lustre.Class("truncate")
    Some(Ellipsis) -> lustre.Class("text-ellipsis")
    Some(Clip) -> lustre.Class("text-clip")
    None -> lustre.Empty
  }
}
