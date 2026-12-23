//// GBR: UI Media SVG — Elemento vetorial headless (sem campo morto `class`).

import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/svg

import gbr/ui/lustre.{type UILustre}
import gbr/ui/theme.{type Recipe, type UITheme}

/// Modelo vetorial `<svg>`.
pub opaque type Model {
  Model(
    height: Int,
    width: Int,
    rotate: Bool,
    fill: Option(String),
    paths: List(Path),
    theme: UITheme(UILustre),
  )
}

/// Caminho `<path>` vetorial.
pub opaque type Path {
  Path(
    draw: String,
    fill: Option(String),
    fill_rule: Option(String),
    clip_rule: Option(String),
    stroke: Option(String),
    stroke_linecap: Option(String),
    stroke_linejoin: Option(String),
    stroke_width: Option(String),
  )
}

pub fn new_path(draw: String) -> Path {
  Path(
    draw:,
    fill: None,
    fill_rule: None,
    clip_rule: None,
    stroke: None,
    stroke_linecap: None,
    stroke_linejoin: None,
    stroke_width: None,
  )
}

pub fn with_path_stroke(path: Path, stroke: String) -> Path {
  Path(..path, stroke: Some(stroke))
}

pub fn with_path_stroke_width(path: Path, stroke_width: String) -> Path {
  Path(..path, stroke_width: Some(stroke_width))
}

pub fn with_path_stroke_linecap(path: Path, stroke_linecap: String) -> Path {
  Path(..path, stroke_linecap: Some(stroke_linecap))
}

pub fn with_path_stroke_linejoin(path: Path, stroke_linejoin: String) -> Path {
  Path(..path, stroke_linejoin: Some(stroke_linejoin))
}

pub fn with_path_fill(path: Path, fill: String) -> Path {
  Path(..path, fill: Some(fill))
}

pub fn with_path_fill_rule(path: Path, fill_rule: String) -> Path {
  Path(..path, fill_rule: Some(fill_rule))
}

pub fn with_path_clip_rule(path: Path, clip_rule: String) -> Path {
  Path(..path, clip_rule: Some(clip_rule))
}

pub fn new(w width: Int, h height: Int) -> Model {
  Model(
    width:,
    height:,
    rotate: False,
    fill: None,
    paths: [],
    theme: theme.new(),
  )
}

pub fn with_fill(model: Model, fill: String) -> Model {
  Model(..model, fill: Some(fill))
}

pub fn with_rotate(model: Model, rotate: Bool) -> Model {
  Model(..model, rotate:)
}

pub fn with_path(model: Model, paths: List(Path)) -> Model {
  Model(..model, paths:)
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

/// Renderiza o `<svg>` aplicando `rotate-180` via `UITheme.overrides`.
pub fn view(
  model: Model,
  with attrs: List(Attribute(msg)),
  inner children: List(Element(msg)),
) -> Element(msg) {
  let Model(fill:, paths:, rotate:, theme:, ..) = model
  let resolved_theme = case rotate {
    True -> theme.append_tokens(theme, [lustre.Class("rotate-180")])
    False -> theme
  }
  let fill_attr =
    option.map(fill, attribute.attribute("fill", _))
    |> option.unwrap(attribute.none())
  let all_attrs = [fill_attr, ..list.append(attrs, height_width(model))]

  lustre.svg(
    resolved_theme,
    all_attrs,
    list.append(view_paths(paths), children),
  )
}

/// View `<svg>` com `xmlns` e `viewBox` automaticos.
pub fn view_box(
  model: Model,
  with attrs: List(Attribute(msg)),
  inner children: List(Element(msg)),
) -> Element(msg) {
  view(model, [xmlns(), view_box_(model), ..attrs], children)
}

pub fn xmlns() -> Attribute(msg) {
  attribute.attribute("xmlns", "http://www.w3.org/2000/svg")
}

pub fn view_box_width_height(model: Model) -> List(Attribute(msg)) {
  [view_box_(model), ..height_width(model)]
}

pub fn fill_evenodd(model: Model, draw: String) -> Model {
  let path =
    new_path(draw)
    |> with_path_fill_rule("evenodd")
    |> with_path_clip_rule("evenodd")
    |> with_path_fill("currentColor")

  Model(..model, paths: [path])
  |> with_fill("none")
}

fn view_paths(paths: List(Path)) -> List(Element(msg)) {
  use path <- list.map(paths)
  svg.path([
    attribute.attribute("d", path.draw),
    opt_attr(path.fill, attribute.attribute("fill", _)),
    opt_attr(path.fill_rule, attribute.attribute("fill-rule", _)),
    opt_attr(path.clip_rule, attribute.attribute("clip-rule", _)),
    opt_attr(path.stroke, attribute.attribute("stroke", _)),
    opt_attr(path.stroke_width, attribute.attribute("stroke-width", _)),
    opt_attr(path.stroke_linecap, attribute.attribute("stroke-linecap", _)),
    opt_attr(path.stroke_linejoin, attribute.attribute("stroke-linejoin", _)),
  ])
}

fn opt_attr(
  value: Option(String),
  to_attr: fn(String) -> Attribute(msg),
) -> Attribute(msg) {
  value |> option.map(to_attr) |> option.unwrap(attribute.none())
}

fn view_box_(model: Model) -> Attribute(msg) {
  let vb =
    "0 0 " <> int.to_string(model.width) <> " " <> int.to_string(model.height)
  attribute.attribute("viewBox", vb)
}

fn height_width(model: Model) -> List(Attribute(msg)) {
  [attribute.height(model.height), attribute.width(model.width)]
}
