//// GBR: UI Svg elemento visual.

import gbr/ui/lustre
import gbr/ui/theme
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import lustre/attribute
import lustre/element
import lustre/element/svg

pub opaque type Model {
  Model(
    height: Int,
    width: Int,
    rotate: Bool,
    class: Option(String),
    fill: Option(String),
    paths: List(Path),
    theme: theme.UITheme(lustre.UILustre),
  )
}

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

pub fn new_path(draw) -> Path {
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

pub fn with_class(svg, class) {
  Model(..svg, class: Some(class))
}

pub fn with_fill(svg, fill) {
  Model(..svg, fill: Some(fill))
}

pub fn with_path_stroke(path, stroke) {
  Path(..path, stroke: Some(stroke))
}

pub fn with_path_stroke_width(path, stroke) {
  Path(..path, stroke_width: Some(stroke))
}

pub fn with_path_stroke_linecap(path, stroke) {
  Path(..path, stroke_linecap: Some(stroke))
}

pub fn with_path_stroke_linejoin(path, stroke) {
  Path(..path, stroke_linejoin: Some(stroke))
}

pub fn with_path_fill(path, fill) {
  Path(..path, fill: Some(fill))
}

pub fn with_path_fill_rule(path, fill_rule) {
  Path(..path, fill_rule: Some(fill_rule))
}

pub fn with_path_clip_rule(path, clip_rule) {
  Path(..path, clip_rule: Some(clip_rule))
}

pub fn new(w width, h height) -> Model {
  Model(
    width:,
    height:,
    rotate: False,
    class: None,
    fill: None,
    paths: [],
    theme: theme.new(),
  )
}

pub fn with_rotate(svg, rotate) {
  Model(..svg, rotate:)
}

pub fn with_path(svg, path) {
  Model(..svg, paths: path)
}

pub fn view(svg: Model, with a, inner e) -> element.Element(msg) {
  let Model(fill:, paths:, rotate:, theme:, ..) = svg

  let rotate = case rotate {
    True -> attribute.class("rotate-180")
    False -> attribute.none()
  }
  let fill =
    option.map(fill, attribute.attribute("fill", _))
    |> option.unwrap(attribute.none())
  let paths = view_paths(paths)
  let attributes = list.append(a, height_width(svg))

  lustre.svg(theme, [fill, rotate, ..attributes], list.append(paths, e))
}

/// View svg já contendo o atributo view-box.
pub fn view_box(svg: Model, with a, inner e) {
  let xmlns = xmlns()
  let view_box = view_box_(svg)
  let with = [xmlns, view_box, ..a]

  view(svg, with, e)
}

// -- HELPER SVG

/// Atribute href apontando para o namespace da especificação w3 svg.
pub fn xmlns() {
  attribute.attribute("xmlns", "http://www.w3.org/2000/svg")
}

/// A lista de atributos `viewBox`, `width` e `height`.
pub fn view_box_width_height(svg) {
  [view_box_(svg), ..height_width(svg)]
}

pub fn fill_evenodd(svg: Model, draw: String) -> Model {
  let path =
    new_path(draw)
    |> with_path_fill_rule("evenodd")
    |> with_path_clip_rule("evenodd")
    |> with_path_fill("currentColor")

  Model(..svg, paths: [path])
  |> with_fill("none")
}

// --- Internal ---------------------------------------------------------------

///
fn view_paths(paths) {
  use path <- list.map(paths)
  let Path(
    draw:,
    fill:,
    fill_rule:,
    clip_rule:,
    stroke:,
    stroke_linecap:,
    stroke_linejoin:,
    stroke_width:,
  ) = path

  svg.path([
    path_draw(draw),
    optional_attribute(fill, path_fill),
    optional_attribute(fill_rule, path_fill_rule),
    optional_attribute(clip_rule, path_clip_rule),
    optional_attribute(stroke, path_stroke),
    optional_attribute(stroke_width, path_stroke_width),
    optional_attribute(stroke_linecap, path_stroke_linecap),
    optional_attribute(stroke_linejoin, path_stroke_linejoin),
  ])
}

fn optional_attribute(
  value: Option(String),
  to_attribute: fn(String) -> attribute.Attribute(msg),
) {
  value |> option.map(to_attribute) |> option.unwrap(attribute.none())
}

/// O atributo `viewBox`
fn view_box_(svg) {
  let Model(height:, width:, ..) = svg
  let width = int.to_string(width)
  let height = int.to_string(height)
  let view_box = "0 0 " <> width <> " " <> height

  attribute.attribute("viewBox", view_box)
}

/// O atributo `d` usado em `svg.path`.
fn path_draw(draw: String) {
  attribute.attribute("d", draw)
}

/// O atributo `fill` usado em `svg`.
fn path_fill(fill: String) {
  attribute.attribute("fill", fill)
}

/// O atribute `fill-rule="" muito usado em ícones svg.
fn path_fill_rule(rule) {
  attribute.attribute("fill-rule", rule)
}

/// O atribute `clip-rule="" muito usado em ícones svg.
fn path_clip_rule(rule) {
  attribute.attribute("clip-rule", rule)
}

/// O atribute `stroke="" muito usado em ícones svg.
fn path_stroke(rule) {
  attribute.attribute("stroke", rule)
}

/// O atribute `stroke-width="" muito usado em ícones svg.
fn path_stroke_width(rule) {
  attribute.attribute("stroke-width", rule)
}

/// O atribute `stroke-linecap="" muito usado em ícones svg.
fn path_stroke_linecap(rule) {
  attribute.attribute("stroke-linecap", rule)
}

/// O atribute `stroke-linejoin="" muito usado em ícones svg.
fn path_stroke_linejoin(rule) {
  attribute.attribute("stroke-linejoin", rule)
}

///
fn height_width(svg) {
  [height(svg), width(svg)]
}

///
fn width(svg) {
  let Model(width:, ..) = svg

  attribute.width(width)
}

///
fn height(svg) {
  let Model(height:, ..) = svg

  attribute.height(height)
}
