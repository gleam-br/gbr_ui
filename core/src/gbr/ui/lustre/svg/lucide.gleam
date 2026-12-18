//// GBR: UI SVG Lucide — Icones vetoriais 100% offline (zero dependencia npm).
////
//// Centraliza a fabrica canonica `icon(size, draws)` e icones universais de
//// interface reutilizaveis por todos os kits (`pdv`, `admin`, `erp`, `blog`).

import gleam/list

import lustre/attribute as attr
import lustre/element.{type Element}

import gbr/ui/lustre/svg

/// Fabrica canonica de icone vetorial 24x24 estilo Lucide com
/// `aria-hidden="true"`.
pub fn icon(size: Int, draws: List(String)) -> Element(msg) {
  let paths =
    list.map(draws, fn(draw) {
      svg.new_path(draw)
      |> svg.with_path_fill("none")
      |> svg.with_path_stroke("currentColor")
      |> svg.with_path_stroke_width("2")
      |> svg.with_path_stroke_linecap("round")
      |> svg.with_path_stroke_linejoin("round")
    })

  svg.new(size, size)
  |> svg.with_fill("none")
  |> svg.with_path(paths)
  |> svg.view(
    [
      attr.attribute("viewBox", "0 0 24 24"),
      attr.attribute("aria-hidden", "true"),
      attr.class("shrink-0"),
    ],
    [],
  )
}

pub fn search(size: Int) -> Element(msg) {
  icon(size, [
    "M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14z",
    "M21 21l-4.35-4.35",
  ])
}

pub fn plus(size: Int) -> Element(msg) {
  icon(size, ["M12 5v14", "M5 12h14"])
}

pub fn minus(size: Int) -> Element(msg) {
  icon(size, ["M5 12h14"])
}

pub fn trash(size: Int) -> Element(msg) {
  icon(size, ["M3 6h18", "M8 6V4h8v2", "M6 6l1 14h10l1-14"])
}

pub fn close(size: Int) -> Element(msg) {
  icon(size, ["M18 6L6 18", "M6 6l12 12"])
}

pub fn check(size: Int) -> Element(msg) {
  icon(size, ["M20 6L9 17l-5-5"])
}

pub fn alert(size: Int) -> Element(msg) {
  icon(size, [
    "M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94"
      <> "a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z",
    "M12 9v4",
    "M12 17h.01",
  ])
}

pub fn printer(size: Int) -> Element(msg) {
  icon(size, [
    "M6 9V2h12v7",
    "M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16"
      <> "a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2",
    "M6 14h12v8H6z",
  ])
}

pub fn share(size: Int) -> Element(msg) {
  icon(size, [
    "M18 8a3 3 0 1 0 0-6 3 3 0 0 0 0 6z",
    "M6 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6z",
    "M18 22a3 3 0 1 0 0-6 3 3 0 0 0 0 6z",
    "M8.59 13.51l6.83 3.98",
    "M15.41 6.51l-6.82 3.98",
  ])
}

pub fn copy(size: Int) -> Element(msg) {
  icon(size, [
    "M9 9h11v11H9z",
    "M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1",
  ])
}

pub fn sun(size: Int) -> Element(msg) {
  icon(size, [
    "M12 7a5 5 0 1 0 0 10 5 5 0 0 0 0-10z",
    "M12 1v2",
    "M12 21v2",
    "M4.22 4.22l1.42 1.42",
    "M18.36 18.36l1.42 1.42",
    "M1 12h2",
    "M21 12h2",
    "M4.22 19.78l1.42-1.42",
    "M18.36 5.64l1.42-1.42",
  ])
}

pub fn moon(size: Int) -> Element(msg) {
  icon(size, ["M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"])
}

pub fn chevron_left(size: Int) -> Element(msg) {
  icon(size, ["m15 18-6-6 6-6"])
}

pub fn chevron_right(size: Int) -> Element(msg) {
  icon(size, ["m9 18 6-6-6-6"])
}

pub fn chevron_up(size: Int) -> Element(msg) {
  icon(size, ["m18 15-6-6-6 6"])
}

pub fn chevron_down(size: Int) -> Element(msg) {
  icon(size, ["m6 9 6 6 6-6"])
}

pub fn chevron_double_left(size: Int) -> Element(msg) {
  icon(size, ["m11 17-5-5 5-5", "m18 17-5-5 5-5"])
}

pub fn chevron_double_right(size: Int) -> Element(msg) {
  icon(size, ["m6 17 5-5-5-5", "m13 17 5-5-5-5"])
}

pub fn refresh(size: Int) -> Element(msg) {
  icon(size, [
    "M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8",
    "M3 3v5h5",
    "M3 12a9 9 0 0 0 9 9 9.75 9.75 0 0 0 6.74-2.74L21 16",
    "M16 16h5v5",
  ])
}

pub fn lock(size: Int) -> Element(msg) {
  icon(size, [
    "M5 11h14v10H5z",
    "M7 11V7a5 5 0 0 1 10 0v4",
  ])
}

pub fn clock(size: Int) -> Element(msg) {
  icon(size, [
    "M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20z",
    "M12 6v6l4 2",
  ])
}
