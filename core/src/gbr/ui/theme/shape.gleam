//// GBR: UITheme shape helpers

import gbr/ui/theme
import gbr/ui/theme/layout

pub fn sharp() -> theme.UIShape {
  theme.ShapeSharp
}

pub fn pill() -> theme.UIShape {
  theme.ShapePill
}

pub fn circle() -> theme.UIShape {
  theme.ShapeCircle
}

pub fn rounded() -> theme.UIShape {
  theme.ShapeRounded
}

pub fn rounded_all(size: theme.UISize) -> theme.UIShape {
  absolute(size, theme.AxisX(theme.Center))
}

pub fn absolute(
  size: theme.UISize,
  absolute: theme.UIAbsolute,
) -> theme.UIShape {
  theme.Shape(#(size, layout.absolute(absolute)))
}
