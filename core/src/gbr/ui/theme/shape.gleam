//// GBR: UITheme shape helpers.

import gbr/ui/theme
import gbr/ui/theme/layout

/// Cantos retos (`rounded-none`).
pub fn sharp() -> theme.UIShape {
  theme.ShapeSharp
}

/// Formato pilula.
pub fn pill() -> theme.UIShape {
  theme.ShapePill
}

/// Formato circular (`rounded-full`).
pub fn circle() -> theme.UIShape {
  theme.ShapeCircle
}

/// Formato arredondado padrao.
pub fn rounded() -> theme.UIShape {
  theme.ShapeRounded
}

/// Arredondamento uniforme por escala.
pub fn rounded_all(size: theme.UISize) -> theme.UIShape {
  absolute(size, theme.AxisX(theme.Center))
}

/// Formato arredondado direcional absoluto.
pub fn absolute(
  size: theme.UISize,
  absolute: theme.UIAbsolute,
) -> theme.UIShape {
  theme.Shape(#(size, layout.absolute(absolute)))
}
