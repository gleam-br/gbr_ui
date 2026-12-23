//// GBR: UI Media Typography — Primitivas tipograficas semanticas.

import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html as h

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo de elemento tipografico.
pub opaque type Model {
  Model(
    kind: Kind,
    wrap: Option(Wrap),
    overflow: Option(Overflow),
    theme: UITheme(UILustre),
  )
}

/// Politica de quebra de linha.
pub type Wrap {
  Wrap
  Balance
  Pretty
}

/// Politica de truncamento.
pub type Overflow {
  Overflow
  Ellipsis
  Clip
}

/// Tipo semantico de texto.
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

/// Cria novo modelo tipografico com defaults de `balance`/`pretty`.
pub fn new(kind: Kind) -> Model {
  let size = kind |> kind_to_size |> Some
  let base_theme = theme.new() |> theme.with_size(size)
  let model = Model(kind:, theme: base_theme, wrap: None, overflow: None)

  case kind {
    Paragraph(_) -> with_pretty(model)
    H1 | H2 | H3 | H4 | H5 | H6 -> with_balance(model)
    _ -> model
  }
}

pub fn with_wrap(model: Model) -> Model {
  Model(..model, wrap: Some(Wrap))
}

pub fn with_balance(model: Model) -> Model {
  Model(..model, wrap: Some(Balance))
}

pub fn with_pretty(model: Model) -> Model {
  Model(..model, wrap: Some(Pretty))
}

pub fn with_overflow(model: Model) -> Model {
  Model(..model, overflow: Some(Overflow))
}

pub fn with_ellipsis(model: Model) -> Model {
  Model(..model, overflow: Some(Ellipsis))
}

pub fn with_clip(model: Model) -> Model {
  Model(..model, overflow: Some(Clip))
}

pub fn without_wrap(model: Model) -> Model {
  Model(..model, wrap: None)
}

pub fn without_overflow(model: Model) -> Model {
  Model(..model, overflow: None)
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

/// Renderiza texto simples.
pub fn view_text(
  model: Model,
  content: String,
  attrs: List(Attribute(msg)),
) -> Element(msg) {
  view(model, attrs, [lustre.text(content)])
}

/// Renderiza o elemento tipografico com tokens de wrap/overflow em `overrides`.
pub fn view(
  model: Model,
  attrs: List(Attribute(msg)),
  elements: List(Element(msg)),
) -> Element(msg) {
  let Model(kind:, wrap:, overflow:, theme:) = model
  let resolved =
    theme
    |> theme.append_tokens([wrap_to_token(wrap), overflow_to_token(overflow)])

  case kind {
    H1 -> lustre.to_lustre(resolved, attrs, elements, h.h1)
    H2 -> lustre.to_lustre(resolved, attrs, elements, h.h2)
    H3 -> lustre.to_lustre(resolved, attrs, elements, h.h3)
    H4 -> lustre.to_lustre(resolved, attrs, elements, h.h4)
    H5 -> lustre.to_lustre(resolved, attrs, elements, h.h5)
    H6 -> lustre.to_lustre(resolved, attrs, elements, h.h6)
    Small -> lustre.to_lustre(resolved, attrs, elements, h.small)
    Strong(_) -> lustre.to_lustre(resolved, attrs, elements, h.strong)
    Pre(_) -> lustre.to_lustre(resolved, attrs, elements, h.pre)
    Span(_) -> lustre.to_lustre(resolved, attrs, elements, h.span)
    Label(_) -> lustre.to_lustre(resolved, attrs, elements, h.label)
    Legend(_) -> lustre.to_lustre(resolved, attrs, elements, h.legend)
    Paragraph(_) -> lustre.to_lustre(resolved, attrs, elements, h.p)
  }
}

pub fn h1(
  attrs: List(Attribute(msg)),
  els: List(Element(msg)),
) -> Element(msg) {
  new(H1) |> view(attrs, els)
}

pub fn h2(
  attrs: List(Attribute(msg)),
  els: List(Element(msg)),
) -> Element(msg) {
  new(H2) |> view(attrs, els)
}

pub fn h3(
  attrs: List(Attribute(msg)),
  els: List(Element(msg)),
) -> Element(msg) {
  new(H3) |> view(attrs, els)
}

pub fn h4(
  attrs: List(Attribute(msg)),
  els: List(Element(msg)),
) -> Element(msg) {
  new(H4) |> view(attrs, els)
}

pub fn h5(
  attrs: List(Attribute(msg)),
  els: List(Element(msg)),
) -> Element(msg) {
  new(H5) |> view(attrs, els)
}

pub fn h6(
  attrs: List(Attribute(msg)),
  els: List(Element(msg)),
) -> Element(msg) {
  new(H6) |> view(attrs, els)
}

pub fn span(
  size: theme.UISize,
  attrs: List(Attribute(msg)),
  els: List(Element(msg)),
) -> Element(msg) {
  new(Span(size)) |> view(attrs, els)
}

pub fn pre(
  size: theme.UISize,
  attrs: List(Attribute(msg)),
  els: List(Element(msg)),
) -> Element(msg) {
  new(Pre(size)) |> view(attrs, els)
}

pub fn p(
  size: theme.UISize,
  attrs: List(Attribute(msg)),
  els: List(Element(msg)),
) -> Element(msg) {
  new(Paragraph(size)) |> view(attrs, els)
}

pub fn label(
  size: theme.UISize,
  attrs: List(Attribute(msg)),
  els: List(Element(msg)),
) -> Element(msg) {
  new(Label(size)) |> view(attrs, els)
}

pub fn header_from_size(size: theme.UISize) -> Kind {
  case size {
    theme.SizeXxl -> H1
    theme.SizeXl -> H2
    theme.SizeLg -> H3
    theme.SizeMd -> H4
    theme.SizeSm -> H5
    theme.SizeXs | _ -> H6
  }
}

pub fn is_header(model: Model) -> Bool {
  case model.kind {
    H1 | H2 | H3 | H4 | H5 | H6 -> True
    _ -> False
  }
}

pub fn to_size(model: Model) -> theme.UISize {
  kind_to_size(model.kind)
}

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

fn wrap_to_token(wrap: Option(Wrap)) -> UILustre {
  case wrap {
    Some(Wrap) -> lustre.Class("text-wrap")
    Some(Balance) -> lustre.Class("text-balance")
    Some(Pretty) -> lustre.Class("text-pretty")
    None -> lustre.Empty
  }
}

fn overflow_to_token(overflow: Option(Overflow)) -> UILustre {
  case overflow {
    Some(Overflow) -> lustre.Class("truncate")
    Some(Ellipsis) -> lustre.Class("text-ellipsis")
    Some(Clip) -> lustre.Class("text-clip")
    None -> lustre.Empty
  }
}
