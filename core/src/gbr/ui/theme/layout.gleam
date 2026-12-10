//// GBR: UITheme layout helpers

import gbr/ui/theme

pub fn flow(flow) {
  theme.LayoutFlow(flow)
}

pub fn flow_main(main) {
  flow(theme.Main(main))
}

pub fn flow_cross_items(main) {
  flow(theme.CrossItems(main))
}

pub fn flow_cross_content(main) {
  flow(theme.CrossContent(main))
}

pub fn flow_items(main, cross_items) {
  flow(theme.FlowItems(main:, cross_items:))
}

pub fn flow_content(main, cross_content) {
  flow(theme.FlowContent(main:, cross_content:))
}

pub fn absolute(axis) {
  theme.LayoutAbsolute(axis)
}

pub fn absolute_x(horizontal) {
  absolute(theme.AxisX(horizontal))
}

pub fn absolute_y(vertical) {
  absolute(theme.AxisY(vertical))
}

pub fn absolute_xy(horizontal, vertical) {
  absolute(theme.Axis(horizontal:, vertical:))
}

/// Rotaciona todo o tema de layout. (rotate-180)
pub fn rotate(layout: theme.UILayout) {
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
