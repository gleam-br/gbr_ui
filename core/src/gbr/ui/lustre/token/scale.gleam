//// Internal scale, rounded, and border token helpers for `lustre/token`.

import gleam/option.{type Option}

import gbr/ui/lustre
import gbr/ui/theme

import gbr/ui/lustre/token/rounded.{
  size_to_rounded_all, size_to_rounded_bottom, size_to_rounded_bottom_left,
  size_to_rounded_bottom_right, size_to_rounded_end, size_to_rounded_end_end,
  size_to_rounded_end_start, size_to_rounded_left, size_to_rounded_right,
  size_to_rounded_start, size_to_rounded_start_end, size_to_rounded_start_start,
  size_to_rounded_top, size_to_rounded_top_left, size_to_rounded_top_right,
}

import gbr/ui/lustre/token/border.{
  size_border_end_end, size_to_border_all, size_to_border_bottom,
  size_to_border_bottom_left, size_to_border_bottom_right, size_to_border_end,
  size_to_border_end_start, size_to_border_left, size_to_border_right,
  size_to_border_start, size_to_border_start_end, size_to_border_start_start,
  size_to_border_top, size_to_border_top_left, size_to_border_top_right,
}

/// Aplica o 'rounded-*'
pub fn shape_tokens(shape: theme.UIShape) -> List(lustre.UILustre) {
  case shape {
    theme.ShapeCircle -> [lustre.Class("rounded-full")]
    theme.ShapePill -> [lustre.Class("rounded-4xl")]
    theme.ShapeRounded -> [lustre.Class("rounded-2xl")]
    theme.ShapeSharp -> [lustre.Class("rounded-none")]
    theme.Shape(#(size, layout)) -> shape_layout_tokens(size, layout)
  }
}

/// Aplica o 'rounded-*' baseado no layout e tamanho.
pub fn shape_layout_tokens(
  size: theme.UISize,
  layout: theme.UILayout,
) -> List(lustre.UILustre) {
  case layout {
    theme.LayoutFlow(flow) -> shape_flow_tokens(size, flow)
    theme.LayoutAbsolute(absolute) -> shape_absolute_tokens(size, absolute)
  }
}

/// Aplica o 'rounded-*' baseado no layout flow e tamanho.
pub fn shape_flow_tokens(size: theme.UISize, layout: theme.UIFlow) {
  case layout {
    // Para simplificar a herança de layout, priorizamos o eixo 'main'
    theme.Flow(main, _, _)
    | theme.FlowItems(main, _)
    | theme.FlowContent(main, _) -> [shape_alignment_token(size, main)]

    theme.Main(align) | theme.CrossContent(align) | theme.CrossItems(align) -> [
      shape_alignment_token(size, align),
    ]
  }
}

/// Aplica 'rounded-*' para o layout absoluto.
pub fn shape_absolute_tokens(size: theme.UISize, absolute: theme.UIAbsolute) {
  case absolute {
    theme.Axis(theme.Center, theme.Start) | theme.AxisY(theme.Start) -> [
      size_to_rounded_top(size),
    ]
    theme.Axis(theme.Start, theme.Center) | theme.AxisX(theme.Start) -> [
      size_to_rounded_left(size),
    ]
    theme.Axis(theme.Center, theme.End) | theme.AxisY(theme.End) -> [
      size_to_rounded_bottom(size),
    ]
    theme.Axis(theme.End, theme.Center) | theme.AxisX(theme.End) -> [
      size_to_rounded_right(size),
    ]

    // Combinações (X, Y) mapeadas para os cantos exatos
    theme.Axis(theme.Start, theme.Start) -> [size_to_rounded_top_left(size)]
    theme.Axis(theme.Start, theme.End) -> [size_to_rounded_bottom_left(size)]
    theme.Axis(theme.SpaceBetween, theme.Start)
    | theme.Axis(theme.Start, theme.SpaceBetween) -> [
      size_to_rounded_top_left(size),
      size_to_rounded_bottom_right(size),
    ]
    theme.Axis(theme.Start, theme.SpaceAround) -> [
      size_to_rounded_top(size),
      size_to_rounded_left(size),
    ]

    theme.Axis(theme.End, theme.Start) -> [size_to_rounded_top_right(size)]
    theme.Axis(theme.End, theme.End) -> [size_to_rounded_bottom_right(size)]
    theme.Axis(theme.SpaceBetween, theme.End)
    | theme.Axis(theme.End, theme.SpaceBetween) -> [
      size_to_rounded_bottom_left(size),
      size_to_rounded_top_right(size),
    ]
    theme.Axis(theme.End, theme.SpaceAround) -> [
      size_to_rounded_top(size),
      size_to_rounded_right(size),
    ]

    theme.Axis(theme.SpaceAround, theme.Start) -> [
      size_to_rounded_bottom(size),
      size_to_rounded_right(size),
    ]
    theme.Axis(theme.SpaceAround, theme.End) -> [
      size_to_rounded_bottom(size),
      size_to_rounded_left(size),
    ]

    // fallback p/ combinações usando evenly e stretch
    _ -> [size_to_rounded_all(size)]
  }
}

/// Aplica o 'rounded-*' baseado no layout alignment e tamanho.
pub fn shape_alignment_token(size: theme.UISize, alignment: theme.UIAlignment) {
  case alignment {
    theme.Start -> size_to_rounded_start(size)
    theme.End -> size_to_rounded_end(size)
    theme.SpaceBetween -> size_to_rounded_start_start(size)
    theme.SpaceAround -> size_to_rounded_start_end(size)
    theme.SpaceEvenly -> size_to_rounded_end_end(size)
    theme.Stretch -> size_to_rounded_end_start(size)
    theme.Center -> size_to_rounded_all(size)
  }
}

/// Aplica 'shadow-*' e 'border'
pub fn elevation_tokens(elevation: theme.UIElevation) -> List(lustre.UILustre) {
  case elevation {
    theme.ElevationFlat(border) -> to_border_token(border)
    theme.ElevationInner(border) -> [
      lustre.Class("shadow-inner"),
      ..to_border_token(border)
    ]
    theme.ElevationThin(border) -> [
      lustre.Class("shadow-sm"),
      ..to_border_token(border)
    ]
    theme.ElevationLow(border) -> [
      lustre.Class("shadow-md"),
      ..to_border_token(border)
    ]
    theme.ElevationMedium(border) -> [
      lustre.Class("shadow-lg"),
      ..to_border_token(border)
    ]
    theme.ElevationHigh(border) -> [
      lustre.Class("shadow-xl"),
      ..to_border_token(border)
    ]
  }
}

/// Aplica 'text-shadow-*' e 'border' para textos.
pub fn elevation_text_tokens(
  elevation: theme.UIElevation,
) -> List(lustre.UILustre) {
  case elevation {
    theme.ElevationFlat(border) -> to_border_token(border)
    theme.ElevationInner(border) -> [
      lustre.Class("text-shadow-inner"),
      ..to_border_token(border)
    ]
    theme.ElevationThin(border) -> [
      lustre.Class("text-shadow-xs"),
      ..to_border_token(border)
    ]
    theme.ElevationLow(border) -> [
      lustre.Class("text-shadow-xs"),
      ..to_border_token(border)
    ]
    theme.ElevationMedium(border) -> [
      lustre.Class("text-shadow-md"),
      ..to_border_token(border)
    ]
    theme.ElevationHigh(border) -> [
      lustre.Class("text-shadow-lg"),
      ..to_border_token(border)
    ]
  }
}

/// Aplica 'border' para layout e tamanho.
pub fn elevation_layout_tokens(
  size: theme.UISize,
  layout: theme.UILayout,
) -> List(lustre.UILustre) {
  case layout {
    theme.LayoutFlow(flow) -> elevation_flow_tokens(size, flow)
    theme.LayoutAbsolute(absolute) -> elevation_absolute_tokens(size, absolute)
  }
}

/// Aplica 'border' para layout flow e tamanho.
pub fn elevation_flow_tokens(size: theme.UISize, layout: theme.UIFlow) {
  let alignment = flow_main_alignment(layout)

  [elevation_alignment_token(size, alignment)]
}

/// Aplica 'text-shadow-*' e 'border' para layout alignment e tamanho.
pub fn elevation_alignment_token(
  size: theme.UISize,
  alignment: theme.UIAlignment,
) {
  case alignment {
    theme.Start -> size_to_border_start(size)
    theme.End -> size_to_border_end(size)
    theme.SpaceBetween -> size_to_border_start_start(size)
    theme.SpaceAround -> size_to_border_start_end(size)
    theme.SpaceEvenly -> size_border_end_end(size)
    theme.Stretch -> size_to_border_end_start(size)
    theme.Center -> size_to_border_all(size)
  }
}

pub fn elevation_absolute_tokens(
  size: theme.UISize,
  absolute: theme.UIAbsolute,
) {
  case absolute {
    theme.Axis(theme.Center, theme.Start) | theme.AxisY(theme.Start) -> [
      size_to_border_top(size),
    ]
    theme.Axis(theme.Start, theme.Center) | theme.AxisX(theme.Start) -> [
      size_to_border_left(size),
    ]
    theme.Axis(theme.Center, theme.End) | theme.AxisY(theme.End) -> [
      size_to_border_bottom(size),
    ]
    theme.Axis(theme.End, theme.Center) | theme.AxisX(theme.End) -> [
      size_to_border_right(size),
    ]
    // Combinações (X, Y) mapeadas para os cantos exatos
    theme.Axis(theme.Start, theme.Start) -> [size_to_border_top_left(size)]
    theme.Axis(theme.Start, theme.End) -> [size_to_border_bottom_left(size)]
    theme.Axis(theme.SpaceBetween, theme.Start)
    | theme.Axis(theme.Start, theme.SpaceBetween) -> [
      size_to_border_top_left(size),
      size_to_border_bottom_right(size),
    ]
    theme.Axis(theme.Start, theme.SpaceAround) -> [
      size_to_border_top(size),
      size_to_border_left(size),
    ]
    theme.Axis(theme.End, theme.Start) -> [size_to_border_top_right(size)]
    theme.Axis(theme.End, theme.End) -> [size_to_border_bottom_right(size)]
    theme.Axis(theme.SpaceBetween, theme.End)
    | theme.Axis(theme.End, theme.SpaceBetween) -> [
      size_to_border_bottom_left(size),
      size_to_border_top_right(size),
    ]
    theme.Axis(theme.End, theme.SpaceAround) -> [
      size_to_border_top(size),
      size_to_border_right(size),
    ]
    theme.Axis(theme.SpaceAround, theme.Start) -> [
      size_to_border_bottom(size),
      size_to_border_right(size),
    ]
    theme.Axis(theme.SpaceAround, theme.End) -> [
      size_to_border_bottom(size),
      size_to_border_left(size),
    ]
    // fallback p/ combinações usando evenly e stretch
    _ -> [size_to_border_all(size)]
  }
}

// --- Interno

fn to_border_token(
  border: Option(theme.UISizeLayout),
) -> List(lustre.UILustre) {
  option.map(border, fn(border) {
    let #(size, layout) = border
    elevation_layout_tokens(size, layout)
  })
  |> option.unwrap([])
}

fn flow_main_alignment(layout: theme.UIFlow) -> theme.UIAlignment {
  case layout {
    theme.Flow(main, _, _)
    | theme.FlowItems(main, _)
    | theme.FlowContent(main, _) -> main
    theme.Main(alignment)
    | theme.CrossContent(alignment)
    | theme.CrossItems(alignment) -> alignment
  }
}
