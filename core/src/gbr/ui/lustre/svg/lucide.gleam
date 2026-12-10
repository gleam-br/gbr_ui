//// GBR: UI SVG lucide lib.
//// Nota: Instale a biblioteca `lucide` antes de utilizar este módulo.

import gleam/list
import lustre/attribute.{type Attribute, attribute}
import lustre/element.{type Element}

import gbr/ui/lustre/svg

pub fn new(in svg, class lucide, with draws) {
  svg
  |> svg.with_class(class_prefix(lucide))
  |> svg.with_path({
    use draw <- list.map(draws)

    draw
    |> svg.new_path
    |> svg.with_path_stroke_linejoin("round")
    |> svg.with_path_stroke("currentColor")
    |> svg.with_path_stroke_linecap("round")
    |> svg.with_path_stroke_width("2")
  })
}

pub fn chevron_left(svg: svg.Model) {
  new(svg, "chevron-left", ["m15 18-6-6 6-6"])
}

pub fn chevron_double_left(svg) {
  new(svg, "chevrons-left", ["m11 17-5-5 5-5", "m18 17-5-5 5-5"])
}

pub fn chevron_right(svg) {
  new(svg, "chevron-right", ["m9 18 6-6-6-6"])
}

pub fn chevron_double_right(svg) {
  new(svg, "chevron-right", ["m6 17 5-5-5-5", "m13 17 5-5-5-5"])
}

pub fn refresh(svg) {
  new(svg, "refresh-ccw", [
    "M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8",
    "M3 3v5h5",
    "M3 12a9 9 0 0 0 9 9 9.75 9.75 0 0 0 6.74-2.74L21 16",
    "M16 16h5v5",
  ])
}

// --- Internal

fn class_prefix(lucide) {
  "lucide lucide-" <> lucide
}
