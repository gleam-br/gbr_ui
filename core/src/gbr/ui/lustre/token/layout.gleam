//// Internal stack, size, layout, alignment, and a11y token helpers.

import gbr/ui/lustre
import gbr/ui/theme

pub opaque type Ratio {
  Ratio(String)
  RatioSquare
  RatioVideo
  RatioAuto
}

pub fn ratio(value) {
  Ratio(value)
}

pub fn ratio_square() {
  RatioSquare
}

pub fn ratio_video() {
  RatioVideo
}

pub fn ratio_auto() {
  RatioAuto
}

pub fn ratio_token(ratio) {
  case ratio {
    Ratio(value) -> lustre.Class(value)
    RatioSquare -> lustre.Class("aspect-square")
    RatioVideo -> lustre.Class("aspect-video")
    RatioAuto -> lustre.Class("aspect-auto")
  }
}

pub fn flex_token() {
  lustre.Class("flex")
}

pub fn grid_token() {
  lustre.Class("grid")
}

pub fn relative_token() {
  lustre.Class("relative")
}

pub fn absolute_token() {
  lustre.Class("absolute")
}

pub fn sticky_token() {
  lustre.Class("sticky")
}

pub fn flex_row_token() {
  lustre.Class("flex flex-row")
}

pub fn flex_col_token() {
  lustre.Class("flex flex-col")
}

pub fn flex_inline_token() {
  lustre.Class("inline-flex")
}

pub fn hidden_token() {
  lustre.Class("hidden")
}

pub fn block_token() {
  lustre.Class("block")
}

pub fn rotate_180() {
  lustre.Class("rotate-180")
}

pub fn block_hidden_token(is_block) {
  lustre.Classes([#("block", is_block), #("hidden", !is_block)])
}

pub fn rotate_token(is_rotate) {
  lustre.Classes([#("rotate-180", is_rotate)])
}

pub fn layout_rotate(layout: theme.UILayout) {
  case layout {
    theme.LayoutFlow(flow) ->
      case flow {
        theme.Main(justify:) -> theme.Main(alignment_rotate(justify))
        theme.CrossItems(align:) -> theme.CrossItems(alignment_rotate(align))
        theme.CrossContent(align:) ->
          theme.CrossContent(alignment_rotate(align))
        theme.Flow(main:, cross_content:, cross_items:) ->
          theme.Flow(
            main: alignment_rotate(main),
            cross_content: alignment_rotate(cross_content),
            cross_items: alignment_rotate(cross_items),
          )
        theme.FlowItems(main:, cross_items:) ->
          theme.FlowItems(
            main: alignment_rotate(main),
            cross_items: alignment_rotate(cross_items),
          )
        theme.FlowContent(main:, cross_content:) ->
          theme.FlowContent(
            main: alignment_rotate(main),
            cross_content: alignment_rotate(cross_content),
          )
      }
      |> theme.LayoutFlow
    theme.LayoutAbsolute(absolute) ->
      case absolute {
        theme.Axis(horizontal:, vertical:) ->
          theme.Axis(
            horizontal: alignment_rotate(horizontal),
            vertical: alignment_rotate(vertical),
          )
        theme.AxisX(x) -> theme.AxisX(x)
        theme.AxisY(y) -> theme.AxisY(y)
      }
      |> theme.LayoutAbsolute
  }
}

/// Rotaciona o alinhamento de um tema de layout. (rotate-180)
///
pub fn alignment_rotate(align: theme.UIAlignment) {
  case align {
    theme.Start -> theme.End
    theme.End -> theme.Start
    theme.Center -> theme.Center
    theme.SpaceBetween -> theme.SpaceAround
    theme.SpaceAround -> theme.SpaceBetween
    theme.SpaceEvenly -> theme.Stretch
    theme.Stretch -> theme.SpaceEvenly
  }
}

pub fn layout_flow(flow) {
  theme.LayoutFlow(flow)
}

pub fn layout_absolute(absolute) {
  theme.LayoutAbsolute(absolute)
}

pub fn layout_absolute_x(x) {
  theme.AxisX(x) |> theme.LayoutAbsolute
}

pub fn layout_absolute_y(y) {
  theme.AxisY(y) |> theme.LayoutAbsolute
}

pub fn layout_absolute_x_center() {
  layout_absolute_x(theme.Center)
}

pub fn layout_absolute_x_start() {
  layout_absolute_x(theme.Start)
}

pub fn layout_absolute_x_end() {
  layout_absolute_x(theme.End)
}

pub fn layout_absolute_y_center() {
  layout_absolute_y(theme.Center)
}

pub fn layout_absolute_y_start() {
  layout_absolute_y(theme.Start)
}

pub fn layout_absolute_y_end() {
  layout_absolute_y(theme.End)
}

pub fn layout_absolute_xy(horizontal, vertical) {
  theme.Axis(horizontal:, vertical:) |> layout_absolute
}

pub fn layout_absolute_start_start() {
  layout_absolute_xy(theme.Start, theme.Start)
}

pub fn layout_absolute_start_end() {
  layout_absolute_xy(theme.Start, theme.End)
}

pub fn layout_absolute_end_start() {
  layout_absolute_xy(theme.End, theme.Start)
}

pub fn layout_absolute_end_end() {
  layout_absolute_xy(theme.End, theme.End)
}

/// UIStacking para 'z-index'
pub fn stacking_token(stacking: theme.UIStacking) -> lustre.UILustre {
  case stacking {
    theme.StackBase -> "-z-20"
    theme.StackFloat -> "-z-10"
    theme.StackSticky -> "z-0"
    theme.StackDropdown -> "z-10"
    theme.StackOverlay -> "z-20"
    theme.StackModal -> "z-30"
    theme.StackToast -> "z-40"
    theme.StackTooltip -> "z-50"
    theme.StackAuto -> "z-auto"
  }
  |> lustre.Class
}

/// Layout absoluto ou 'flow' eixo main x content
pub fn layout_tokens(layout: theme.UILayout) -> List(lustre.UILustre) {
  case layout {
    theme.LayoutFlow(flow) -> layout_flow_tokens(flow)
    theme.LayoutAbsolute(absolute) -> layout_absolute_tokens(absolute)
  }
}

/// 'flex', 'grid', 'items-*', 'justify-*' etc.
pub fn layout_flow_tokens(layout: theme.UIFlow) -> List(lustre.UILustre) {
  case layout {
    theme.Main(justify:) -> [justify_token(justify)]
    theme.CrossItems(align:) -> [items_token(align)]
    theme.CrossContent(align:) -> [content_token(align)]
    theme.Flow(main:, cross_content:, cross_items:) -> [
      justify_token(main),
      content_token(cross_content),
      items_token(cross_items),
    ]
    theme.FlowItems(main:, cross_items:) -> [
      justify_token(main),
      items_token(cross_items),
    ]
    theme.FlowContent(main:, cross_content:) -> [
      justify_token(main),
      content_token(cross_content),
    ]
  }
}

/// 'right-*', 'left-*', etc.
pub fn layout_absolute_tokens(
  absolute: theme.UIAbsolute,
) -> List(lustre.UILustre) {
  case absolute {
    theme.AxisX(x) -> [layout_horizontal_token(x)]
    theme.AxisY(y) -> [layout_vertical_token(y)]
    theme.Axis(horizontal:, vertical:) -> [
      layout_horizontal_token(horizontal),
      layout_vertical_token(vertical),
    ]
  }
}

/// 'right-0', 'left-0', 'left-1/2 -translate-x-1/2'
pub fn layout_horizontal_token(x: theme.UIAlignment) -> lustre.UILustre {
  case x {
    theme.End -> "right-0"
    theme.Center -> "left-1/2 -translate-x-1/2"
    theme.SpaceBetween
    | theme.SpaceAround
    | theme.SpaceEvenly
    | theme.Stretch
    | theme.Start -> "left-0"
  }
  |> lustre.Class
}

/// 'bottom-0', 'top-0', 'top-1/2 -translate-y-1/2'
pub fn layout_vertical_token(y: theme.UIAlignment) -> lustre.UILustre {
  case y {
    theme.End -> "bottom-0"
    theme.Center -> "top-1/2 -translate-y-1/2"
    theme.SpaceBetween
    | theme.SpaceAround
    | theme.SpaceEvenly
    | theme.Stretch
    | theme.Start -> "top-0"
  }
  |> lustre.Class
}

/// items '-start', '-end', etc.
pub fn items_token(align: theme.UIAlignment) -> lustre.UILustre {
  case align {
    theme.Start -> "items-start"
    theme.End -> "items-end"
    theme.Center -> "items-center"
    theme.Stretch -> "items-stretch"
    theme.SpaceBetween | theme.SpaceAround | theme.SpaceEvenly ->
      "items-stretch"
  }
  |> lustre.Class
}

/// justify '-start', '-end', etc.
pub fn justify_token(align: theme.UIAlignment) -> lustre.UILustre {
  case align {
    theme.Start -> "justify-start"
    theme.End -> "justify-end"
    theme.Center -> "justify-center"
    theme.SpaceBetween -> "justify-between"
    theme.SpaceAround -> "justify-around"
    theme.SpaceEvenly -> "justify-evenly"
    theme.Stretch -> "justify-stretch"
  }
  |> lustre.Class
}

/// content '-start', '-end', 'center', etc.
pub fn content_token(align: theme.UIAlignment) -> lustre.UILustre {
  case align {
    theme.Start -> "content-start"
    theme.End -> "content-end"
    theme.Center -> "content-center"
    theme.SpaceBetween -> "content-between"
    theme.SpaceAround -> "content-around"
    theme.SpaceEvenly -> "content-evenly"
    theme.Stretch -> "content-stretch"
  }
  |> lustre.Class
}

pub fn size_margin_token(size: theme.UISize) -> lustre.UILustre {
  case size {
    theme.SizeXxl -> "m-12"
    theme.SizeXl -> "m-10"
    theme.SizeLg -> "m-8"
    theme.SizeMd -> "m-6"
    theme.SizeSm -> "m-4"
    theme.SizeXs -> "m-2"
    theme.SizeXxs -> "m-1"
  }
  |> lustre.Class
}

pub fn size_padding_token(size: theme.UISize) -> lustre.UILustre {
  case size {
    theme.SizeXxl -> "p-12"
    theme.SizeXl -> "p-10"
    theme.SizeLg -> "p-8"
    theme.SizeMd -> "p-6"
    theme.SizeSm -> "p-4"
    theme.SizeXs -> "p-2"
    theme.SizeXxs -> "p-1"
  }
  |> lustre.Class
}

pub fn size_gap_token(size: theme.UISize) -> lustre.UILustre {
  case size {
    theme.SizeXxl -> "gap-12"
    theme.SizeXl -> "gap-10"
    theme.SizeLg -> "gap-8"
    theme.SizeMd -> "gap-6"
    theme.SizeSm -> "gap-4"
    theme.SizeXs -> "gap-2"
    theme.SizeXxs -> "gap-1"
  }
  |> lustre.Class
}

pub fn size_shadown_token(size: theme.UISize) -> lustre.UILustre {
  case size {
    theme.SizeXxl -> "shadow-2xl"
    theme.SizeXl -> "shadow-xl"
    theme.SizeLg -> "shadow-lg"
    theme.SizeMd -> "shadow-md"
    theme.SizeSm -> "shadow-sm"
    theme.SizeXs -> "shadow-xs"
    theme.SizeXxs -> "shadow-2xs"
  }
  |> lustre.Class
}

pub fn size_max_width_token(size: theme.UISize) -> lustre.UILustre {
  case size {
    theme.SizeXxl -> "max-w-4"
    theme.SizeXl -> "max-w-3.5"
    theme.SizeLg -> "max-w-3"
    theme.SizeMd -> "max-w-2.5"
    theme.SizeSm -> "max-w-2"
    theme.SizeXs -> "max-w-1.5"
    theme.SizeXxs -> "max-w-1"
  }
  |> lustre.Class
}

pub fn size_max_height_token(size: theme.UISize) -> lustre.UILustre {
  case size {
    theme.SizeXxl -> "max-h-4"
    theme.SizeXl -> "max-h-3.5"
    theme.SizeLg -> "max-h-3"
    theme.SizeMd -> "max-h-2.5"
    theme.SizeSm -> "max-h-2"
    theme.SizeXs -> "max-h-1.5"
    theme.SizeXxs -> "max-h-1"
  }
  |> lustre.Class
}

pub fn size_width_token(size: theme.UISize) -> lustre.UILustre {
  case size {
    theme.SizeXxl -> "w-18"
    theme.SizeXl -> "w-16"
    theme.SizeLg -> "w-14"
    theme.SizeMd -> "w-12"
    theme.SizeSm -> "w-10"
    theme.SizeXs -> "w-8"
    theme.SizeXxs -> "w-6"
  }
  |> lustre.Class
}

pub fn size_text_token(size: theme.UISize) -> lustre.UILustre {
  case size {
    theme.SizeXxl -> "text-2xl sm:text-4xl"
    theme.SizeXl -> "text-xl sm:text-2xl"
    theme.SizeLg -> "text-lg sm:text-xl"
    theme.SizeMd -> "text-md sm:text-lg"
    theme.SizeSm -> "text-sm sm:text-md"
    theme.SizeXs -> "text-xs sm:text-sm"
    theme.SizeXxs -> "text-xs sm:text-xs"
  }
  |> lustre.Class
}

pub fn size_height_token(size: theme.UISize) -> lustre.UILustre {
  case size {
    theme.SizeXxl -> "h-18"
    theme.SizeXl -> "h-16"
    theme.SizeLg -> "h-14"
    theme.SizeMd -> "h-12"
    theme.SizeSm -> "h-10"
    theme.SizeXs -> "h-8"
    theme.SizeXxs -> "h-6"
  }
  |> lustre.Class
}

pub fn size_basis_token(size) {
  case size {
    theme.SizeXxl -> "basis-2xl"
    theme.SizeXl -> "basis-xl"
    theme.SizeLg -> "basis-lg"
    theme.SizeMd -> "basis-md"
    theme.SizeSm -> "basis-sm"
    theme.SizeXs -> "basis-sm"
    theme.SizeXxs -> "basis-xs"
  }
  |> lustre.Class
}

pub fn size_sidebar_width_token(size) {
  let #(sidebar, content) = case size {
    theme.SizeXxl -> #("basis-1/3", "basis-2/3")
    theme.SizeXl -> #("basis-1/4", "basis-3/4")
    theme.SizeLg -> #("basis-1/5", "basis-4/5")
    theme.SizeMd -> #("basis-1/6", "basis-5/6")
    theme.SizeSm -> #("basis-1/7", "basis-6/7")
    theme.SizeXs -> #("basis-1/8", "basis-7/8")
    theme.SizeXxs -> #("basis-1/9", "basis-8/9")
  }

  #(lustre.Class(sidebar), lustre.Class(content))
}
