//// GBR: UITheme layout helpers com rotacao algebrica correta.

import gbr/ui/theme

/// Envolve um `UIFlow` como `UILayout`.
pub fn flow(flow: theme.UIFlow) -> theme.UILayout {
  theme.LayoutFlow(flow)
}

/// Alinhamento no eixo principal.
pub fn flow_main(main: theme.UIAlignment) -> theme.UILayout {
  flow(theme.Main(main))
}

/// Alinhamento de itens no eixo cruzado.
pub fn flow_cross_items(align: theme.UIAlignment) -> theme.UILayout {
  flow(theme.CrossItems(align))
}

/// Alinhamento de conteudo no eixo cruzado.
pub fn flow_cross_content(align: theme.UIAlignment) -> theme.UILayout {
  flow(theme.CrossContent(align))
}

/// Alinhamento principal + itens cruzados.
pub fn flow_items(
  main: theme.UIAlignment,
  cross_items: theme.UIAlignment,
) -> theme.UILayout {
  flow(theme.FlowItems(main:, cross_items:))
}

/// Alinhamento principal + conteudo cruzado.
pub fn flow_content(
  main: theme.UIAlignment,
  cross_content: theme.UIAlignment,
) -> theme.UILayout {
  flow(theme.FlowContent(main:, cross_content:))
}

/// Envolve um `UIAbsolute` como `UILayout`.
pub fn absolute(axis: theme.UIAbsolute) -> theme.UILayout {
  theme.LayoutAbsolute(axis)
}

/// Posicionamento absoluto no eixo X.
pub fn absolute_x(horizontal: theme.UIAlignment) -> theme.UILayout {
  absolute(theme.AxisX(horizontal))
}

/// Posicionamento absoluto no eixo Y.
pub fn absolute_y(vertical: theme.UIAlignment) -> theme.UILayout {
  absolute(theme.AxisY(vertical))
}

/// Posicionamento absoluto em ambos os eixos.
pub fn absolute_xy(
  horizontal: theme.UIAlignment,
  vertical: theme.UIAlignment,
) -> theme.UILayout {
  absolute(theme.Axis(horizontal:, vertical:))
}

/// Rotaciona o tema de layout em 180 graus (inverte `Start <-> End`).
pub fn rotate(layout: theme.UILayout) -> theme.UILayout {
  case layout {
    theme.LayoutFlow(flow) -> rotate_flow(flow) |> theme.LayoutFlow
    theme.LayoutAbsolute(abs) -> rotate_absolute(abs) |> theme.LayoutAbsolute
  }
}

/// Rotaciona o alinhamento em 180 graus (`Start <-> End`; simetricos fixos).
pub fn alignment_rotate(align: theme.UIAlignment) -> theme.UIAlignment {
  case align {
    theme.Start -> theme.End
    theme.End -> theme.Start
    theme.Center -> theme.Center
    theme.SpaceBetween -> theme.SpaceBetween
    theme.SpaceAround -> theme.SpaceAround
    theme.SpaceEvenly -> theme.SpaceEvenly
    theme.Stretch -> theme.Stretch
  }
}

fn rotate_flow(flow: theme.UIFlow) -> theme.UIFlow {
  case flow {
    theme.Main(justify:) -> theme.Main(alignment_rotate(justify))
    theme.CrossItems(align:) -> theme.CrossItems(alignment_rotate(align))
    theme.CrossContent(align:) -> theme.CrossContent(alignment_rotate(align))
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
}

fn rotate_absolute(abs: theme.UIAbsolute) -> theme.UIAbsolute {
  case abs {
    theme.Axis(horizontal:, vertical:) ->
      theme.Axis(
        horizontal: alignment_rotate(horizontal),
        vertical: alignment_rotate(vertical),
      )
    theme.AxisX(x) -> theme.AxisX(alignment_rotate(x))
    theme.AxisY(y) -> theme.AxisY(alignment_rotate(y))
  }
}
