//// GBR: UITheme shape helpers

import gbr/ui/theme
import gbr/ui/theme/layout

pub fn shape_sharp() -> theme.UIShape {
  theme.ShapeSharp
}

pub fn shape_pill() -> theme.UIShape {
  theme.ShapePill
}

pub fn shape_circle() -> theme.UIShape {
  theme.ShapeCircle
}

pub fn shape_rounded() -> theme.UIShape {
  theme.ShapeRounded
}

pub fn shape_rounded_all(size: theme.UISize) -> theme.UIShape {
  rounded_absolute(size, theme.AxisX(theme.Center))
}

pub fn rounded_absolute(
  size: theme.UISize,
  absolute: theme.UIAbsolute,
) -> theme.UIShape {
  theme.Shape(#(size, layout.absolute(absolute)))
}
